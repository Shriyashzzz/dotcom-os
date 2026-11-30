# dotcom.os

A zsh prompt straight out of the 2000 tech boom. Dial up, check the Nasdaq, get back to work.

![dotcom.os demo](assets/demo.gif)

Back then everyone was getting rich writing HTML. Your terminal can at least look the part.

## Features

- **Dial-up intro.** A one-second "connecting at 56k" bar when you open a new window, then a banner with a ticker that counts up to the Nasdaq's March 2000 peak.
- **Two-line prompt.** Your name, the current folder and the git branch on one line, the command on the next, with a blank line between commands so output is easy to scan.
- **404 on failure.** When a command fails, the prompt shows `✖ 404` until the next one succeeds.
- **Soft silver palette.** Low-key pastels on a late-night navy, easy on the eyes for long sessions.
- **Fast and self-contained.** Plain zsh: no frameworks, no plugins, no Nerd Fonts needed. Works with or without oh-my-zsh.

## Requirements

- zsh 5.7 or newer (the default shell on macOS since Catalina)
- git, if you want the branch shown
- A terminal with Unicode support. Truecolor (iTerm2, Ghostty, WezTerm, kitty, VS Code) gives the exact colors; Terminal.app gets them through the included profile.

## Install

```sh
git clone https://github.com/shriyashzzz/dotcom-os.git
cd dotcom-os
./install.sh
```

Then open a new terminal window.

The installer:

1. copies the theme to `~/.dotcom-os`
2. backs up your `~/.zshrc` to `~/.zshrc.dotcom-os.bak` and adds one `source` line to the end of it
3. on macOS, offers to import the Terminal.app color profile and make it the default for new windows, then opens one so you can see it right away

Running it again updates the theme without adding a second line.

### Manual install

If you'd rather not run a script, add this to the end of your `~/.zshrc`:

```sh
source /path/to/dotcom-os/dotcom-os.zsh
```

### oh-my-zsh

dotcom.os loads after oh-my-zsh and takes over the prompt, so it works as is. To skip loading your old theme altogether, set this in `~/.zshrc`:

```sh
ZSH_THEME=""
```

## Terminal.app colors

Terminal.app doesn't announce truecolor support, so dotcom.os uses ANSI colors there, and the included profile sets those to the right shades. The installer offers to import it and make it the default for new windows. It remembers your previous default so `uninstall.sh` can switch back.

Prefer to do it by hand? Double-click `dotcom-os.terminal`, then go to **Terminal → Settings → Profiles → dotcom-os → Default**. Windows that are already open keep their old profile; open a new one with ⌘N.

The profile uses Monaco 13, the Mac's coding font of the era.

## Customize

Set any of these in `~/.zshrc` **before** the `source` line.

| Variable                | Default       | What it does                                       |
| ----------------------- | ------------- | -------------------------------------------------- |
| `DOTCOM_BANNER`         | `on`          | `off` hides the startup banner                     |
| `DOTCOM_ANIMATION`      | `on`          | `off` keeps the banner but skips the dial-up intro |
| `DOTCOM_NAME`           | your username | name shown in the prompt                           |
| `DOTCOM_SHOW_EXIT_CODE` | unset         | `1` adds the real exit code next to `✖ 404`        |
| `DOTCOM_COLOR_USER`     | `#b9c8e6`     | your name                                          |
| `DOTCOM_COLOR_DIR`      | `#8fb3ff`     | current folder                                     |
| `DOTCOM_COLOR_BRANCH`   | `#9fd3a8`     | git branch                                         |
| `DOTCOM_COLOR_SPARK`    | `#e8b4d8`     | the ✦                                              |
| `DOTCOM_COLOR_ARROW`    | `#8fb3ff`     | the ➜                                              |
| `DOTCOM_COLOR_DIM`      | `#56617a`     | separators                                         |
| `DOTCOM_COLOR_ERROR`    | `#f08a8a`     | `✖ 404`                                            |
| `DOTCOM_COLOR_TEXT`     | `#e7ecf5`     | bright banner text                                 |

Colors take a hex value in truecolor terminals or a number from 0 to 255 anywhere.

Example:

```sh
DOTCOM_ANIMATION=off
DOTCOM_COLOR_DIR='#ffb86b'
source "$HOME/.dotcom-os/dotcom-os.zsh"
```

## Uninstall

```sh
./uninstall.sh
```

This removes the `source` line from `~/.zshrc` (keeping a backup), switches Terminal.app back to your previous default profile if the installer changed it, and deletes `~/.dotcom-os`. The dotcom-os profile itself stays in the list until you remove it in **Terminal → Settings → Profiles**.

## FAQ

**Some symbols show up as boxes.**
Your font is missing them. Monaco, Menlo, SF Mono and most modern coding fonts have them all.

**The colors look nothing like the GIF in Terminal.app.**
The window is still using another profile, probably Basic. Run `./install.sh` again and say yes to making dotcom-os the default, then open a new window. Without the profile, Terminal.app fills in the colors from its own palette.

**The banner is in my way.**
`DOTCOM_ANIMATION=off` makes it instant, `DOTCOM_BANNER=off` removes it. In narrow windows it shrinks to a single line on its own.

**Is the Nasdaq number live?**
No. It always lands on 5,048, the March 10, 2000 close. It never goes down here.

## License

[MIT](LICENSE)
