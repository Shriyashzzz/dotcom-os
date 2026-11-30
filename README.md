# dotcom.os

<p align="center">
  <a href="https://github.com/shriyashzzz/dotcom-os/actions/workflows/ci.yml">
    <img src="https://github.com/shriyashzzz/dotcom-os/actions/workflows/ci.yml/badge.svg" alt="CI" />
  </a>
  <img src="https://img.shields.io/badge/platform-macOS%20%7C%20Linux-b9c8e6" alt="macOS | Linux" />
  <img src="https://img.shields.io/badge/shell-zsh-8fb3ff" alt="zsh" />
  <img src="https://img.shields.io/badge/license-MIT-9fd3a8" alt="license" />
</p>   

A zsh prompt straight out of the 2000 tech boom. Dial up, check the Nasdaq, get back to work.

**[Visit the dotcom.os, Inc. homepage →](https://shriyashzzz.github.io/dotcom-os/)**

![dotcom.os demo](assets/demo.gif)

Back then everyone was getting rich writing HTML. Your terminal can at least look the part.

## Features

**Prompt**
- **Web-server error codes.** A failed command shows `✖ 404 not found`, `403 forbidden`, `408 timeout` (Ctrl+C) or `500 server error`.
- **Typo help.** `gti status` answers `✖ 404 page gti not found` and `did you mean git status ?`
- **Download timer.** Slow commands print `⏱ downloaded in 42.0s @ 56k`.
- **Git at a glance.** Branch, `✱` for uncommitted changes, `↑2` to push, `↓1` to pull.
- **Clock** on the right, plus **badges** for your Python environment and Node version.
- **Tidy history.** Old prompts shrink to `➜ command`, so scrolling back stays clean.

**Banner**
- A one-second **dial-up intro**, then a banner in one of four **styles**: ticker, logo, matrix or minimal.
- **The bubble, a quarter a day.** Each day is the next quarter from 1995 to the crash: the Nasdaq, the valuation, the burn rate and the (made up) headlines follow along. Revenue stays $0.
- **Live stats**: uptime and today's commits.

**Look**
- **Thirteen themes.** Seven color schemes, plus six with a whole personality: **geocities**, **irc**, **dos**, **ticker** (your prompt is your own stock), **matrix** and **pager**. Make **your own** with `dotcom theme create`.
- **Auto themes** that switch between a day and a night theme by the clock.

**Screensavers**
- **Eight of them**, after 10 idle minutes: a starfield, a bouncing logo that earns a billion per corner, money burning in an ASCII fire, dot-com rain, a startup aquarium with a market crash, pop-up ads until the computer gives up, a Y2K countdown, and a 56k modem that never finishes.

**Claude**
- **`dotcom claude`**: your Claude account statement, with the 5-hour and weekly limits and every token Claude Code has used on this computer.
- **A mod for Claude Code itself**: a stock-ticker status line (`$CLAUDE 5h 34% · wk 12% · MARKET OPEN`), a MARGIN CALL when a limit runs low, and dot-com spinner words.

**Extras**
- **Achievements:** ★ ACHIEVEMENT UNLOCKED ★ banners for things like your first 404 or a five-minute command.
- **Dial, the helpful modem**, pops up after three failed commands in a row.
- **Holidays:** Y2K eve, Nasdaq Peak Day, and on April 1 every error is `418 I'm a teapot`.
- **`dotcom webring`** hops between your git projects, 1998-style.
- **Sounds** (off by default): an original dial-up sound and a "done" chime.
- **Notifications** when a long command finishes while you're in another app.
- **Easter eggs:** `dotcom ipo`, `dotcom y2k`, `dotcom crash` and `dotcom stock`.
- **`/help`** lists everything, and every feature has an on/off switch.

Plain zsh: no frameworks, no Nerd Fonts, nothing extra to install, and it works with or without oh-my-zsh. The prompt builds in about 20 ms.

## Requirements

- **macOS or Linux.** Windows isn't supported.
- zsh 5.7 or newer: the default shell on macOS since Catalina; on Linux, install it with your package manager (`sudo apt install zsh`, `sudo dnf install zsh`…)
- git, if you want the branch shown (on a Mac: `xcode-select --install`)
- python3, only for the token counts in `dotcom claude`
- A terminal with Unicode support. Terminals with 24-bit color (Terminal.app on macOS 26+, iTerm2, Ghostty, WezTerm, kitty, GNOME Terminal, Konsole, VS Code) get the exact colors; others get the closest match.

The Terminal.app profile is Mac-only. On Linux, sounds play with `paplay` or `aplay` and notifications use `notify-send`, when those are installed; without them, those features quietly stay off.

## Install

### One line

```sh
curl -fsSL https://raw.githubusercontent.com/shriyashzzz/dotcom-os/main/get.sh | bash
```

This downloads dotcom.os to `~/.local/share/dotcom-os` and runs the installer from there. It's also where `dotcom update` gets new versions from.

### With git

```sh
git clone https://github.com/shriyashzzz/dotcom-os.git
cd dotcom-os
./install.sh
```

Either way, the installer:

1. copies the theme to `~/.dotcom-os`
2. backs up your `~/.zshrc` to `~/.zshrc.dotcom-os.bak` and adds one `source` line to the end of it
3. on macOS, offers to import the Terminal.app color profile and make it the default for new windows, then opens one so you can see it right away

Running it again updates the theme without adding a second line.

### With a plugin manager

dotcom.os ships a `dotcom-os.plugin.zsh`, so plugin managers pick it up like any other plugin.

<details>
<summary>oh-my-zsh</summary>

```sh
git clone https://github.com/shriyashzzz/dotcom-os.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/dotcom-os
```

Then add `dotcom-os` to `plugins=(...)` in `~/.zshrc`, and set `ZSH_THEME=""` so your old theme stops loading.
</details>

<details>
<summary>antidote</summary>

Add this line to your `.zsh_plugins.txt`:

```
shriyashzzz/dotcom-os
```
</details>

<details>
<summary>zinit</summary>

```sh
zinit light shriyashzzz/dotcom-os
```
</details>

<details>
<summary>By hand</summary>

Add this to the end of your `~/.zshrc`:

```sh
source /path/to/dotcom-os/dotcom-os.zsh
```
</details>

## Commands

Type `/help` any time to see these, plus your current settings. Tab completion works for all of them.

| Command | What it does |
| --- | --- |
| `dotcom theme` | list the themes, each with a preview |
| `dotcom theme <name>` | switch theme, e.g. `dotcom theme aqua-night` |
| `dotcom theme auto [day] [night]` | one theme by day, another by night |
| `dotcom theme create <name>` | make your own theme |
| `dotcom theme delete <name>` | delete one you made |
| `dotcom banner style <name>` | `ticker`, `logo`, `matrix` or `minimal` |
| `dotcom banner year <year>` | pin the bubble to one year, like `1999` or `2000q1` (`auto` moves it again) |
| `dotcom preview` | replay the startup intro |
| `dotcom screensaver` | start the screensaver now |
| `dotcom screensaver list` | all eight, and which one is picked |
| `dotcom screensaver try <name>` | preview one, e.g. `try burn` |
| `dotcom screensaver style <name>` | pick one, or `random` (the default) |
| `dotcom screensaver <minutes>` | idle minutes before it starts, or `off` |
| `dotcom claude` | your Claude limits and token usage |
| `dotcom stock` | your session as a stock chart |
| `dotcom achievements` | your trophy case |
| `dotcom webring [next \| prev \| random \| list]` | hop between your git projects |
| `dotcom name <name>` | change the name in the prompt (`--reset` to undo) |
| `dotcom ipo` · `dotcom y2k` · `dotcom crash` | just for fun |
| `dotcom reload` | reload after editing the theme files |
| `dotcom update` | get the newest version |
| `dotcom uninstall` | remove dotcom.os |
| `dotcom help`, `/help` | the help screen |

Your choices are saved in `~/.config/dotcom-os/config`, so they stick in every new window.

### Switches

Every feature turns on or off with `dotcom <switch> on|off`:

| Switch | Default | What it controls |
| --- | --- | --- |
| `banner` | on | the startup banner |
| `animation` | on | the dial-up intro, ticker and rain |
| `headlines` | on | a random dot-com headline in the banner |
| `stats` | on | uptime and today's commits in the banner |
| `timer` | on | "downloaded in 42s" after slow commands |
| `clock` | on | the time on the right |
| `tidy` | on | old prompts shrink to `➜ command` |
| `gitstatus` | on | `✱`, `↑` and `↓` next to the branch |
| `badges` | on | Python environment and Node version |
| `claude` | **off** | Claude's limits in the prompt and the banner |
| `typos` | on | 404 + "did you mean" for unknown commands |
| `achievements` | on | ★ ACHIEVEMENT UNLOCKED ★ banners |
| `mascot` | on | Dial, the helpful modem, after three errors |
| `sound` | **off** | dial-up sound and a "done" chime |
| `notify` | on | a notification when a long command finishes |

## Reading the prompt

```
●●● shriyash » ~/code/app » ⎇ main ✱ ↑2 ↓1 » py app » node 22.11 ✦  ✖ 404 not found
➜                                                                           2:05pm
```

| Part | Meaning |
| --- | --- |
| `⎇ main` | the git branch |
| `✱` | changes you haven't committed |
| `↑2` | 2 commits to push |
| `↓1` | 1 commit to pull |
| `py app` | the active Python environment |
| `node 22.11` | the Node version, in folders with a `package.json` |
| `✖ 404 not found` | the command wasn't found, or a `cd`/`ls`/`cat` target doesn't exist |
| `✖ 403 forbidden` | not allowed to run it |
| `✖ 408 timeout` | you stopped it with Ctrl+C |
| `✖ 500 server error` | any other failure |

## Themes

![The theme list](assets/themes.png)

| Theme | Look |
| --- | --- |
| `soft-silver` | quiet pastels on late-night navy (default) |
| `aqua-night` | bright aqua, tangerine and lime on deep navy |
| `tangerine` | warm orange and gold on dark brown |
| `ice` | icy cyan and lavender, cool and calm |
| `lime` | lime green on neutral graphite |
| `sunset` | Y2K hot pink, peach and cyan on purple |
| `bondi` | light: frosty white and teal |
| `geocities` | your 1997 homepage: rainbow name, errors are UNDER CONSTRUCTION, slow commands ask you to sign the guestbook |
| `irc` | the prompt is a chat line, `[14:05] <you@code(main)>`; errors are server notices, slow commands a netsplit |
| `dos` | a beige office PC: `C:\USERS\YOU\CODE [MAIN]>` and Bad command or file name |
| `ticker` | you are a stock: `$YOU 104.20 ▲ +4.20%`, up when commands work, TRADING HALTED when they fail |
| `matrix` | wake up, you… and failed commands are déjà vu |
| `pager` | a 1997 beeper LCD: ALL CAPS, PAGE FAILED 911 |

The last six change more than colors: each has its own prompt layout and its own words for errors, typos and slow commands.

In Terminal.app, switching themes also changes the window background, text and cursor colors of the dotcom-os profile, so every window using it changes at once. In other terminals the prompt changes and the background stays whatever your terminal is set to.

### Make your own

```sh
dotcom theme create retro-wave
```

It asks for seven colors (background, text, your name, the folder, the branch, the ✦ accent and errors) and works out the rest. Themes are saved in `~/.config/dotcom-os/themes/<name>.theme` as plain `key=#hex` lines, so you can also write or share them by hand.

### Day and night

```sh
dotcom theme auto bondi sunset
```

uses Bondi from 7:00 and Sunset from 18:00. Change the hours with `DOTCOM_DAY_STARTS` and `DOTCOM_NIGHT_STARTS`.

## Banner styles

![The banner through the bubble: the ticker at the March 2000 peak and in the 2001 crash, the logo in late 1999, and matrix at the 2002 bottom](assets/banners.png)

```sh
dotcom banner style logo
dotcom preview
```

The headlines are made up; no real companies were harmed.

### The bubble, a quarter a day

Your banner lives through the dot-com bubble, in order. Every day since you installed dotcom.os is one quarter, starting at Q1 1995:

| When | Nasdaq | Valuation | Status | The headlines |
| --- | --- | --- | --- | --- |
| 1995–1996 | ~1,000 ▲ | $2M and up | ONLINE | what's a home page? |
| 1997–1999 | climbing ▲ | hundreds of millions | ONLINE | IPOs, ping-pong tables, .com in every name |
| Q1 2000 | 5,048 ▲ | $1,200,000,000 | ONLINE | the peak |
| 2000–2001 | falling ▼ | falling | BUSY SIGNAL | layoffs and office chairs on auction |
| 2002 | 1,172 ▼ | $3 | OFFLINE | the office is a sandwich shop |
| 2003 | climbing ▲ | $50,000 and up | REBOOTING | Web 2.0 |

Revenue stays $0 the whole way. After 2003 a new company is founded and it starts over: 36 days a lap. Ride it all the way to the bottom and you unlock *Bagholder*. `dotcom crash` marks where you are on the chart.

Like one year best? `dotcom banner year 1999` keeps it there, and `dotcom banner year auto` lets it move again.

## Just for fun

![dotcom ipo and dotcom crash](assets/extras.gif)

- `dotcom ipo` takes your terminal public.
- `dotcom y2k` relives midnight, December 31, 1999.
- `dotcom crash` charts the Nasdaq from 1995 to 2002, from approximate quarterly closes.

## Screensavers

After 10 idle minutes at an empty prompt, a random one of these takes over. Any key brings everything back exactly as it was.

| Name | What happens |
| --- | --- |
| `stars` | fly through a starfield |
| `bounce` | the logo bounces around; every corner adds a billion to your valuation |
| `burn` | dollar bills fall into an ASCII fire, with a running total |
| `rain` | it's raining dot-com: IPO, SYNERGY, EYEBALLS, VAPORWARE |
| `tank` | a startup aquarium; when the market crashes every fish goes belly up, then a new batch IPOs |
| `popups` | pop-up ads pile up until the computer runs out of memory |
| `y2k` | a giant clock counts down to midnight, 1999, and rolls over to 1900 |
| `modem` | a 56k modem dials, connects, downloads forever, and loses the line when someone picks up the phone |

`dotcom screensaver try tank` previews one, `dotcom screensaver style tank` keeps it.

## Claude

`dotcom claude` prints your Claude account statement:

- **Limits:** how much of your 5-hour and weekly limits you've used, and when they reset. These come from the dotcom.os mod for Claude Code, below.
- **Tokens:** every token Claude Code has used on this computer, for the last 5 hours, today, this week and all time, split into what Claude wrote, what it read fresh, and the cached context it re-read. It's counted from Claude Code's own session logs by `tools/claude-usage.py` (needs `python3`), with a cache so it stays quick. Nothing leaves your computer.

`dotcom claude on` adds a `claude 34%·12%` badge to the prompt and the 5-hour limit to the banner's stats line. Both stay hidden while the switch is off (the default).

### The mod for Claude Code

The repo is also a Claude Code plugin. It turns Claude Code's status line into a ticker, `$CLAUDE 5h 34% · wk 12% · ctx 41% · $0.82 burned · MARKET OPEN`, which turns into a MARGIN CALL at 80% of a limit and TRADING HALTED at 100%. It swaps the spinner for words like "Raising a Series B" and "Monetizing eyeballs", adds a welcome banner and a `/dotcom` command, matches your dotcom.os theme, and hands the limits to `dotcom claude`.

Install it inside Claude Code:

```
/plugin install dotcom-os --marketplace shriyashzzz/dotcom-os
```

or say yes when `./install.sh` offers it.

## Achievements and other mods

- **Achievements.** Fourteen of them, from *First 404* to *Dial-Up Survivor* (a command that took five minutes) and *Rage Quit* (Ctrl+C five times). `dotcom achievements` shows the trophy case.
- **Dial, the helpful modem.** Three failed commands in a row and a small ASCII modem offers advice, like "Have you tried adding .com to it?" `dotcom mascot off` dismisses it forever.
- **Your stock.** Every command that works nudges your stock up, every failure knocks it down. `dotcom stock` charts the session; the ticker theme shows it in the prompt.
- **Holidays.** On Dec 31 the banner warns about Y2K, on March 10 it celebrates the Nasdaq's 2000 peak, on October 9 its 2002 bottom, and on April 1 every error is `418 I'm a teapot`.
- **Webring.** `dotcom webring` hops to the next of your git projects, with `prev`, `random` and `list`. It looks in the usual project folders; set `DOTCOM_WEBRING_DIRS` to choose your own.

## Sounds, notifications and the screensaver

- **Sounds** are off until you run `dotcom sound on`. Then a window opens with a dial-up handshake, and long commands end with a chime. Both sounds are original, synthesized from plain tones.
- **Notifications** pop up when a command that took 30 seconds or more finishes while you're in another app. Change the threshold with `DOTCOM_NOTIFY_MIN`.
- **The screensaver** (see Screensavers above) uses zsh's `TMOUT`, so if you already use `TMOUT` or `TRAPALRM`, it stays out of the way.

## Terminal.app colors

The included profile gives Terminal.app the theme's background, the Monaco font and a matching set of ANSI colors for tools like `ls`. The installer offers to import it and make it the default for new windows. It remembers your previous default so the uninstaller can switch back.

Prefer to do it by hand? Double-click `terminal/dotcom-os.terminal`, then go to **Terminal → Settings → Profiles → dotcom-os → Default**. Windows that are already open keep their old profile; open a new one with ⌘N.

## Customize

The `dotcom` commands cover the everyday stuff. For more control, set any of these in `~/.zshrc` **before** the `source` line. Settings in `~/.zshrc` win over the ones saved by `dotcom`.

| Variable | Default | What it does |
| --- | --- | --- |
| `DOTCOM_THEME` | `soft-silver` | color theme, or `auto` |
| `DOTCOM_THEME_DAY` / `DOTCOM_THEME_NIGHT` | `soft-silver` / `sunset` | themes for `auto` |
| `DOTCOM_DAY_STARTS` / `DOTCOM_NIGHT_STARTS` | `7` / `18` | hours where `auto` switches |
| `DOTCOM_BANNER_STYLE` | `ticker` | `ticker`, `logo`, `matrix` or `minimal` |
| `DOTCOM_BUBBLE_YEAR` | `auto` | a quarter a day, or pin one: `1999`, `2000q1`… |
| `DOTCOM_NAME` | your username | name shown in the prompt |
| `DOTCOM_TIMER_MIN` | `3` | seconds before the download timer shows |
| `DOTCOM_NOTIFY_MIN` | `30` | seconds before a finished command notifies you |
| `DOTCOM_SCREENSAVER` | `10` | idle minutes before the screensaver, or `off` |
| `DOTCOM_SCREENSAVER_STYLE` | `random` | which screensaver |
| `DOTCOM_WEBRING_DIRS` | your project folders | where `dotcom webring` looks for git projects |
| `DOTCOM_SHOW_EXIT_CODE` | unset | `1` adds the real exit code next to the error |
| `DOTCOM_TRUECOLOR` | auto | `on` or `off` to force exact or closest-match colors |
| `DOTCOM_COLOR_USER` | theme | your name |
| `DOTCOM_COLOR_DIR` | theme | current folder |
| `DOTCOM_COLOR_BRANCH` | theme | git branch |
| `DOTCOM_COLOR_SPARK` | theme | the ✦ |
| `DOTCOM_COLOR_ARROW` | theme | the ➜ |
| `DOTCOM_COLOR_DIM` | theme | separators |
| `DOTCOM_COLOR_ERROR` | theme | errors |
| `DOTCOM_COLOR_TEXT` | theme | bright banner text |

The switches above also exist as variables: `DOTCOM_BANNER`, `DOTCOM_ANIMATION`, `DOTCOM_HEADLINES`, `DOTCOM_STATS`, `DOTCOM_TIMER`, `DOTCOM_CLOCK`, `DOTCOM_TRANSIENT`, `DOTCOM_GIT_STATUS`, `DOTCOM_BADGES`, `DOTCOM_CLAUDE`, `DOTCOM_NOT_FOUND`, `DOTCOM_ACHIEVEMENTS`, `DOTCOM_MASCOT`, `DOTCOM_SOUND` and `DOTCOM_NOTIFY`, each `on` or `off`.

Example:

```sh
DOTCOM_THEME=aqua-night
DOTCOM_COLOR_DIR='#ffb86b'
DOTCOM_SCREENSAVER=off
source "$HOME/.dotcom-os/dotcom-os.zsh"
```

## Update

```sh
dotcom update
```

pulls the newest version into the copy you installed from and reloads. See [CHANGELOG.md](CHANGELOG.md) for what changed.

## Uninstall

```sh
dotcom uninstall
```

or `./uninstall.sh` from the repo. This removes the `source` line from `~/.zshrc` (keeping a backup), switches Terminal.app back to your previous default profile if the installer changed it, and deletes `~/.dotcom-os` along with your saved settings and any themes you made. The dotcom-os profile itself stays in Terminal's list until you remove it in **Terminal → Settings → Profiles**.

## FAQ

**Some symbols show up as boxes.**
Your font is missing them. Monaco, Menlo, SF Mono and most modern coding fonts have them all.

**The colors look nothing like the GIF in Terminal.app.**
The window is still using another profile, probably Basic. Run `./install.sh` again and say yes to making dotcom-os the default, then open a new window.

**The colors look garbled in an older terminal.**
Your terminal probably doesn't support 24-bit color but says it does. Add `DOTCOM_TRUECOLOR=off` to `~/.zshrc` before the `source` line.

**The prompt is slow in a huge repo.**
`dotcom gitstatus off` keeps the branch but skips checking for changes.

**The banner is in my way.**
`dotcom animation off` makes it instant, `dotcom banner style minimal` makes it one line, `dotcom banner off` removes it.

**What does "online 8d 18h" in the banner mean?**
How long your computer has been on since it last restarted. "3 commits today" counts your commits in the folder the window opened in.

**Is the Nasdaq number live?**
No. It follows the bubble, one quarter a day from 1995: approximate quarterly closes, with the 5,048 record in Q1 2000. Run `dotcom banner` to see which quarter you're in.

**My banner says OFFLINE and the valuation is $3.**
That's 2002, the bottom of the crash. Give it a few days: Web 2.0 is coming, and then a whole new bubble. Or `dotcom banner year 1999` to party like it's 1999.

## Project layout

```
dotcom-os/
├── dotcom-os.zsh          the loader: settings and colors, then loads lib/
├── dotcom-os.plugin.zsh   entry point for zsh plugin managers
├── install.sh             installs into ~/.dotcom-os
├── uninstall.sh           removes it again
├── get.sh                 the one-line installer
├── lib/                   one file per feature
│   ├── prompt.zsh         the prompt: git, badges, timer, the five layouts, your stock
│   ├── themes.zsh         the 13 themes, flavors, theme files, day/night
│   ├── bubble.zsh         the bubble's timeline: a quarter a day, its numbers and headlines
│   ├── banner.zsh         the dial-up intro, banner styles, headlines, stats
│   ├── command.zsh        the dotcom command, /help, switches, tab completion
│   ├── notfound.zsh       404 + "did you mean"
│   ├── extras.zsh         dotcom ipo, y2k, crash
│   ├── alerts.zsh         sounds and notifications
│   ├── claude.zsh         dotcom claude and the limits badge
│   ├── mods.zsh           achievements, Dial, stock chart, holidays, webring
│   ├── screensaver.zsh    the screensaver runner and its drawing helpers
│   └── screensavers/      one file per screensaver
├── tools/                 claude-usage.py, which counts Claude Code's tokens
├── sounds/                dialup.wav and done.wav
├── terminal/              the Terminal.app color profile
├── claude-code/           the dotcom.os mod for Claude Code
├── tests/run.zsh          the test suite
├── docs/                  the website (GitHub Pages)
└── assets/                images for this README
```

Where to change what:

| To change | Look in |
| --- | --- |
| how the prompt looks | `lib/prompt.zsh` |
| a theme's colors or wording | `lib/themes.zsh` |
| the banner styles | `lib/banner.zsh` |
| the bubble's numbers, or the headlines for each year | `lib/bubble.zsh` (1999's are in `lib/banner.zsh`) |
| a `dotcom` command or `/help` | `lib/command.zsh` |
| a screensaver | `lib/screensavers/<name>.zsh` |

To add a screensaver, copy a file in `lib/screensavers/`, rename it, and change its name, description and its `_init` and `_frame` functions. It's picked up automatically.

## Contributing

Issues and pull requests are welcome. Run the tests before sending changes:

```sh
zsh tests/run.zsh
```

Each test runs in a fresh shell inside a throwaway home folder, so nothing on your machine is touched. CI runs them on macOS and Linux, along with `shellcheck` on the install scripts.

## License

[MIT](LICENSE)
