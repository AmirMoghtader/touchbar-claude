# Touchbar Claude

A little Claude guy on your MacBook Touch Bar that shows what Claude Code is doing!

> This is a fork of [nokzon/touchbar-claude](https://github.com/nokzon/touchbar-claude) by [Janelle Tan](https://github.com/nokzon), who made the app and the mascot. It isn't made by or affiliated with Anthropic.

## What this fork adds

**Tap a session to see what it's doing**, live, next to the others:

<img width="1004" alt="Touch Bar: the API docs session selected, Running a command 13s, Working for 1m 13s, with the other sessions' buttons beside it" src="docs/images/selected-session.png" />

| Tap | What happens |
|---|---|
| A session button | Selects it: the step it's on and for how long, and how long it has been working in all |
| The selected one again | Opens its chat or Terminal tab |
| The mascot | Back to all the buttons |

Once it has finished, it shows how long the work took, and nothing keeps counting. What a command says is never shown or saved, as it could hold a password.

**It tells you when the connection drops**, instead of saying "Thinking" forever:

<img width="1004" alt="Touch Bar: a sleepy mascot with crossed-out signal bars, No internet, Check your Wi-Fi or VPN" src="docs/images/no-internet.png" />

<img width="1004" alt="Touch Bar: a sleepy mascot with crossed-out signal bars, Can't reach Claude, Check your VPN" src="docs/images/cant-reach-claude.png" />

| The bar says | Means |
|---|---|
| No internet | Nothing can be reached |
| Can't reach Claude | The internet works, but Claude doesn't answer or refuses your location: often a VPN that dropped |

**It's much lighter.** Measured on a 13-inch M1 MacBook Pro with long chats (about 230 and 290 MB) open:

| | Before | This fork |
|---|---|---|
| CPU (of one core) | about 11% | about 1–3% |
| Memory | about 570 MB | about 15–20 MB |

It reads only the last 4 MB of each chat's history instead of loading all of it, and draws 8 times a second instead of 30, 4 when Claude is idle, and once a second when you have been away long enough for the Touch Bar to turn off. The hook that Claude Code runs around every tool is now one small program instead of a script that started about 20, so it takes about 5 ms instead of 90.

**"Thinking" is right again after a command.** The bar used to keep saying "Running a command" once the command had finished.

<img width="1004" alt="Touch Bar: the mascot building a wall, with the running command and how long it has taken" src="docs/images/running-command.png" />

With several sessions open you see a button for each: tap one to see this for it. To always see words instead of buttons, untick **Show session buttons** in the menu bar icon.

### What it sends

While Claude works, one empty request to `api.anthropic.com` every 30 seconds, just to see whether it answers. If it doesn't, one to `captive.apple.com` to tell a dead connection from a blocked one, repeated every 10 to 30 seconds until the connection is back. No account, chat or personal data is sent. While Claude is idle and the connection is fine, nothing is sent, apart from one check when your network changes.

<br>

<img width="900" alt="image" src="https://github.com/user-attachments/assets/f6561446-86c8-4908-834e-499452944474" />

<br>

## What it shows (╭ರ_•́)

### Several sessions: a button for each

With two or more Claude Code sessions, the bar shows a session button for each one, so you can see which needs you. To turn this off, untick **Show session buttons** in the menu bar icon.

<img width="1004" alt="Touch Bar with five session buttons: login bug asking for permission, dark mode finished, billing and API docs working, website idle" src="docs/images/chips-needs-you.png" />

<img width="1004" alt="Touch Bar with four session buttons: dark mode finished, billing, API docs and login bug working" src="docs/images/chips-working.png" />

| Session button | Means |
|---|---|
| Orange | Asking for permission, and for how long |
| Green | Finished, your turn. Once you tap it, it turns grey and moves behind the working ones |
| Spinner | Working |
| Grey ring | Idle |

Session buttons are sorted by who needs you most. Each shows the session's name (the one in `claude agents` and the tab title), else its git branch or project. If they don't all fit, the row fades at the edge: drag it sideways to see the rest.

### One session

With one session, the bar shows what it's doing in words:

#### Ready

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-20 at 5 11 59 PM" src="https://github.com/user-attachments/assets/058f16f5-76c1-4f45-9292-b77e7c42cda8" />

<br>

#### Building

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-20 at 5 12 16 PM" src="https://github.com/user-attachments/assets/f3cc5c26-6fd3-4e77-859f-e0691de239e5" />

<br>

#### Needs you

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-20 at 5 14 10 PM" src="https://github.com/user-attachments/assets/0b59dc49-53f1-4e6f-96f6-c5e7075de15d" />

<br>

#### Done

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-20 at 5 12 22 PM" src="https://github.com/user-attachments/assets/a2861c89-4eed-4410-bb4d-6cda91e292b5" />

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-20 at 5 12 19 PM" src="https://github.com/user-attachments/assets/7c75d239-2dea-45ea-bd3e-bbdf167442d4" />

<br>
<br>

## Tap and hold (｡- .•)

- **Tap a session button** to see what it's doing, and tap it again to jump to it: its Terminal tab, or its chat in the Claude app. With one session, tap the mascot to jump to it.
- **Hold a session button** (or the mascot) to see its details. Hold again to close them.

<img width="1004" alt="Touch Bar showing the held billing session button, then its details: model, context, 5-hour and weekly usage, project and branch" src="docs/images/chip-details.png" />

### What the details show

| Detail | Claude app | Terminal |
|---|:---:|:---:|
| Model and effort | ✓ | ✓ |
| Context used | ✓ | ✓ |
| Context limit | – | ✓ |
| 5-hour and weekly usage | – | ✓ |
| Project and branch | ✓ | ✓ |

#### Claude app

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-30 at 1 19 04 AM" src="https://github.com/user-attachments/assets/8e0b7f41-957c-474d-b4ed-5280b057588b" />

<br>

#### Terminal

<img width="1085" height="30" alt="Touch Bar Shot 2026-11-30 at 1 20 00 AM" src="https://github.com/user-attachments/assets/5912ab0d-c8c7-4812-9372-39adf184c05e" />

<br>

### Jumping to a session

- **Terminal:** opens the session's tab (for background sessions, its `claude agents` tab).
- **Claude app:** opens the session's chat.
- **Other apps** (iTerm, VS Code): the app comes forward.

The first tap asks whether Touchbar Claude may control Terminal: click **Allow**. You can change it later in System Settings → Privacy & Security → Automation. To check it:

```bash
~/touchbar-claude/install.sh --check
```

<br>

### Why can't I see my usage limits? (≖_≖ )

Claude Code only shares them in Terminal, and only with a Claude subscription (not API keys). They're hidden when they might be out of date, so if they're missing, send a message in that session and hold its session button again.

Using your own status line? See [Already have a status line?](#already-have-a-status-line)

<br>

## Install („• ֊ •„)

You need a MacBook Pro with a Touch Bar, and Apple's Command Line Tools to build it (if they're missing, the installer tells you how to get them).

Paste this into Terminal:

```bash
git clone https://github.com/AmirMoghtader/touchbar-claude.git ~/touchbar-claude && ~/touchbar-claude/install.sh --login
```

That builds the app, adds its Claude Code hooks, and starts it now and whenever you log in (leave off `--login` to start it yourself). Sessions already open show up after their next prompt.

### Already have a status line?

If it's a shell script, run `./install.sh` in Terminal and type `y` when it asks to add a line to it. That way the context limit and usage still show on the Touch Bar. It keeps a backup, and `./install.sh --uninstall` takes the line out again.

To add it yourself, put this near the top of your status line script:

```bash
input=$(cat)
[ -x "$HOME/.claude/claudebar/claudebar-statusline.sh" ] && printf '%s' "$input" | "$HOME/.claude/claudebar/claudebar-statusline.sh"
```

If your script already has a line like `input=$(cat)`, add only the second line below it, using your own variable name.

Thanks to [@TheIrrelevant](https://github.com/TheIrrelevant) for the tip!

<br>

## Everyday use (๑'ᵕ'๑)⸝*

You only need to install once. After that:

- **Start it** (if you didn't use `--login`): `open ~/touchbar-claude/build/Touchbar\ Claude.app`
- **Preview an animation:** menu bar icon → Preview animation
- **Stop it:** menu bar icon → Quit Touchbar Claude
- **Check it may switch Terminal tabs:** `~/touchbar-claude/install.sh --check`
- **After changing the code:** `~/touchbar-claude/install.sh` rebuilds and restarts it

<br>

<img width="307" height="233" alt="image" src="https://github.com/user-attachments/assets/55aa0922-937b-41c1-bb30-450b2f58749b" />

<br>

## Updating 〜⁠(⁠꒪⁠꒳⁠꒪⁠)⁠〜

Touchbar Claude doesn't update itself. To get the latest version:

```bash
~/touchbar-claude/install.sh --update
```

That gets the latest version, rebuilds and restarts it.

To hear about new versions, click **Watch → Custom → Releases** at the top of the GitHub page.

<br>

## Uninstall (•́ ᴖ •̀)

```bash
~/touchbar-claude/install.sh --uninstall && rm -rf ~/touchbar-claude
```

That removes its hooks, files and start-at-login, then deletes the app. Your own hooks and status line stay, and your settings from before the last install are in `~/.claude/settings.json.claudebar-backup`.

<br>

## Credits

The mascot's animations were helped along by [Reverse-Engineering Claude.ai's Mascot Animations with SVG and GSAP](https://tympanus.net/codrops/2026/05/05/reverse-engineering-claude-ais-mascot-animations-with-svg-and-gsap/) on Codrops.

<br>

## License

Made by [Janelle Tan](https://github.com/nokzon); changes in this fork by [Amir Hossein](https://github.com/AmirMoghtader). Released under the [MIT License](LICENSE).

If you share or build on this, please keep the copyright notice and link back here.

The MIT License also applies to all earlier versions of this project.
