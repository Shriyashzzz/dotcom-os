#!/usr/bin/env bash
#
# Installs dotcom.os:
#   1. copies the theme to ~/.dotcom-os
#   2. adds one `source` line to your ~/.zshrc (after backing it up)
#   3. optionally imports the Terminal.app profile
#
# Run it again any time to update.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="${DOTCOM_INSTALL_DIR:-$HOME/.dotcom-os}"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"
MARK_START="# >>> dotcom-os >>>"
MARK_END="# <<< dotcom-os <<<"

blue=$'\033[38;5;111m'
green=$'\033[38;5;151m'
dim=$'\033[38;5;60m'
bold=$'\033[1m'
reset=$'\033[0m'

say()  { printf '%s\n' "${blue}${bold}dotcom.os${reset} $*"; }
ok()   { printf '  %s✔%s %s\n' "$green" "$reset" "$*"; }
note() { printf '  %s%s%s\n' "$dim" "$*" "$reset"; }

say "installing…"

if ! command -v zsh >/dev/null 2>&1; then
  echo "zsh isn't installed, and dotcom.os is a zsh theme. Install zsh first." >&2
  exit 1
fi

# 1. files
mkdir -p "$INSTALL_DIR"
cp "$REPO_DIR/dotcom-os.zsh" "$REPO_DIR/banner.zsh" "$INSTALL_DIR/"
ok "copied theme to $INSTALL_DIR"

# 2. .zshrc
touch "$ZSHRC"
if grep -qF "$MARK_START" "$ZSHRC"; then
  ok "already in $ZSHRC, files updated"
else
  cp "$ZSHRC" "$ZSHRC.dotcom-os.bak"
  {
    printf '\n%s\n' "$MARK_START"
    if [[ "$INSTALL_DIR" == "$HOME/.dotcom-os" ]]; then
      printf 'source "$HOME/.dotcom-os/dotcom-os.zsh"\n'
    else
      printf 'source "%s/dotcom-os.zsh"\n' "$INSTALL_DIR"
    fi
    printf '%s\n' "$MARK_END"
  } >> "$ZSHRC"
  ok "added dotcom.os to $ZSHRC"
  note "backup saved as $ZSHRC.dotcom-os.bak"
fi

if grep -qE '^ZSH_THEME="[^"]+"' "$ZSHRC"; then
  note "oh-my-zsh detected: dotcom.os loads after it and takes over the prompt."
  note "you can set ZSH_THEME=\"\" in $ZSHRC so your old theme stops loading."
fi

# 3. Terminal.app profile (macOS only, and only if we can ask)
if [[ "$(uname)" == "Darwin" && -t 0 ]]; then
  printf '\n'
  read -r -p "  Import the dotcom.os colors into Terminal.app? [Y/n] " answer
  if [[ ! "$answer" =~ ^[Nn] ]]; then
    open "$REPO_DIR/dotcom-os.terminal"
    ok "imported. A new window with the dotcom.os profile just opened."
    note "to use it everywhere: Terminal → Settings → Profiles → dotcom.os → Default"
  fi
fi

printf '\n'
say "done. Open a new terminal window to dial in. ✦"
