#!/usr/bin/env bash
#
# One-line installer for dotcom.os:
#
#   curl -fsSL https://raw.githubusercontent.com/shriyashzzz/dotcom-os/main/get.sh | bash
#
# Clones (or updates) the repo in ~/.local/share/dotcom-os, then runs
# install.sh from there, which is also where `dotcom update` pulls from.

set -euo pipefail

REPO_URL="${DOTCOM_REPO:-https://github.com/shriyashzzz/dotcom-os.git}"
SRC_DIR="${DOTCOM_SRC_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/dotcom-os}"

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    echo "dotcom.os runs on macOS and Linux, not Windows." >&2
    exit 1
    ;;
esac

if ! command -v git >/dev/null 2>&1; then
  echo "dotcom.os needs git. On a Mac, run: xcode-select --install" >&2
  exit 1
fi
if ! command -v zsh >/dev/null 2>&1; then
  echo "dotcom.os is a zsh theme, and zsh isn't installed." >&2
  exit 1
fi

if [[ -d "$SRC_DIR/.git" ]]; then
  echo "dotcom.os: updating $SRC_DIR"
  git -C "$SRC_DIR" pull --ff-only --quiet
else
  echo "dotcom.os: downloading to $SRC_DIR"
  mkdir -p "$(dirname "$SRC_DIR")"
  git clone --quiet --depth 1 "$REPO_URL" "$SRC_DIR"
fi

# When piped from curl, stdin is the script itself, so the installer's
# questions read from the terminal instead.
if [[ -r /dev/tty ]] && { : < /dev/tty; } 2>/dev/null; then
  exec "$SRC_DIR/install.sh" < /dev/tty
else
  exec "$SRC_DIR/install.sh"
fi
