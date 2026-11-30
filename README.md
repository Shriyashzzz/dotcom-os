# dotcom.os

[![CI](https://github.com/shriyashzzz/dotcom-os/actions/workflows/ci.yml/badge.svg)](https://github.com/shriyashzzz/dotcom-os/actions/workflows/ci.yml)
![macOS | Linux](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-b9c8e6)
![zsh](https://img.shields.io/badge/shell-zsh-8fb3ff)
![license](https://img.shields.io/badge/license-MIT-9fd3a8)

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
- A random (made up) **dot-com headline** each time, and **live stats**: uptime and today's commits.

**Look**
- **Seven themes**, including a light one, plus **your own** with `dotcom theme create`.
- **Auto themes** that switch between a day and a night theme by the clock.

**Extras**
- **Sounds** (off by default): an original dial-up sound and a "done" chime.
- **Notifications** when a long command finishes while you're in another app.
- A **starfield screensaver** after 10 idle minutes.
- **Easter eggs:** `dotcom ipo`, `dotcom y2k` and `dotcom crash`.
- **`/help`** lists everything, and every feature has an on/off switch.

Plain zsh: no frameworks, no Nerd Fonts, nothing extra to install, and it works with or without oh-my-zsh. The prompt builds in about 20 ms.

## Requirements

- **macOS or Linux.** Windows isn't supported.
- zsh 5.7 or newer: the default shell on macOS since Catalina; on Linux, install it with your package manager (`sudo apt install zsh`, `sudo dnf install zsh`…)
- git, if you want the branch shown (on a Mac: `xcode-select --install`)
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
| `dotcom preview` | replay the startup intro |
| `dotcom screensaver` | start the screensaver now |
| `dotcom screensaver <minutes>` | idle minutes before it starts, or `off` |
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
| `typos` | on | 404 + "did you mean" for unknown commands |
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

![The four banner styles](assets/banners.png)

```sh
dotcom banner style logo
dotcom preview
```

The headlines are made up; no real companies were harmed.

## Just for fun

![dotcom ipo and dotcom crash](assets/extras.gif)

- `dotcom ipo` takes your terminal public.
- `dotcom y2k` relives midnight, December 31, 1999.
- `dotcom crash` charts the Nasdaq from 1995 to 2002, from approximate quarterly closes.

## Sounds, notifications and the screensaver

- **Sounds** are off until you run `dotcom sound on`. Then a window opens with a dial-up handshake, and long commands end with a chime. Both sounds are original, synthesized from plain tones.
- **Notifications** pop up when a command that took 30 seconds or more finishes while you're in another app. Change the threshold with `DOTCOM_NOTIFY_MIN`.
- **The screensaver** fills the window with stars after 10 idle minutes at an empty prompt. Any key brings everything back exactly as it was. It uses zsh's `TMOUT`, so if you already use `TMOUT` or `TRAPALRM`, it stays out of the way.

## Terminal.app colors

The included profile gives Terminal.app the theme's background, the Monaco font and a matching set of ANSI colors for tools like `ls`. The installer offers to import it and make it the default for new windows. It remembers your previous default so the uninstaller can switch back.

Prefer to do it by hand? Double-click `dotcom-os.terminal`, then go to **Terminal → Settings → Profiles → dotcom-os → Default**. Windows that are already open keep their old profile; open a new one with ⌘N.

## Customize

The `dotcom` commands cover the everyday stuff. For more control, set any of these in `~/.zshrc` **before** the `source` line. Settings in `~/.zshrc` win over the ones saved by `dotcom`.

| Variable | Default | What it does |
| --- | --- | --- |
| `DOTCOM_THEME` | `soft-silver` | color theme, or `auto` |
| `DOTCOM_THEME_DAY` / `DOTCOM_THEME_NIGHT` | `soft-silver` / `sunset` | themes for `auto` |
| `DOTCOM_DAY_STARTS` / `DOTCOM_NIGHT_STARTS` | `7` / `18` | hours where `auto` switches |
| `DOTCOM_BANNER_STYLE` | `ticker` | `ticker`, `logo`, `matrix` or `minimal` |
| `DOTCOM_NAME` | your username | name shown in the prompt |
| `DOTCOM_TIMER_MIN` | `3` | seconds before the download timer shows |
| `DOTCOM_NOTIFY_MIN` | `30` | seconds before a finished command notifies you |
| `DOTCOM_SCREENSAVER` | `10` | idle minutes before the screensaver, or `off` |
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

The switches above also exist as variables: `DOTCOM_BANNER`, `DOTCOM_ANIMATION`, `DOTCOM_HEADLINES`, `DOTCOM_STATS`, `DOTCOM_TIMER`, `DOTCOM_CLOCK`, `DOTCOM_TRANSIENT`, `DOTCOM_GIT_STATUS`, `DOTCOM_BADGES`, `DOTCOM_NOT_FOUND`, `DOTCOM_SOUND` and `DOTCOM_NOTIFY`, each `on` or `off`.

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

**Is the Nasdaq number live?**
No. It always lands on 5,048, the March 10, 2000 close. It never goes down here (until you run `dotcom crash`).

## Contributing

Issues and pull requests are welcome. Run the tests before sending changes:

```sh
zsh tests/run.zsh
```

Each test runs in a fresh shell inside a throwaway home folder, so nothing on your machine is touched. CI runs them on macOS and Linux, along with `shellcheck` on the install scripts.

## License

[MIT](LICENSE)
