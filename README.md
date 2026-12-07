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

**Docs:** [shriyashzzz.github.io/dotcom-os/docs.html](https://shriyashzzz.github.io/dotcom-os/docs.html) · **Contents:** [Install](#install) · [Commands](#commands) · [Switches](#switches) · [Themes](#themes) · [The bubble](#the-bubble-a-quarter-a-day) · [Screensavers](#screensavers) · [Claude](#claude) · [Mods](#mods) · [Customize](#customize) · [FAQ](#faq) · [Project layout](#project-layout)

## Features

**Prompt**
- **Web-server error codes.** A failed command shows `✖ 404 not found`, `403 forbidden`, `408 timeout` (Ctrl+C) or `500 server error`.
- **Typo help.** `gti status` answers `✖ 404 page gti not found` and `did you mean git status ?`
- **Download timer.** Slow commands print `⏱ downloaded in 42.0s @ 56k`.
- **Where you are, at a glance.** The folder comes first, the one you're in in bold; inside a git repo the path starts at the repo.
- **Git at a glance.** Branch, `✱` for uncommitted changes, `↑2` to push, `↓1` to pull. Git runs in the background, so a big repo never holds up the prompt.
- **Select text like a text field.** Shift+arrows, Ctrl+A, Delete, Ctrl+Z to undo, and what you select is copied.
- **Clock** on the right, plus **badges** for your Python environment and Node version.
- **Tidy history.** Old prompts shrink to `➜ command`, so scrolling back stays clean.

**Banner**
- A one-second **dial-up intro**, then a banner in one of four **styles**: ticker, logo, matrix or minimal.
- **The bubble, a quarter a day.** Each day is the next quarter from 1995 to the crash: the Nasdaq, the valuation, the burn rate and the (made up) headlines follow along. Revenue stays $0.
- **Live stats**: uptime, today's commits, and a hit counter: every command you run today is a visitor.

**Look**
- **Twenty-seven themes.** Five color schemes, plus twenty-two full makeovers, from **geocities** and **ticker** (your prompt is your own stock) to **win98** (every prompt is a window title bar), **http** (every prompt is a server response), **metro** (your path is a subway line) and **heist** (ransom-note letters). Every one shows the folder, branch, Python or Node, the clock and the error. Make **your own** with `dotcom theme create`.
- **Auto themes** that switch between a day and a night theme by the clock.

**Screensavers**
- **Nine of them** after 10 idle minutes, from money burning in an ASCII fire to a 56k modem that never finishes, or just a plain clock. [All nine](#screensavers).

**Claude**
- **`dotcom claude`** prints your limits and token usage, and a **plugin for Claude Code** turns its status line into a stock ticker. [Details](#claude).

**Mods**
- **Eighteen add-ons** in `dotcom mods`: an ETA for slow commands learned from history, Back and Forward for folders, favorites, sticky notes on folders, `??` for command examples, a guard against `rm -rf ~` and force-pushes to main, your dev servers in the prompt, a focus timer, a daily recap, a pocket pet and more. [All of them](#mods).

**Extras**
- **Achievements:** ★ ACHIEVEMENT UNLOCKED ★ banners for things like your first 404 or a five-minute command.
- **Dial, the helpful modem**, pops up after three failed commands in a row.
- **Holidays:** Y2K eve, Nasdaq Peak Day, and on April 1 every error is `418 I'm a teapot`.
- **`dotcom webring`** hops between your git projects, 1998-style.
- **Sounds** (off by default): an original dial-up sound and a "done" chime.
- **Notifications** when a long command finishes while you're in another app (on Linux, after any long command).
- **Easter eggs:** `dotcom ipo`, `dotcom y2k`, `dotcom crash` and `dotcom stock`.
- **`/help`** lists everything, and every feature has an on/off switch.

Plain zsh: no frameworks, no Nerd Fonts, nothing extra to install, and it works with or without oh-my-zsh. It loads in about 30 ms, and each prompt draws in a few: git runs in the background.

## Requirements

- **macOS or Linux.** Windows isn't supported.
- zsh 5.7 or newer: the default shell on macOS since Catalina
- git
- python3, only for the token counts in `dotcom claude`
- A terminal with Unicode support. Terminals with 24-bit color (Terminal.app on macOS 26+, iTerm2, Ghostty, WezTerm, kitty, GNOME Terminal, Konsole, VS Code) get the exact colors; others get the closest match.

The one-line install takes care of zsh and git: on Linux it offers to install whichever is missing with your package manager (apt, dnf, yum, pacman, zypper or apk), and on a Mac it opens Apple's installer for git. If your login shell isn't zsh, it offers to switch it.

The Terminal.app profile is Mac-only. On Linux, sounds play with `paplay` or `aplay` and notifications use `notify-send`, when those are installed; without them, those features quietly stay off.

## Install

### One line

```sh
curl -fsSL https://raw.githubusercontent.com/shriyashzzz/dotcom-os/main/get.sh | bash
```

This downloads dotcom.os to `~/.local/share/dotcom-os` and runs the installer from there. It's also where `dotcom update` gets new versions from. If zsh or git is missing, it offers to install it with your package manager.

For a new machine, a container or a dotfiles script, `--yes` answers every question with its default without asking (`DOTCOM_YES=1` too): yes to installing a missing zsh or git, switching your shell and the Terminal.app colors, no to the Claude Code plugin. With no terminal (CI, Docker) nothing waits; switching your shell and the Terminal colors are skipped there, since both need one:

```sh
curl -fsSL https://raw.githubusercontent.com/shriyashzzz/dotcom-os/main/get.sh | bash -s -- --yes
```

### With git

```sh
git clone https://github.com/shriyashzzz/dotcom-os.git
cd dotcom-os
./install.sh
```

Either way, the installer:

1. copies the theme to `~/.dotcom-os`
2. backs up your `~/.zshrc` to `~/.zshrc.dotcom-os.bak` and adds one `source` line to the end of it (a `.zshrc` under `ZDOTDIR` or behind a symlink works too)
3. offers to make zsh your login shell, if it isn't
4. on macOS, offers to import the Terminal.app color profile and make it the default for new windows, then opens one so you can see it right away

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

Type `/help` any time to see these, plus your current settings. Press Tab after `dotcom` (or after any command, like `dotcom pet`) for a menu of what comes next, with what each choice does.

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
| `dotcom screensaver list` | all nine, and which one is picked |
| `dotcom screensaver try <name>` | preview one, e.g. `try burn` |
| `dotcom screensaver style <name>` | pick one, or `random` (the default) |
| `dotcom screensaver <minutes>` | idle minutes before it starts, or `off` |
| `dotcom claude` | your Claude limits and token usage |
| `dotcom stock` | your session as a stock chart |
| `dotcom achievements` | your trophy case |
| `dotcom webring [next \| prev \| random \| list]` | hop between your git projects |
| `dotcom name <name>` | change the name in the prompt (`--reset` to undo) |
| `dotcom ipo` · `dotcom y2k` · `dotcom crash` | just for fun |
| `dotcom mods` | every mod, with how to use it |
| `dotcom <mod> on\|off` | switch one: `dotcom pet on`, `dotcom guard off` |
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
| `username` | **off** | your name in the prompt (it always shows over SSH) |
| `tidy` | on | old prompts shrink to `➜ command` |
| `gitstatus` | on | `✱`, `↑` and `↓` next to the branch |
| `badges` | on | Python environment and Node version |
| `claude` | **off** | Claude's limits in the prompt and the banner |
| `typos` | on | 404 + "did you mean" for unknown commands |
| `achievements` | on | ★ ACHIEVEMENT UNLOCKED ★ banners |
| `mascot` | on | Dial, the helpful modem, after three errors |
| `keys` | on | text selection: Shift+arrows, Ctrl+A, Ctrl+Z (see [Selecting text](#selecting-text)) |
| `autocopy` | on | what you select goes to the clipboard, so Cmd+C works |
| `sound` | **off** | dial-up sound and a "done" chime |
| `notify` | on | a notification when a long command finishes |

### Selecting text

Select what you've typed the way you would in any Mac text field:

| Keys | Does |
| --- | --- |
| Shift+← / Shift+→ | select a character at a time |
| Option+Shift+← / → | select a word at a time (Ctrl+Shift+← / → too) |
| Shift+↑ / Shift+↓ | select to the start / end of the line |
| Shift+Home / Shift+End | the same, in terminals that send them |
| Ctrl+A | to the start of the line, as always, with the whole line selected: Delete deletes it, any other key works as it always did |
| Delete or Backspace | delete the selection |
| typing or pasting | replaces a Shift+arrow selection |
| Cmd+C | nothing left to do: the selection is already copied (see below) |
| Ctrl+Z | undo (Cmd+Z belongs to Terminal.app) |

The selection is drawn in your theme's colors.

Terminal.app keeps Cmd+C for itself and never passes it to the shell, so dotcom.os puts a selection on the clipboard once you stop selecting for half a second. Cmd+C then has nothing left to do, and Cmd+V pastes your selection. A selection you delete or type over before then is never copied, and a clipboard manager sees one copy, not every step of the selection; `dotcom autocopy off` leaves the clipboard alone. On Linux the copy goes through `wl-copy`, `xclip` or `xsel` when one is installed, and otherwise through your terminal (most modern ones support it).

Ctrl+A still jumps to the start of the line, so Ctrl+A then `sudo ` or Ctrl+A then Ctrl+K work as they always did; the highlight only means Delete would clear the line. Ctrl+Z only undoes at the prompt: a running program still pauses with it. `dotcom keys off` puts every key back the way it was.

**In Terminal.app**, the dotcom-os profile sends every one of these keys to the shell. Terminal can't remap ⌘ keys, so Cmd+← / → can't jump to the start or end of the line, and Home and End scroll the window instead: use Ctrl+E for the end, and Shift+↑ then ← for the start. If you imported the profile before version 2.2, Shift+← / → and Ctrl+A already work; for the others, add them in **Terminal → Settings → Profiles → dotcom-os → Keyboard** with **+**, choosing *Send Text*:

| Key | Send text |
| --- | --- |
| ⇧↑ | `\033[1;2A` |
| ⇧↓ | `\033[1;2B` |
| ⌥⇧← | `\033[1;4D` |
| ⌥⇧→ | `\033[1;4C` |
| ⇧ Home | `\033[1;2H` |
| ⇧ End | `\033[1;2F` |

## Reading the prompt

```
●●● app/src  ⎇ main ✱ ↑2 ↓1  py app  node 22.11  ✖ 404 not found
➜                                                                     2:05pm
```

Where you are comes first. The folder you're in is **bold** in the theme's folder color; the ones above it are plain text. Inside a git repo the path starts at the repo (`app/src`, not `~/code/app/src`), and anywhere else a long path keeps its last three folders (`…/b/c/d`), the way Starship and Powerlevel10k do it. `DOTCOM_DIR_STYLE=full` always shows the whole path.

Your name stays out of the way on your own computer, like in Pure and Starship: it shows over SSH, as root, once you pick one with `dotcom name <name>`, or with `dotcom username on`.

The branch shows the moment the prompt does; `✱ ↑ ↓` fill in a blink later, when git answers in the background, so a huge repo never makes you wait.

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
**Color schemes**: the classic layout in new colors.

| Theme | Look |
| --- | --- |
| `soft-silver` | quiet pastels on late-night navy (default) |
| `aqua-night` | bright aqua, tangerine and lime on deep navy |
| `ice` | icy cyan and lavender, cool and calm |
| `sunset` | Y2K hot pink, peach and cyan on purple |
| `bondi` | Bondi blue: teal and orange on the deep sea |

**Full makeover**: their own words for errors, typos and slow commands, and most a prompt of their own.

| Theme | Look |
| --- | --- |
| `geocities` | your 1997 homepage: rainbow name, errors are UNDER CONSTRUCTION, slow commands ask you to sign the guestbook |
| `irc` | the prompt is a chat line, `[14:05] <you@code(main)>`; errors are server notices, slow commands a netsplit |
| `dos` | an office PC, gray on black: `C:\USERS\YOU\CODE [MAIN]>` and Bad command or file name |
| `ticker` | you are a stock: `$YOU 104.20 ▲ +4.20%`, up when commands work, TRADING HALTED when they fail |
| `matrix` | wake up, you… and failed commands are déjà vu |
| `pager` | a 1997 beeper LCD: ALL CAPS, PAGE FAILED 911 |
| `win98` | every prompt is a navy window title bar with `_ □ ×`; a failure pops up a gray "has performed an illegal operation" box |
| `winamp` | a music player: your folder is the track on a green LCD, a failure is `■ STOPPED`, and slow commands fill a level meter |
| `receipt` | a till receipt, every command a numbered item with dotted leaders, failures stamped VOID |
| `arcade` | a coin-op game: working commands score 100, a failure costs a life, three in a row is GAME OVER |
| `blueprint` | a technical drawing: the prompt is a framed title block, slow commands get a `├── 3.2s ──┤` dimension line, failures are revision notes |
| `metro` | your path is a subway line, one station per folder; the branch names the line, uncommitted work is `✱ minor delays`, a failure suspends service |
| `heist` | ransom-note red, black and white: your folder spelled in cut-out letters, a failure trips the alarm |
| `spreadsheet` | every prompt is a numbered row of cells, a failure is a `#VALUE!` cell, and you type into the formula bar |
| `vitals` | a heart monitor: each command is a beat (a failure breaks the rhythm), with CPU, memory and battery |
| `mission` | mission control: the repo is the mission, the folder the stage, the branch the vehicle; slow commands report `T+3.2s`, failures are an ABORT |
| `script` | your session is a screenplay: `INT. CODE/SRC — MAIN — DAY`, failures are stage directions, and you type your lines after `YOU:` |
| `weather` | a forecast for your repo: sunny when clean, cloudy with uncommitted work, a storm on failure, unpushed commits a front moving out |
| `pill` | modern: one soft tag per fact, the folder you're in the one solid tag |
| `swiss` | modern print design: a rule, a small label on every fact (`DIR`, `GIT`, `RUN`, `EXIT`) and one red, for failures |
| `http` | every prompt is a server response: `< HTTP/1.1 200 OK` or the error, then `Location`, `Branch` and `X-Runtime`; you type after `> GET` |
| `dialup` | modem lights for git: SD lit means commits to push, RD commits to pull, CD drops when a command fails (NO CARRIER); you dial with `ATDT` |

Every theme shows the same things: where you are, the branch with ✱ ↑ ↓, the Python or Node version, the clock, the error of a failed command and how long a slow one took. In a narrow window the badges and then the clock step aside first. `vitals` reads CPU, memory and battery in the background every 20 seconds, so it never slows the prompt down.

`lime` and `tangerine` have been folded into their near twins: if your settings name one, you get `aqua-night` or `sunset`.

Every built-in theme has a dark background, so each one reads well in any terminal, and the output of other programs (`ls`, `git`, npm) stays readable too. A theme you make yourself can be light; then your terminal needs a light background as well.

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
| 1995–1996 | 800–1,300 ▲ | $2M and up | ONLINE | what's a home page? |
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
| `stars` | fly through a starfield at warp speed, like every office PC in 1998 |
| `bounce` | the logo bounces around; every corner adds a billion to your valuation |
| `burn` | dollar bills fall into an ASCII fire, with a running total |
| `rain` | it's raining dot-com: IPO, SYNERGY, EYEBALLS, VAPORWARE |
| `tank` | a startup aquarium; when the market crashes every fish goes belly up, then a new batch IPOs |
| `popups` | pop-up ads pile up until the computer runs out of memory |
| `y2k` | a giant clock counts down to midnight, 1999, and rolls over to 1900 |
| `modem` | a 56k modem dials, connects, downloads forever, and loses the line when someone picks up the phone |
| `clock` | the time and date in big digits, centered: the one screensaver your boss approves of. It drifts a few cells a minute so nothing burns in |

`dotcom screensaver try tank` previews one, `dotcom screensaver style tank` keeps it.

It doesn't start over SSH, and after 30 minutes it rests until you use that window again. It works through zsh's `TMOUT`, so if you already use `TMOUT` or `TRAPALRM`, the screensaver stays out of the way.

## Claude

`dotcom claude` prints your Claude account statement:

- **Limits:** how much of your 5-hour and weekly limits you've used, and when they reset. These come from the dotcom.os plugin for Claude Code, below.
- **Tokens:** every token Claude Code has used on this computer, for the last 5 hours, today, this week and all time, split into what Claude wrote, what it read fresh, and the cached context it re-read. It's counted from Claude Code's own session logs by `tools/claude-usage.py` (needs `python3`), with a cache so it stays quick. Nothing leaves your computer.

`dotcom claude on` adds a `claude 34%·12%` badge to the prompt and the 5-hour limit to the banner's stats line. Both stay hidden while the switch is off (the default).

### The plugin for Claude Code

The repo is also a Claude Code plugin. It turns Claude Code's status line into a ticker, `$CLAUDE 5h 34% · wk 12% · ctx 41% · $0.82 burned · MARKET OPEN`, which turns into a MARGIN CALL at 80% of a limit and TRADING HALTED at 100%. It swaps the spinner for words like "Raising a Series B" and "Monetizing eyeballs", adds a welcome banner and a `/dotcom` command, and hands the limits to `dotcom claude`. Its colors follow your dotcom.os theme as you change it, `auto` and your own themes included.

Install it from your terminal:

```sh
claude plugin install dotcom-os --marketplace shriyashzzz/dotcom-os
```

or inside Claude Code, add the marketplace and then install from it:

```
/plugin marketplace add shriyashzzz/dotcom-os
/plugin install dotcom-os@dotcom-os
```

or say yes when the installer offers it.

## Mods

Eighteen add-ons, each one file in `lib/mods/`. `dotcom mods` lists them with what each does and how to use it; each one switches with its own name, like any other setting: `dotcom pet on`, `dotcom tip off`, `dotcom guard off` (here and in every new window). `dotcom guard` on its own says how it's set, and Tab after a mod's name shows what it can do. A mod that's off does nothing.

### Useful

| Mod | What it does | Try |
| --- | --- | --- |
| `eta` | Slow commands say how long they usually take before they run: `⏱ estimated download time: ~2m 10s @ 56k · done around 3:42pm`. Learned from how long the same command took before. | `dotcom eta` |
| `back` | Back and Forward buttons for folders, like a browser. | `back`, `forward`, `back -l` |
| `fav` | Favorites for folders. Save one, jump back by number or name. | `dotcom fav add`, `dotcom fav`, `dotcom fav <name>` |
| `notes` | Sticky notes on folders: `✎ under construction here: fix the login bug` shows up when you come back. | `dotcom note "…"`, `dotcom notes`, `dotcom note done 1` |
| `ask` | Forgot how a command goes? `?? tar` shows examples: your own first, then tldr if you have it, then the manual's EXAMPLES. Nothing is looked up online. | `?? tar`, `?? add 'cmd' what it does` |
| `hint` | Dial points out when you typed out a command you already have an alias for. Once per alias, so it teaches without nagging. | automatic |
| `please` | Forgot sudo? `please` runs your last command again with it. | `please` |
| `copy` | The last command, this folder's path, or a file, to the clipboard. | `dotcom copy`, `dotcom copy path` |
| `servers` | Your running dev servers and databases in the prompt (`serving :3000 :5432`; off until you turn it on: `dotcom servers on`), and a list with the folder behind each. Checked in the background, so the prompt never waits. | `dotcom servers`, `dotcom servers stop 3000` |
| `speed` | How long dotcom.os takes to load, part by part. | `dotcom speed` |

### Safety and focus

| Mod | What it does | Try |
| --- | --- | --- |
| `guard` | Asks before a risky command runs: `rm -r` on `/`, `~`, `*`, `.` or `..`; a force-push to main or master; `git reset --hard` or `git clean -f` with uncommitted changes; recursive chmod/chown on `/` or `~`; `dd` onto a disk; formatting one. Press Enter again to run it anyway. | automatic |
| `privacy` | Keeps commands with API keys or passwords (GitHub, OpenAI, Anthropic, AWS, Slack and other token shapes, private keys, `password=`…) out of your history and the logs below. The command still runs. | automatic |
| `focus` | A focus timer in the prompt (`◷ 18m left · docs`), and a notification when it's break time. | `dotcom focus 25 docs`, `dotcom focus stop` |
| `recap` | Today's newsletter: commands, how many worked, projects, top commands, the longest wait, commits. For standups. | `dotcom recap`, `dotcom recap yesterday` |

### Just for fun

| Mod | What it does | Try |
| --- | --- | --- |
| `pet` | A pocket pet in your prompt. Commits feed it, errors upset it, it sleeps at night, and it never dies. **Off** until you turn it on: `dotcom pet on`. | `dotcom pet`, `dotcom pet feed` |
| `away` | An away message in every window (`dotcom away` on its own: how long you've been away). The next command you run says how long you were gone and what finished in other windows meanwhile. | `dotcom away "lunch"`, `dotcom away back` |
| `nowplaying` | The song playing in Music or Spotify (or anything `playerctl` knows, on Linux) under the banner. **Off** until you turn it on (`dotcom np on`); macOS asks once whether your terminal may see it. | `dotcom np` |
| `tip` | Tip of the day under the banner: one of 91 useful shell and git tricks. | `dotcom tip`, `dotcom tip next` |

What the mods keep, they keep in `~/.config/dotcom-os/`, readable only by you: estimates, favorites, notes, your pet, and for `recap` a log of the commands you run (when, how long, where) for 14 days. Lines you keep out of your history (a leading space with `hist_ignore_space`, `HISTORY_IGNORE`, or a key the `privacy` mod spots) stay out of the log too. Nothing leaves your computer, and `dotcom uninstall --purge` removes it all.

### Write your own

A mod is one zsh file. Put yours in `~/.config/dotcom-os/mods/`, where updates leave them alone:

1. `mkdir -p ~/.config/dotcom-os/mods`
2. Save the example below as `~/.config/dotcom-os/mods/hello.zsh`. It registers the mod (name, group, on or off by default, what it does), then defines the hooks it needs.
3. Run `dotcom reload`. `dotcom mods` now lists `hello` under JUST FOR FUN, and `dotcom hello` prints `hi!`.

```sh
_dotcom_mod hello fun on 'says hi after slow commands'
_dotcom_mod_cmd hello hello                    # dotcom hello runs _dotcom_mod_hello_cmd

_dotcom_mod_hello_after() {                    # after each command: status, seconds, the command
  (( $2 > 30 )) && print "that was a long one"
}
_dotcom_mod_hello_cmd() { print "hi!" }
```

`dotcom <word> on` and `off` switch your mod, so `_cmd` never gets a lone `on` or `off`; Tab after its word lists those first, then whatever `_complete` adds (`compadd -x 'hint'` for a hint). The hooks: `_preexec` (before a command), `_after`, `_chpwd`, `_badge` and `_banner` (set `$REPLY`), `_cmd`, `_complete` and `_toggle`. A mod with a built-in's name replaces it. The ones that ship, in `lib/mods/`, are short; copy one to start.

## Achievements and other extras

- **Achievements.** Fourteen of them, from *First 404* to *Bagholder*, by way of *Dial-Up Survivor* (a command that took five minutes) and *Rage Quit* (Ctrl+C five times). `dotcom achievements` shows the trophy case.
- **Dial, the helpful modem.** Three failed commands in a row and a small ASCII modem offers advice, like "Have you tried adding .com to it?" `dotcom mascot off` dismisses it forever.
- **Your stock.** Every command that works nudges your stock up, every failure knocks it down. `dotcom stock` charts the session; the ticker theme shows it in the prompt.
- **Holidays.** On Dec 31 the banner warns about Y2K, on March 10 it celebrates the Nasdaq's 2000 peak, on October 9 its 2002 bottom, and on April 1 every error is `418 I'm a teapot`.
- **Webring.** `dotcom webring` hops to the next of your git projects, with `prev`, `random` and `list`. It looks in the usual project folders; set `DOTCOM_WEBRING_DIRS` to choose your own.

## Sounds and notifications

- **Sounds** are off until you run `dotcom sound on`. Then a window opens with a dial-up handshake, and long commands end with a chime. Both sounds are original, synthesized from plain tones.
- **Notifications** pop up when a command that took 30 seconds or more finishes while you're in another app: *You've got mail!* (on Linux, every command that long). Change the threshold with `DOTCOM_NOTIFY_MIN`.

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
| `DOTCOM_NAME` | unset | a name for the prompt; setting one also shows it |
| `DOTCOM_TIMER_MIN` | `3` | seconds before the download timer shows |
| `DOTCOM_NOTIFY_MIN` | `30` | seconds before a finished command notifies you |
| `DOTCOM_SCREENSAVER` | `10` | idle minutes before the screensaver, or `off` |
| `DOTCOM_SCREENSAVER_STYLE` | `random` | which screensaver |
| `DOTCOM_WEBRING_DIRS` | your project folders | where `dotcom webring` looks for git projects |
| `DOTCOM_DIR_STYLE` | `short` | `full` always shows the whole path |
| `DOTCOM_DIR_DEPTH` | `3` | how many folders a long path keeps |
| `DOTCOM_GIT_ASYNC` | `on` | `off` waits for git before showing the prompt |
| `DOTCOM_SHOW_EXIT_CODE` | unset | `1` adds the real exit code next to the error |
| `DOTCOM_ETA_MIN` | `10` | seconds a command usually takes before `eta` predicts it |
| `DOTCOM_MOD_<NAME>` | each mod's own | `on` or `off` for one mod, e.g. `DOTCOM_MOD_PET=on` |
| `DOTCOM_TRUECOLOR` | auto | `on` or `off` to force exact or closest-match colors |
| `DOTCOM_COLOR_USER` | theme | your name |
| `DOTCOM_COLOR_DIR` | theme | current folder |
| `DOTCOM_COLOR_BRANCH` | theme | git branch |
| `DOTCOM_COLOR_SPARK` | theme | the `✱` and accents |
| `DOTCOM_COLOR_ARROW` | theme | the ➜ |
| `DOTCOM_COLOR_DIM` | theme | badges, separators, the clock |
| `DOTCOM_COLOR_ERROR` | theme | errors |
| `DOTCOM_COLOR_TEXT` | theme | bright banner text |

The switches above also exist as variables: `DOTCOM_BANNER`, `DOTCOM_ANIMATION`, `DOTCOM_HEADLINES`, `DOTCOM_STATS`, `DOTCOM_TIMER`, `DOTCOM_CLOCK`, `DOTCOM_USERNAME`, `DOTCOM_TRANSIENT`, `DOTCOM_GIT_STATUS`, `DOTCOM_BADGES`, `DOTCOM_CLAUDE`, `DOTCOM_NOT_FOUND`, `DOTCOM_ACHIEVEMENTS`, `DOTCOM_MASCOT`, `DOTCOM_KEYS`, `DOTCOM_AUTOCOPY`, `DOTCOM_SOUND` and `DOTCOM_NOTIFY`, each `on` or `off`.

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

or `./uninstall.sh` from the repo. This removes the `source` line from `~/.zshrc` (keeping a backup), switches Terminal.app back to your previous default profile if the installer changed it, removes the theme's files from `~/.dotcom-os` (anything else you put there stays) and deletes its cache. `dotcom uninstall` asks first; `uninstall.sh` doesn't. Your settings, your own themes and mods, and what the mods keep (notes, favorites, your pet, the recap log) stay in `~/.config/dotcom-os` in case you come back; `dotcom uninstall --purge` removes those too. It leaves alone, and tells you about: the downloaded copy in `~/.local/share/dotcom-os`, your old `.zshrc` in `~/.zshrc.dotcom-os.bak`, the Claude Code plugin (`claude plugin uninstall dotcom-os`), and the dotcom-os profile in **Terminal → Settings → Profiles**. If a plugin manager loads dotcom.os, take it out of the manager's list instead.

## FAQ

**zsh asks "correct 'gti' to 'git' [nyae]?" before the 404.**

That's zsh's own `correct` option, which runs first. Answer `n` to see the 404, or `unsetopt correct` if one suggestion is enough.

**Some symbols show up as boxes.**
Your font is missing them. Monaco, Menlo, SF Mono and most modern coding fonts have them all.

**The colors look nothing like the GIF in Terminal.app.**
The window is still using another profile, probably Basic. Run the one-line install again and say yes to making dotcom-os the default, then open a new window.

**The colors look garbled in an older terminal.**
Your terminal probably doesn't support 24-bit color but says it does. Add `DOTCOM_TRUECOLOR=off` to `~/.zshrc` before the `source` line.

**The prompt is slow in a huge repo.**
It shouldn't be: git runs in the background, so the prompt shows up right away and `✱ ↑ ↓` arrive when git is done. If even that's too much, `dotcom gitstatus off` keeps the branch and skips checking for changes.

**I pressed Enter and my command didn't run.**
The `guard` mod thought it looked risky (`rm -rf ~`, a force-push to main…) and printed why under the line. Press Enter again to run it anyway. `dotcom guard off` turns it off.

**What's `serving :5432` in my prompt?**
The `servers` mod: something you run is serving on that port, a dev server or a database. `dotcom servers` shows what and where; `dotcom servers off` hides it.

**The banner is in my way.**
`dotcom animation off` makes it instant, `dotcom banner style minimal` makes it a couple of quiet lines, `dotcom banner off` removes it.

**What does "online 8d 18h" in the banner mean?**
How long your computer has been on since it last restarted. "3 commits today" counts your commits in the folder the window opened in, and "visitor #000042 today" counts the commands you've run today.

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
│   ├── layouts.zsh        the sixteen themes with a shape of their own
│   ├── themes.zsh         the 27 themes, flavors, theme files, day/night
│   ├── bubble.zsh         the bubble's timeline: a quarter a day, its numbers and headlines
│   ├── banner.zsh         the dial-up intro, banner styles, headlines, stats
│   ├── command.zsh        the dotcom command, /help, switches, tab completion
│   ├── notfound.zsh       404 + "did you mean"
│   ├── extras.zsh         dotcom ipo, y2k, crash
│   ├── alerts.zsh         sounds and notifications
│   ├── claude.zsh         dotcom claude and the limits badge
│   ├── mods.zsh           achievements, Dial, stock chart, holidays, webring
│   ├── screensaver.zsh    the screensaver runner and its drawing helpers
│   ├── keys.zsh           Shift+arrow selection, Ctrl+A, copy
│   ├── modkit.zsh         dotcom mods: loads and runs the mods
│   ├── mods/              one file per mod
│   └── screensavers/      one file per screensaver
├── tools/                 claude-usage.py (Claude Code's tokens), record.py (the pictures)
├── sounds/                dialup.wav and done.wav
├── terminal/              the Terminal.app color profile
├── claude-code/           the dotcom.os plugin for Claude Code
├── tests/run.zsh          the test suite
├── tests/keys.py          key-press tests, typed into a live shell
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
| a built-in mod | `lib/mods/<name>.zsh` |
| a mod of your own | `~/.config/dotcom-os/mods/<name>.zsh` (survives updates) |

To add a screensaver, copy a file in `lib/screensavers/`, rename it, and change its name, description and its `_init` and `_frame` functions. It's picked up automatically.

## Contributing

Issues and pull requests are welcome; [CONTRIBUTING.md](CONTRIBUTING.md) has the details, and [SECURITY.md](SECURITY.md) says how to report a security problem privately. Run the tests before sending changes:

```sh
zsh tests/run.zsh
```

Each test runs in a fresh shell inside a throwaway home folder, so nothing on your machine is touched. CI runs them on macOS and Linux, along with `shellcheck` on the install scripts.

If you change how something looks, `python3 tools/record.py` re-records the pictures in this README and on the website (it needs `agg` and `ffmpeg`, from Homebrew, and Google Chrome for the window frame).

## License

[MIT](LICENSE)
