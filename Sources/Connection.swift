import Foundation
import Network
import QuartzCore

/// Tells whether Claude can be reached, so the bar can say so instead of "Thinking" forever.
///
/// Made to cost next to nothing: while Claude is idle it only listens for macOS saying the network
/// changed, and checks once when it does. While Claude works it sends one tiny request (headers only,
/// no account, no data) every 30 seconds. Nothing is checked while the screen sleeps.
final class Connection {
    enum State { case ok, noInternet, noClaude }

    private(set) var state: State = .ok
    private(set) var since = Date().timeIntervalSince1970   // when the connection was lost

    private static let whileWorking = 30.0, recheck = 4.0, retry = 10.0, slowRetry = 30.0
    private let monitor = NWPathMonitor()
    private var hasNetwork = true
    private var failures = 0
    private var firstFailure = 0.0
    private var checking = false
    private var wasBusy = false
    private var nextCheck = Double.infinity
    private let http: URLSession = {
        let c = URLSessionConfiguration.ephemeral   // no cookies, cache or saved credentials
        c.timeoutIntervalForRequest = 8
        c.timeoutIntervalForResource = 8
        c.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: c)
    }()

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self else { return }
            self.hasNetwork = path.status == .satisfied
            self.nextCheck = CACurrentMediaTime() + 1   // Wi-Fi or VPN changed: look again shortly
        }
        monitor.start(queue: .main)
    }

    /// Called from the status poll. `busy`: Claude is working, so a lost connection matters now.
    func tick(busy: Bool) {
        let now = CACurrentMediaTime()
        if busy, !wasBusy { nextCheck = min(nextCheck, now) }
        wasBusy = busy
        guard !checking, now >= nextCheck else { return }
        checking = true
        guard hasNetwork else { finish(.noInternet); return }
        reach(Self.url("claudeURL", "https://api.anthropic.com/")) { [weak self] claude in
            guard let self else { return }
            if claude { self.finish(.ok); return }
            // Only when Claude can't be reached: is it everything, or just Claude (often a VPN)?
            self.reach(Self.url("internetURL", "https://captive.apple.com/hotspot-detect.html")) { self.finish($0 ? .noClaude : .noInternet) }
        }
    }

    private func finish(_ result: State) {
        checking = false
        let now = CACurrentMediaTime()
        guard result != .ok else {
            failures = 0
            state = .ok
            nextCheck = wasBusy ? now + Self.whileWorking : .infinity
            return
        }
        failures += 1
        if failures == 1 { firstFailure = Date().timeIntervalSince1970 }
        guard failures >= 2 else { nextCheck = now + Self.recheck; return }   // one miss can be a blip
        if state == .ok { since = firstFailure }
        state = result
        nextCheck = now + (failures < 12 ? Self.retry : Self.slowRetry)
    }

    /// Any answer counts as reachable, except a refusal because of where you are (403 / 451).
    private func reach(_ url: URL, _ done: @escaping (Bool) -> Void) {
        var r = URLRequest(url: url)
        r.httpMethod = "HEAD"
        http.dataTask(with: r) { _, response, _ in
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            DispatchQueue.main.async { done(code != 0 && code != 403 && code != 451) }
        }.resume()
    }

    /// For testing, without cutting your own connection:
    /// `defaults write com.touchbarclaude.app claudeURL https://127.0.0.1:9/`
    private static func url(_ key: String, _ standard: String) -> URL {
        UserDefaults.standard.string(forKey: key).flatMap(URL.init(string:)) ?? URL(string: standard)!
    }
}
