# Changelog

All notable changes to dotcom.os. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- **Sixteen themes with a shape of their own**, each its own idea, and each showing the folder, the branch with ✱ ↑ ↓, the Python or Node version, the clock, the error of a failed command and how long a slow one took:
  - *the '90s and the dot-com era:* `win98` (every prompt is a window title bar; failures "performed an illegal operation"), `winamp` (your folder is the track on a green LCD), `http` (every prompt is a server response, `< HTTP/1.1 200 OK`), `dialup` (modem lights for git: SD to push, RD to pull, NO CARRIER on failure) and `arcade` (score points, lose lives, GAME OVER);
  - *paper:* `receipt` (numbered items, failures stamped VOID), `spreadsheet` (a row of cells, a `#VALUE!` error, you type into the formula bar), `blueprint` (a title block, a dimension line for slow commands) and `script` (`INT. APP/SRC — MAIN — DAY`);
  - *a metaphor:* `metro` (your path is a subway line), `weather` (a forecast for your repo), `vitals` (a heart monitor, with CPU, memory and battery measured in the background), `mission` (repo, stage and vehicle; failures are an ABORT) and `heist` (a ransom note in red, black and white: your folder on a cut-out scrap, a failure trips the alarm);
  - *modern:* `pill` (one soft tag per fact) and `swiss` (labels, a rule and one red).
- In a narrow window these themes drop the badges and then the clock before anything else, so the folder, branch and error always fit.

### Removed

- **The `lime` and `tangerine` themes**, which repeated colors already in `aqua-night` and `sunset`. Settings that name them get those two instead.

### Fixed

