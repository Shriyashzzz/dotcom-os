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
# Terminal names an imported profile after its file: dotcom-os.terminal → "dotcom-os"
PROFILE="dotcom-os"

blue=$'\033[38;5;111m'
green=$'\033[38;5;151m'
dim=$'\033[38;5;60m'
bold=$'\033[1m'
reset=$'\033[0m'

say()  { printf '%s\n' "${blue}${bold}dotcom.os${reset} $*"; }
ok()   { printf '  %s✔%s %s\n' "$green" "$reset" "$*"; }
note() { printf '  %s%s%s\n' "$dim" "$*" "$reset"; }

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    echo "dotcom.os runs on macOS and Linux, not Windows." >&2
    exit 1
    ;;
esac

say "installing…"

if ! command -v zsh >/dev/null 2>&1; then
  echo "zsh isn't installed, and dotcom.os is a zsh theme. Install zsh first." >&2
  exit 1
fi

# 1. files
mkdir -p "$INSTALL_DIR"
# files from versions before lib/ existed, so nothing stale gets loaded
for old in themes banner command notfound extras alerts screensaver claude mods; do
  rm -f "$INSTALL_DIR/$old.zsh"
done
cp "$REPO_DIR"/*.zsh "$REPO_DIR/uninstall.sh" "$INSTALL_DIR/"
rm -rf "${INSTALL_DIR:?}/lib"
cp -R "$REPO_DIR/lib" "$INSTALL_DIR/lib"
mkdir -p "$INSTALL_DIR/tools"
cp "$REPO_DIR"/tools/*.py "$INSTALL_DIR/tools/"
mkdir -p "$INSTALL_DIR/sounds"
cp "$REPO_DIR"/sounds/*.wav "$INSTALL_DIR/sounds/"
# so `dotcom update` knows where to pull from
printf '%s\n' "$REPO_DIR" > "$INSTALL_DIR/source-dir"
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
      # a literal $HOME on purpose, so .zshrc keeps working if your home folder moves
      # shellcheck disable=SC2016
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

terminal_has_profile() {
  [[ "$(osascript - "$PROFILE" 2>/dev/null <<'APPLESCRIPT'
on run argv
  tell application "Terminal" to return exists settings set (item 1 of argv)
end run
APPLESCRIPT
)" == "true" ]]
}

# Makes the profile the default for new windows, remembering the old default
# so uninstall.sh can put it back.
make_profile_default() {
  local previous
  previous="$(osascript -e 'tell application "Terminal" to get name of default settings' 2>/dev/null)" || return 1

  if [[ -n "$previous" && "$previous" != "$PROFILE" && ! -f "$INSTALL_DIR/previous-terminal-profile" ]]; then
    printf '%s\n' "$previous" > "$INSTALL_DIR/previous-terminal-profile"
  fi

  osascript - "$PROFILE" >/dev/null 2>&1 <<'APPLESCRIPT'
on run argv
  set profileName to item 1 of argv
  tell application "Terminal"
    set default settings to settings set profileName
    set startup settings to settings set profileName
  end tell
end run
APPLESCRIPT
}

# Opens a new Terminal window with the profile, so you see the result right away.
open_themed_window() {
  osascript - "$PROFILE" >/dev/null 2>&1 <<'APPLESCRIPT'
on run argv
  tell application "Terminal"
    set newTab to do script ""
    set current settings of newTab to settings set (item 1 of argv)
    activate
  end tell
end run
APPLESCRIPT
}

manual_default_steps() {
  note "make it the default by hand:"
  note "Terminal → Settings → Profiles → $PROFILE → Default"
}

if [[ "$(uname)" == "Darwin" && -t 0 ]]; then
  printf '\n'

  wants_profile=1
  window_opened=0
  if terminal_has_profile; then
    ok "the $PROFILE profile is already in Terminal.app"
  else
    read -r -p "  Import the dotcom.os colors into Terminal.app? [Y/n] " answer
    if [[ "$answer" =~ ^[Nn] ]]; then
      wants_profile=0
    else
      open "$REPO_DIR/terminal/dotcom-os.terminal"
      # give Terminal a moment to finish importing
      for _ in 1 2 3 4 5 6 7 8 9 10; do
        terminal_has_profile && break
        sleep 0.5
      done
      ok "imported the $PROFILE profile (it opened a window to show you)"
      window_opened=1
    fi
  fi

  if (( wants_profile )); then
    if ! terminal_has_profile; then
      note "couldn't find the $PROFILE profile in Terminal to make it the default."
      manual_default_steps
    else
      read -r -p "  Make $PROFILE the default for new Terminal windows? [Y/n] " answer
      if [[ ! "$answer" =~ ^[Nn] ]]; then
        if make_profile_default &&
           [[ "$(osascript -e 'tell application "Terminal" to get name of default settings' 2>/dev/null)" == "$PROFILE" ]]; then
          ok "$PROFILE is now Terminal's default profile"
          if [[ -f "$INSTALL_DIR/previous-terminal-profile" ]]; then
            note "your old default ($(cat "$INSTALL_DIR/previous-terminal-profile")) comes back if you run uninstall.sh"
          fi
        else
          note "couldn't change it automatically."
          manual_default_steps
        fi
      fi

      if (( ! window_opened )) && open_themed_window; then
        window_opened=1
      fi
    fi
  fi
fi

# 4. the mod for Claude Code: limits in its status line, and in `dotcom claude`
if command -v claude >/dev/null 2>&1 && [[ -t 0 ]]; then
  printf '\n'
  read -r -p "  Add the dotcom.os mod to Claude Code too? [y/N] " answer
  if [[ "$answer" =~ ^[Yy] ]]; then
    if claude plugin install dotcom-os --marketplace "$REPO_DIR"; then
      ok "Claude Code mod installed: it starts with your next Claude Code session"
    else
      note "couldn't install it here; inside Claude Code, run:"
      note "/plugin install dotcom-os --marketplace shriyashzzz/dotcom-os"
    fi
  fi
fi

printf '\n'
if (( ${window_opened:-0} )); then
  say "done. A new window just dialed in. ✦"
else
  say "done. Open a new terminal window to dial in. ✦"
fi
