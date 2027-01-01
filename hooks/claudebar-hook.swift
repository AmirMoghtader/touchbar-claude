// Touchbar Claude hook: records what each Claude Code session is doing.
// Usage (from Claude Code hooks): claudebar-hook idle|working|waiting|done|end
// Writes ~/.claude/claudebar/sessions/<session_id> as: state since workStart updated tool
//
// Claude Code runs this before and after every tool, so it is one small program that starts no
// others. It was a shell script that started about 20 each time, which cost more than the app.
// Must stay silent on stdout (UserPromptSubmit output would be added to the prompt).
import Foundation

let state = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ""
let base = (ProcessInfo.processInfo.environment["HOME"] ?? NSHomeDirectory()) + "/.claude/claudebar"
let sessionsDir = base + "/sessions", metaDir = base + "/meta"
let input = (try? JSONSerialization.jsonObject(with: FileHandle.standardInput.readDataToEndOfFile())) as? [String: Any] ?? [:]

func field(_ key: String, in d: [String: Any] = input) -> String { d[key] as? String ?? "" }
func keep(_ s: String, _ extra: String) -> String {
    String(s.unicodeScalars.filter { $0.isASCII && (CharacterSet.alphanumerics.contains($0) || extra.unicodeScalars.contains($0)) })
}
func read(_ path: String) -> String? { try? String(contentsOfFile: path, encoding: .utf8) }
func write(_ s: String, to path: String) { try? s.write(toFile: path, atomically: true, encoding: .utf8) }
func name(_ path: String) -> String { (path as NSString).lastPathComponent }

var sid = keep(field("session_id"), "_-")
if sid.isEmpty { sid = "default" }
let file = sessionsDir + "/" + sid, meta = metaDir + "/" + sid

if state == "end" {
    unlink(file); unlink(meta)
    exit(0)
}
for d in [sessionsDir, metaDir] { try? FileManager.default.createDirectory(atPath: d, withIntermediateDirectories: true) }

// MARK: Where the session lives

func parent(of pid: pid_t) -> pid_t? {
    var info = kinfo_proc(), size = MemoryLayout<kinfo_proc>.stride
    var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, pid]
    guard sysctl(&mib, 4, &info, &size, nil, 0) == 0, size > 0 else { return nil }
    return info.kp_eproc.e_ppid
}

/// Project and git branch, read from the repository's own files. Read here because this runs inside
/// Terminal or Claude, which already have access to the folder; the app reading it could bring up a
/// macOS permission prompt.
func repository(_ cwd: String) -> (project: String, branch: String) {
    var dir = cwd
    while dir.hasPrefix("/"), dir != "/" {
        let dotGit = dir + "/.git"
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: dotGit, isDirectory: &isDir) {
            var git = dotGit, project = name(dir)
            if !isDir.boolValue, let link = read(dotGit), link.hasPrefix("gitdir: ") {   // a worktree or submodule
                let path = link.dropFirst(8).trimmingCharacters(in: .whitespacesAndNewlines)
                git = path.hasPrefix("/") ? path : (dir as NSString).appendingPathComponent(path)
                if let c = read(git + "/commondir")?.trimmingCharacters(in: .whitespacesAndNewlines) {   // worktree: name the main repository
                    let common = ((c.hasPrefix("/") ? c : git + "/" + c) as NSString).standardizingPath
                    if common.hasSuffix("/.git") { project = name((common as NSString).deletingLastPathComponent) }
                }
            }
            let head = (read(git + "/HEAD") ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let ref = "ref: refs/heads/"   // otherwise not on a branch
            return (project, head.hasPrefix(ref) ? String(head.dropFirst(ref.count)) : "")
        }
        dir = (dir as NSString).deletingLastPathComponent
    }
    return (name(cwd), "")
}

let transcript = field("transcript_path"), cwd = field("cwd")
if !transcript.isEmpty {
    // Lines: transcript, folder, app hosting the session, our ancestor pids, project, branch, and the
    // Claude app's own id for the session (local_...), so a tap can open its chat.
    let saved = read(meta)
    let old = saved?.components(separatedBy: "\n") ?? []
    let env = ProcessInfo.processInfo.environment
    var app = old.count > 2 ? old[2] : "", chain = old.count > 3 ? old[3] : ""
    if chain.isEmpty {   // worked out once per session
        app = keep(env["__CFBundleIdentifier"] ?? "", "._-")
        var pids: [String] = [], p: pid_t? = getppid()
        while let pid = p, pid > 1, pids.count < 15 { pids.append(String(pid)); p = parent(of: pid) }
        chain = pids.joined(separator: " ")
    }
    let (project, branch) = repository(cwd)
    let host = keep(env["CLAUDE_CODE_HOST_SESSION_ID"] ?? "", "_-")
    let new = [transcript, cwd, app, chain, project, branch, host].joined(separator: "\n") + "\n"
    if new != saved { write(new, to: meta) }
}

// MARK: What it is doing

let event = field("hook_event_name")
// Once a tool has finished, Claude is thinking again, so don't keep showing that tool.
var tool = event == "PostToolUse" ? "" : keep(field("tool_name"), "_.-")
let now = String(Int(Date().timeIntervalSince1970))
var since = now, work = now
let last = (read(file) ?? "").trimmingCharacters(in: .newlines).split(separator: " ", maxSplits: 5, omittingEmptySubsequences: false).map(String.init)
if last.count >= 4 {
    let was = last[0]
    if ["working", "waiting", "done"].contains(state) {
        if was == "working" || was == "waiting" { work = last[2] }
        if was == state { since = last[1] }
    }
}
write([state, since, work, now, tool].joined(separator: " ") + "\n", to: file)