- The **clock screensaver** sits in the middle of the screen, the date centered under it, and drifts only a few cells a minute instead of jumping anywhere.
- **soft-silver and sunset are easier to read:** the quiet color (folders above the one you're in, badges, the clock) is brighter, and in soft-silver your name no longer looks like ordinary text.

### Changed

- **Every built-in theme is dark now.** `bondi`, `dos`, `pager`, `receipt`, `spreadsheet` and `swiss` had light backgrounds, which other programs' colors (`ls`, `git`, npm) and the selection weren't made for, and which most terminals don't switch to at all. They keep their ideas: `bondi` is Bondi blue on the deep sea, `dos` is gray on black like the real thing, `pager` is backlit, and the paper themes are printed in light ink on dark.
- **The Claude Code plugin follows your theme as you change it**: it reads your settings again after every reply (and every few seconds), works out `auto` by the clock, and knows the themes you made yourself.
- **Tab shows a menu, with what each choice does,** for every `dotcom` subcommand, theme, screensaver, banner style and mod (`dotcom pet <Tab>`: feed, name). `dotcom <Tab>` on its own lists just the names, in three groups (commands, mods, switches); type a letter or two and the few that match come with descriptions. Where you type your own words, it says so (`dotcom away <Tab>`: or type a message, like: lunch, back at 1), and a single choice (like `on`) is listed, never typed in for you. `dotcom mods on <Tab>` offers only the mods that are off.
- `dotcom away` on its own says how to add a message, and asked again, how long you've been away.
- **A mod switches with its own name,** like every other setting: `dotcom pet on`, `dotcom np off`, `dotcom guard off`. On its own, `dotcom guard` (or any mod without a command) says how it's set. `dotcom mods on|off <name…>` still works, for several at once. Because `on` and `off` now always switch the mod, `dotcom away back` ends an away message and `dotcom focus stop` stops a timer. The old `dotcom away off` and `dotcom focus off` switch the mod off, end the away message or timer too, and say so.

## [2.2.0] - 2026-12-01

The "where am I" release.

**Upgrading from 2.1:** a few keys and looks change for everyone.

- **Ctrl+A** still jumps to the start of the line, and also selects the line: Delete right after it clears the line. Any other key (typing, arrows, Ctrl+K) works as before.
- **A selection you stop on is copied** after half a second (Terminal.app never passes Cmd+C to the shell); `dotcom autocopy off` leaves your clipboard alone.
- Your **name is hidden** on your own computer; `dotcom username on` brings it back.
- `»` and `✦` are gone from the prompt.

`dotcom keys off` puts every key back the way it was.

### Added

- **Mods: eighteen add-ons in `dotcom mods`**, each one file in `lib/mods/`, switched with `dotcom mods on|off <name>`:
  - *useful:* `eta` (slow commands say how long they usually take, learned from history), `back` (Back and Forward for folders), `fav` (folder favorites), `notes` (sticky notes on folders), `ask` (`?? tar` for examples: yours, tldr, the manual), `hint` (Dial points out aliases you already have), `please` (your last command, with sudo), `copy` (last command, folder path or a file to the clipboard), `servers` (running dev servers in the prompt) and `speed` (load time, part by part);
  - *safety and focus:* `guard` (asks before `rm -rf ~`, a force-push to main, `reset --hard` with changes…), `privacy` (keeps API keys and passwords out of history), `focus` (a timer in the prompt) and `recap` (today's newsletter, for standups);
  - *fun:* `pet` (a pocket pet that eats commits), `away` (an away message, and what finished meanwhile), `nowplaying` (the song that's playing) and `tip` (tip of the day).
  - Writing your own is one file with a few hooks; see the README.
- **Select text like in any text field.** Shift+← / → select a character at a time, Option+Shift+← / → a word, Shift+↑ / ↓ to the start or end of the line, and Ctrl+A goes to the start with the line selected, so Ctrl+A then Delete clears it. Delete removes a selection, typing or pasting replaces it, and Ctrl+Z undoes. `dotcom keys off` puts every key back.
- **Cmd+C copies a keyboard selection.** Terminal.app keeps Cmd+C for itself, so a selection goes to the clipboard once you stop selecting for half a second. A selection you delete or type over isn't copied, and clipboard managers see one copy, not every step; `dotcom autocopy off` leaves the clipboard alone.
- The selection is drawn in the theme's colors.
- The Terminal.app profile sends Shift+↑ / ↓, Option+Shift+← / → and Shift+Home / End to the shell.
- **A hit counter** in the banner's stats: every command you run today is a visitor, `visitor #000042 today`.
- **A clock screensaver:** just the time and date in big digits, moving once a minute so nothing burns in. `dotcom screensaver style clock` keeps it.
- **You've got mail!** A long command that finishes while you're in another app says so.
- **The one-line install brings what it needs.** On Linux it offers to install zsh and git with your package manager, on a Mac it opens Apple's installer for git, and it offers to make zsh your login shell when it isn't.
- **Key-press tests**: `tests/keys.py` types into a live shell and checks the result. 242 tests in all.
- **`tools/record.py`** re-records the README and website pictures from the real theme, in a made-up home folder. The demo, theme list, git, typo and timer pictures and the link preview are retaken with the new prompt.
- **Technical documentation** on the website (`docs.html`), organized the way good docs are: a quick start with what you should see at each step, guides sorted by what you want to do, reference tables with every command, switch and setting and its default, notes and warnings set apart, troubleshooting with where to get help, and credits.
- **Your own mods** go in `~/.config/dotcom-os/mods/`, where updates leave them alone. A mod there with a built-in's name replaces it, and a group of your own gets its own heading in `dotcom mods`.
- **The bubble, a quarter a day.** The banner now lives through the dot-com bubble in order: every day since you installed is one quarter, from Q1 1995 through the March 2000 peak, the crash, the 2002 bottom and a short Web 2.0 act, then a new lap. The Nasdaq, the valuation, the burn rate, the status and the headlines all follow it. Revenue stays $0.
- `dotcom banner year <year>` pins it to one year (or a quarter, like `2000q1`); `auto` lets it move again.
- A new achievement, *Bagholder*, for riding it all the way to the bottom.
- `dotcom crash` marks where your banner is: "you are here".

### Changed

- **You can find yourself at a glance.** Where you are comes first: the folder you're in is bold in the theme's folder color, the ones above it plain text. Inside a git repo the path starts at the repo (`app/src`), and elsewhere a long path keeps its last three folders (`…/b/c/d`). `DOTCOM_DIR_STYLE=full` and `DOTCOM_DIR_DEPTH` change that.
- **A calmer prompt.** Its parts are set apart by space instead of `»` (geocities and matrix keep their own separators), and the Python and Node badges are dimmed.
- **Your name shows when it tells you something:** over SSH, as root, or once you pick one with `dotcom name`. `dotcom username on` shows it always.
- **Git runs in the background.** The prompt shows up right away with the branch, and `✱ ↑ ↓` fill in when `git status` answers, so a big repo never makes you wait. `DOTCOM_GIT_ASYNC=off` waits instead. It never takes git's index lock, so it can't get in the way of your own `git commit`.
- **Uninstalling keeps your settings,** themes and mod data in `~/.config/dotcom-os`, in case you come back. `dotcom uninstall --purge` (or `uninstall.sh --purge`) removes them too.
- **The installer** finds your `.zshrc` when `ZDOTDIR` is set in `~/.zshenv`, keeps a symlinked `.zshrc` a symlink, keeps the first backup instead of overwriting it, and has a `--yes` option (or `DOTCOM_YES=1`) for unattended installs. With no terminal to ask, nothing waits.
- `dotcom update` says what went wrong: no connection, changes of your own in the downloaded copy, or a copy that has gone its own way. An update that downloaded but didn't install tries again next time.

- The dev-servers badge says `serving :3000`, so it isn't confused with the banner's `online 8d` (uptime), and the `servers` mod starts off: it shows every server on the computer, which surprised people on a first install.
- In the dos theme, a failed command is `General failure`; `Bad command or file name` is for commands that don't exist.
- Long lines in `/help`, `dotcom mods` and the tip of the day wrap at a space to fit the window, and badges that would push the prompt's first line past the edge are left out (where you are and the error always show).
- The installer ends by pointing at `/help`, `dotcom theme`, `dotcom animation off` and `dotcom uninstall`.

### Removed

- The `»` between the prompt's parts and the `✦` after it (geocities keeps its `~` and `☆`, matrix its `▸`).

### Fixed

- **Uninstall could cut the end off your `.zshrc`** when the line that ends the dotcom.os block was missing; it now changes nothing and says how to remove the block by hand. It also puts `.zshrc` back byte for byte, and removes a `.zshrc` the installer created.
- The theme list previewed the old prompt (`you » ~/code » ⎇ main ✦`); it now shows each theme as the prompt really looks.
- Error codes looked at only the first letter of one-word commands, so a failed `ls` or `cat` on its own could show `500` instead of `404`.
- Your own zsh options (`ksharrays`, `nounset`, `shwordsplit`, `octalzeroes`…) no longer break the prompt or the mods: every hook runs with zsh's defaults, the way Pure and Powerlevel10k do it.
- In vi mode, Backspace with nothing selected now does what vi mode's Backspace does.
- A cut-short download of the one-line installer runs nothing at all, instead of half of it.
- The theme loads with your own options set (`nounset`, `ksharrays`, `globsubst`…), and your aliases and functions (`mkdir -pv`, an `rm` function) stay out of its own housekeeping.
- Pressing Ctrl+C during the intro no longer skips the rest of your `.zshrc`: the intro plays just before the first prompt.
- In a huge repo, `git status` runs one at a time instead of piling up a new one at every prompt.
- The screensaver doesn't start over SSH, and rests after 30 minutes until you use the window again.
- Ctrl+Z at an empty prompt does what it did before (oh-my-zsh's fancy-ctrl-z resumes a job), and a job paused with Ctrl+Z isn't shown as an error.
- Option+Backspace deletes a selection.
- `dotcom reload` keeps your own Enter widget, and zsh-autosuggestions keeps its defaults when dotcom.os loads first.
- Tab completion works when compinit runs after the theme (oh-my-zsh's order).
- `dotcom claude` shows your limits without python3 (only the token counts need it).
- The `privacy` mod no longer mistakes words like `task-build` for keys.
- `dotcom update` updates a custom `DOTCOM_INSTALL_DIR`, and a 2.1 install there upgrades.
- The installer stops with a message when `.zshrc` is read-only, isn't confused by a `.zshenv` that prints something, and on a Mac notices when git is only Apple's placeholder. `--yes` never stops to ask.
- Uninstall puts `.zshrc` back exactly when other installers added lines after the block or the file had no final newline, and keeps files of yours in the install folder.
- The timer and the `eta` mod ignore dotcom's own commands, and estimates are rounded to whole seconds.
- Pasting over a selection replaces it, and Left or Right with a selection lands at its start or end, as in a text field.
- Tab completion works with no setup: if nothing started zsh's completion system by the first prompt, dotcom.os starts it.
- Dial's speech bubble and dotcom's messages wrap to fit the window, a very long branch name is shortened, and `/help` opens in a pager when it's taller than the window.
- `404` shows only when the file or folder really isn't there, `403` when you can't read it, and a failed pipeline is a plain `500`. Ctrl+C on a half-typed line (or backing out of guard's warning) isn't an error.
- Deep in a repo the path keeps the repo's name: `app/…/deep/er`.
- `dotcom them` suggests `dotcom theme`, and `dotcom focus` refuses minutes that aren't a whole number.
- `dotcom uninstall --purge` works after a plain uninstall, uninstall cleans up the backup when it matches the restored `.zshrc` (and both backups when it made the `.zshrc`), and the installer only says it saved a backup when it did. If your shell isn't zsh yet, the installer says a new window won't show dotcom.os until you switch.

### Security

- **Folder and branch names can't send escape codes to your terminal.** A folder name or a repo's `HEAD` file with control characters in it is shown as `^[…` instead of changing your window title or clipboard.
- **Uninstall only deletes a folder the installer made** (it leaves a marker), never your home folder or one that was already full, whatever `DOTCOM_INSTALL_DIR` says; the installer refuses such a folder too.
- What mods keep (the recap log, estimates, notes) is readable only by you, and lines you keep out of your history (`hist_ignore_space`, `HISTORY_IGNORE`, history switched off, or a key the `privacy` mod spots) stay out of it.
- **`dotcom screensaver <minutes>` could close your shell.** It set zsh's idle timer but lost the screensaver the timer starts, so zsh exited after that many idle minutes. The timer now always has its screensaver, and a test checks it.
- **A repo you download can't run code through the prompt.** `git status` ignores a repo's own `core.fsmonitor` and hooks.
- A selection that looks like a key or password is never copied to the clipboard.

## [2.1.0] - 2026-11-30

The screensavers, personalities and Claude release.

### Added

- **Seven more screensavers:** bounce, burn, rain, tank, popups, y2k and modem join the starfield. A random one plays each time; `dotcom screensaver list`, `try` and `style` pick one.
- **Six themes with their own personality:** geocities, irc, dos, ticker, matrix and pager each have their own prompt layout and their own words for errors, typos and slow commands. In the ticker theme your prompt is your own stock.
- **Claude support:** `dotcom claude` shows your 5-hour and weekly limits and every token Claude Code has used on this computer; `dotcom claude on` adds a badge to the prompt.
- **A dotcom.os mod for Claude Code:** a stock-ticker status line with your limits, MARGIN CALL toasts, dot-com spinner words, a welcome banner and `/dotcom`. Installable from this repo as a plugin marketplace.
- **Achievements**, **Dial the helpful modem**, **`dotcom stock`**, **holidays** (418 I'm a teapot on April 1) and **`dotcom webring`**.
- 50 more made-up headlines.

### Fixed

- The logo banner style looked squashed. It's redrawn with a taller 5×7 pixel font: four rows high, with room between the letters.
- A screensaver that started by itself after idle minutes ignored keys; any key now stops it again.
- Tab completion now reaches every `dotcom` subcommand, including `webring`, `screensaver` and `banner`.
- `dotcom webring` notices when you change `DOTCOM_WEBRING_DIRS`, and finds your project through symlinks.
- Achievements save even with zsh's `noclobber` option, and Ctrl+C no longer counts as a failed command.

### Changed

- `/help` shows how to pick a theme, a banner style and a screensaver, and what each is set to now.
- The code lives in `lib/`, one file per feature, and each screensaver has its own file in `lib/screensavers/`.

## [2.0.0] - 2026-11-30

The extremely modded release.

### Added

- **Error codes like a web server.** Failed commands show `404 not found`, `403 forbidden`, `408 timeout` (Ctrl+C) or `500 server error` instead of always `404`.
- **Typo suggestions.** Unknown commands answer with `✖ 404 page gti not found` and `did you mean git status ?`.
- **Download timer.** Commands that take 3 seconds or more print `⏱ downloaded in 42.0s @ 56k`.
- **Git status.** `✱` for uncommitted changes, `↑2` for commits to push, `↓1` for commits to pull.
- **Clock** on the right side of the prompt.
- **Language badges** for the active Python environment and the Node version in projects with a `package.json`.
- **Tidy history.** Once you press Enter, the two-line prompt shrinks to `➜ command`.
- **Banner styles:** `ticker`, `logo`, `matrix` and `minimal` (`dotcom banner style <name>`).
- **Random headlines** from the dot-com era in the banner, all made up.
- **Live stats** in the banner: uptime and today's commits.
- **Easter eggs:** `dotcom ipo`, `dotcom y2k` and `dotcom crash`.
- **Sounds** (off by default): an original dial-up sound when a window opens and a chime when a long command finishes.
- **Notifications** when a command that took 30 seconds or more finishes while you're in another app.
- **Screensaver.** A starfield after 10 idle minutes at an empty prompt; any key brings the screen back.
- **Theme maker:** `dotcom theme create <name>` asks for seven colors and works out the rest.
- **Bondi**, a light theme.
- **Auto themes:** `dotcom theme auto [day] [night]` switches by the clock.
- **`dotcom update`** pulls the newest version.
- **One-line installer** (`get.sh`) and a `dotcom-os.plugin.zsh` for zsh plugin managers.
- **Tests and CI**: 58 tests on macOS and Linux, plus shellcheck.
- Every feature can be switched with `dotcom <switch> on|off`, and `/help` lists them all.

### Changed

- **macOS and Linux.** The installers stop on Windows shells (Git Bash, MSYS2, Cygwin), and the theme doesn't load there.
- The git branch comes from a single `git status` call instead of `vcs_info`.
- The uninstaller also removes saved settings and your own themes.

## [1.1.0] - 2026-11-30

### Added

- Six color themes and `dotcom theme <name>`; in Terminal.app the window colors follow.
- The `dotcom` command and `/help`, with tab completion.
- Settings saved in `~/.config/dotcom-os/config`.
- `dotcom banner`, `dotcom animation`, `dotcom name`, `dotcom preview`, `dotcom reload` and `dotcom uninstall`.

### Changed

- Colors are always hex. Terminals without 24-bit color get the closest of the 256 standard colors.

## [1.0.0] - 2026-11-30

### Added

- The two-line prompt: name, folder and git branch, with `✖ 404` after a failed command.
- The startup banner with a dial-up intro and a Nasdaq ticker.
- A Terminal.app profile with the Soft silver colors and the Monaco font.
- `install.sh` and `uninstall.sh`. The installer can make the profile Terminal's default and opens a themed window when it's done.

### Fixed

- The intro no longer starts a `sleep` process every frame, which made Terminal's title flicker.
- The installer looks for the profile under the name Terminal gives it, `dotcom-os`.

[Unreleased]: https://github.com/shriyashzzz/dotcom-os/compare/v2.2.0...HEAD
[2.2.0]: https://github.com/shriyashzzz/dotcom-os/compare/v2.1.0...v2.2.0
[2.1.0]: https://github.com/shriyashzzz/dotcom-os/compare/v2.0.0...v2.1.0
[2.0.0]: https://github.com/shriyashzzz/dotcom-os/compare/v1.1.0...v2.0.0
[1.1.0]: https://github.com/shriyashzzz/dotcom-os/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/shriyashzzz/dotcom-os/releases/tag/v1.0.0
