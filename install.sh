#!/usr/bin/env bash
#
# Installs dotcom.os:
#   1. copies the theme to ~/.dotcom-os
#   2. adds one `source` line to your .zshrc (after backing it up)
#   3. asks to make zsh your shell, and to import the Terminal.app profile
#
# Run it again any time to update.
#
#   ./install.sh          asks before changing your shell or Terminal
#   ./install.sh --yes    says yes to those questions (DOTCOM_YES=1 too)

set -euo pipefail

YES="${DOTCOM_YES:-0}"
for arg in "$@"; do
  case "$arg" in
    -y|--yes) YES=1 ;;
    -h|--help) sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "install.sh: unknown option $arg (try --help)" >&2; exit 2 ;;
  esac
done

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="${DOTCOM_INSTALL_DIR:-$HOME/.dotcom-os}"
INSTALL_DIR="${INSTALL_DIR%/}"
# Where zsh reads .zshrc. ZDOTDIR is often set in ~/.zshenv, which bash
# never reads, so ask zsh itself.
zdot="${ZDOTDIR:-}"
if [[ -z "$zdot" ]] && command -v zsh >/dev/null 2>&1; then
  # a marker first, so anything .zshenv prints doesn't end up in the path
  zdot="$(zsh -c 'printf "@@dotcom@@%s" "${ZDOTDIR:-$HOME}"' 2>/dev/null || true)"
  zdot="${zdot##*@@dotcom@@}"
