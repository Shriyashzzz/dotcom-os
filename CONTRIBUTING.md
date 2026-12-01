# Contributing to dotcom.os

Thanks for helping. Issues and pull requests are both welcome.

## Before you start

For anything bigger than a small fix, open an issue first so we can agree on the idea. Ideas for mods, themes, screensavers and headlines are always welcome.

## Making a change

1. Fork the repo and clone your fork.
2. Make your change. The code is plain zsh, one file per feature: see the "Where to change what" table in the README.
3. Run `./install.sh` and open a new terminal window to try it, or `dotcom reload` in the current one.
4. Run the checks below.
5. Open a pull request that says what changed and why.

## Checks

```sh
zsh tests/run.zsh                                     # the test suite (about 2 minutes)
for f in *.zsh lib/*.zsh lib/*/*.zsh; do zsh -n "$f"; done
shellcheck install.sh uninstall.sh get.sh
```

`tests/run.zsh` runs each test in a fresh shell inside a throwaway home folder, so nothing on your machine is touched. It also runs `tests/keys.py`, which types into a live shell to test the selection keys (it needs `python3`). CI runs all of this on macOS and Linux.

Add a test for any bug you fix and anything new you add.

## Style

- Every function that runs from a hook or a key starts with `emulate -L zsh`, so people's own zsh options can't break it.
- Text that came from outside (folder names, branches, what people typed) reaches the prompt through a variable, never pasted into `PROMPT`, with `%` doubled and control characters made visible (`${(V)…}`).
- Messages are short and plain, in the dot-com voice where it fits.
- Commits follow [Conventional Commits](https://www.conventionalcommits.org/): `feat(mods): …`, `fix(prompt): …`, `docs: …`.
- Add a line to `CHANGELOG.md` under **Unreleased**.

## Pictures

If you change how something looks, re-record the README and website pictures:

```sh
python3 tools/record.py          # every scene
python3 tools/record.py demo     # just one
```

It needs `agg` and `ffmpeg` (`brew install agg ffmpeg`), the JetBrains Mono font, and Google Chrome or Chromium for the window frame.

## Code of conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md): be kind and assume good intent.
