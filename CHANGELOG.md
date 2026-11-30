# Changelog

All notable changes to dotcom.os. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- **The bubble, a quarter a day.** The banner now lives through the dot-com bubble in order: every day since you installed is one quarter, from Q1 1995 through the March 2000 peak, the crash, the 2002 bottom and a short Web 2.0 act, then a new lap. The Nasdaq, the valuation, the burn rate, the status and the headlines all follow it. Revenue stays $0.
- `dotcom banner year <year>` pins it to one year (or a quarter, like `2000q1`); `auto` lets it move again.
- A new achievement, *Bagholder*, for riding it all the way to the bottom.
- `dotcom crash` marks where your banner is: "you are here".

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

[Unreleased]: https://github.com/shriyashzzz/dotcom-os/compare/v2.1.0...HEAD
[2.1.0]: https://github.com/shriyashzzz/dotcom-os/compare/v2.0.0...v2.1.0
[2.0.0]: https://github.com/shriyashzzz/dotcom-os/compare/v1.1.0...v2.0.0
[1.1.0]: https://github.com/shriyashzzz/dotcom-os/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/shriyashzzz/dotcom-os/releases/tag/v1.0.0