fi
# only a plain absolute folder will do; anything else means $HOME
if [[ "$zdot" != /* || "$zdot" == *$'\n'* || ! -d "$zdot" ]]; then
  zdot="$HOME"
fi
ZSHRC="$zdot/.zshrc"
MARK_START="# >>> dotcom-os >>>"
MARK_END="# <<< dotcom-os <<<"
# Terminal names an imported profile after its file: dotcom-os.terminal → "dotcom-os"
PROFILE="dotcom-os"

blue='' green='' dim='' bold='' reset=''
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  blue=$'\033[38;5;111m'
  green=$'\033[38;5;151m'
  dim=$'\033[38;5;60m'
  bold=$'\033[1m'
  reset=$'\033[0m'
fi

say()  { printf '%s\n' "${blue}${bold}dotcom.os${reset} $*"; }
ok()   { printf '  %s✔%s %s\n' "$green" "$reset" "$*"; }
note() { printf '  %s%s%s\n' "$dim" "$*" "$reset"; }

# Asks a yes/no question at the terminal. $2 is the answer when nobody is
# there to ask (or with --yes, when the default is yes).
ask() {
  local question="$1" default="${2:-y}" answer='' hint='[Y/n]'
  [[ "$default" == n ]] && hint='[y/N]'
  # --yes: every question gets its default answer, without asking
  if [[ "$YES" == 1 ]]; then
    [[ "$default" == y ]]
    return
  fi
  if [[ -t 0 ]]; then
    read -r -p "  $question $hint " answer || answer=''
  fi
  [[ -z "$answer" ]] && answer="$default"
  [[ "$answer" =~ ^[Yy] ]]
}

# A folder that is safe to fill: new, empty, or one this installer made
# (2.2's has a marker; 2.1's has the theme, its lib/ and source-dir). Never
# your home folder, / or a git checkout. Uninstall removes only the files
# the installer puts there, so anything else in the folder stays.
safe_install_dir() {
  local dir="$1" real home
  [[ -e "$dir" ]] || return 0
  [[ -d "$dir" ]] || return 1
  real="$(cd "$dir" && pwd -P)" || return 1
  home="$(cd "$HOME" && pwd -P)"
  [[ "$real" != "/" && "$real" != "$home" && ! -e "$real/.git" ]] || return 1
  [[ -f "$real/.dotcom-os-install" ]] && return 0
  [[ -z "$(ls -A "$real")" ]] && return 0
  # an install from before 2.2, which had no marker yet
  [[ -f "$real/dotcom-os.zsh" && -f "$real/lib/command.zsh" ]] && return 0
  [[ "$real" == "$home/.dotcom-os" && -f "$real/dotcom-os.zsh" ]]
}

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
if [[ -d "$INSTALL_DIR" && "$REPO_DIR" -ef "$INSTALL_DIR" ]]; then
  echo "dotcom.os is already installed in $INSTALL_DIR, and this is that copy." >&2
  echo "Run install.sh from the downloaded or cloned copy instead (or: dotcom update)." >&2
  exit 1
fi
if ! safe_install_dir "$INSTALL_DIR"; then
  echo "dotcom.os won't install into $INSTALL_DIR: it already has other files in it." >&2
  echo "Pick a new folder with DOTCOM_INSTALL_DIR, or leave it unset for ~/.dotcom-os." >&2
  exit 1
fi
mkdir -p "$INSTALL_DIR"
: > "$INSTALL_DIR/.dotcom-os-install"
# files from versions before lib/ existed, so nothing stale gets loaded
for old in themes banner command notfound extras alerts screensaver claude mods; do
  rm -f "$INSTALL_DIR/$old.zsh"
done
cp "$REPO_DIR"/*.zsh "$REPO_DIR/uninstall.sh" "$INSTALL_DIR/"
rm -rf "${INSTALL_DIR:?}/lib"
cp -R "$REPO_DIR/lib" "$INSTALL_DIR/lib"
mkdir -p "$INSTALL_DIR/tools"
cp "$REPO_DIR/tools/claude-usage.py" "$INSTALL_DIR/tools/"
mkdir -p "$INSTALL_DIR/sounds"
cp "$REPO_DIR"/sounds/*.wav "$INSTALL_DIR/sounds/"
# so `dotcom update` knows where to pull from
printf '%s\n' "$REPO_DIR" > "$INSTALL_DIR/source-dir"
# and which version is installed, so an update that failed halfway retries
git -C "$REPO_DIR" rev-parse HEAD > "$INSTALL_DIR/installed-commit" 2>/dev/null || rm -f "$INSTALL_DIR/installed-commit"
ok "copied theme to $INSTALL_DIR"

# 2. .zshrc
mkdir -p "$(dirname "$ZSHRC")"
if [[ ! -e "$ZSHRC" ]]; then
  : > "$ZSHRC"
  # so uninstall.sh knows it may remove the file again
  : > "$(dirname "$ZSHRC")/.zshrc.dotcom-os-created"
fi
printf '%s\n' "$ZSHRC" > "$INSTALL_DIR/zshrc-path"
if grep -qF "$MARK_START" "$ZSHRC"; then
  ok "already in $ZSHRC, files updated"
else
  if [[ ! -w "$ZSHRC" ]]; then
    echo "dotcom.os can't write to $ZSHRC (it's read-only). Add this line to it yourself:" >&2
    echo "  source \"$INSTALL_DIR/dotcom-os.zsh\"" >&2
    exit 1
  fi
  # keep the first backup: it's the .zshrc from before dotcom.os
  # (and only when there's something to keep: an empty .zshrc needs none)
  backed_up=0
  if [[ -s "$ZSHRC" && ! -e "$ZSHRC.dotcom-os.bak" ]]; then
    cp "$ZSHRC" "$ZSHRC.dotcom-os.bak"
    backed_up=1
  fi
  # a blank line before the block, unless the file is empty; and a
  # newline first if the last line doesn't end in one
  lead=''
  if [[ -s "$ZSHRC" ]]; then
    lead=$'\n'
    if [[ -n "$(tail -c 1 "$ZSHRC")" ]]; then
      lead=$'\n\n'
      # so uninstall.sh puts it back without that newline
      : > "$INSTALL_DIR/zshrc-no-final-newline"
    fi
  fi
  {
    printf '%s' "$lead"
    printf '%s\n' "$MARK_START"
    if [[ "$INSTALL_DIR" == "$HOME/.dotcom-os" ]]; then
      # a literal $HOME on purpose, so .zshrc keeps working if your home folder moves
      # shellcheck disable=SC2016
      printf 'source "$HOME/.dotcom-os/dotcom-os.zsh"\n'
    else
      printf 'source %q\n' "$INSTALL_DIR/dotcom-os.zsh"
    fi
    printf '%s\n' "$MARK_END"
  } >> "$ZSHRC" || { echo "dotcom.os couldn't write to $ZSHRC." >&2; exit 1; }
  ok "added dotcom.os to $ZSHRC"
  if (( backed_up )); then
    note "backup saved as $ZSHRC.dotcom-os.bak"
  elif [[ -e "$ZSHRC.dotcom-os.bak" ]]; then
    note "your .zshrc from before dotcom.os is still in $ZSHRC.dotcom-os.bak"
  fi
fi

if grep -qE '^ZSH_THEME="[^"]+"' "$ZSHRC"; then
  note "oh-my-zsh detected: dotcom.os loads after it and takes over the prompt."
  note "you can set ZSH_THEME=\"\" in $ZSHRC so your old theme stops loading."
fi

# zsh as your login shell, or the theme never shows up (macOS has used zsh
# since Catalina; many Linux systems start you in bash)
zsh_path="$(command -v zsh)"
still_not_zsh=0
if [[ "$(basename "${SHELL:-}")" != zsh ]]; then
  still_not_zsh=1
  # chsh asks for your password, so it needs a terminal
  if [[ ! -t 0 ]]; then
    note "your shell is ${SHELL:-unknown}; dotcom.os shows up once you use zsh: chsh -s $zsh_path"
  elif ask "Your shell is ${SHELL:-unknown}, and dotcom.os is a zsh theme. Switch to zsh?" y; then
    grep -qxF "$zsh_path" /etc/shells 2>/dev/null || note "$zsh_path isn't in /etc/shells; chsh may refuse it"
    if chsh -s "$zsh_path"; then
      still_not_zsh=0
      ok "zsh is your shell from your next login"
    else
      note "couldn't switch; run: chsh -s $zsh_path"
    fi
  fi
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

# (needs a terminal: Terminal.app opens a window to import it)
if [[ "$(uname)" == "Darwin" && -t 0 ]]; then
  printf '\n'

  wants_profile=1
  window_opened=0
  if terminal_has_profile; then
    ok "the $PROFILE profile is already in Terminal.app"
    # profiles from before 2.2 don't send Shift+↑/↓, Option+Shift+←/→ and
    # Shift+Home/End to the shell, so selecting with them doesn't work
    if ! /usr/libexec/PlistBuddy -c 'Print :"Window Settings":dotcom-os:keyMapBoundKeys' \
         "$HOME/Library/Preferences/com.apple.Terminal.plist" >/dev/null 2>&1; then
      note "Shift+↑/↓ and Option+Shift+←/→ need two minutes of setup in Terminal: see"
      note "\"Selecting text\" in the README (Shift+←/→ and Ctrl+A already work)"
    fi
  else
    if ! ask "Import the dotcom.os colors into Terminal.app?" y; then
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
      if ask "Make $PROFILE the default for new Terminal windows?" y; then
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

# 4. the plugin for Claude Code: limits in its status line, and in `dotcom claude`
if command -v claude >/dev/null 2>&1 && [[ -t 0 ]]; then
  printf '\n'
  if ask "Add the dotcom.os plugin to Claude Code too?" n; then
    if claude plugin install dotcom-os --marketplace "$REPO_DIR"; then
      ok "Claude Code plugin installed: it starts with your next Claude Code session"
    else
      note "couldn't install it here; inside Claude Code, run:"
      note "/plugin marketplace add shriyashzzz/dotcom-os, then /plugin install dotcom-os@dotcom-os"
    fi
  fi
fi

printf '\n'
if (( ${window_opened:-0} )); then
  say "done. A new window just dialed in. ✦"
elif (( still_not_zsh )); then
  say "done, but your shell is still ${SHELL:-not zsh}: a new window won't show dotcom.os."
  note "make zsh your shell with: chsh -s $zsh_path (then log out and back in), or type zsh to try it now."
else
  say "done. Open a new terminal window to dial in. ✦"
fi
note "then: /help shows everything, dotcom theme picks colors, dotcom animation off"
note "skips the dial-up, and dotcom uninstall puts your old prompt back."
