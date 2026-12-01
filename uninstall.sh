#!/usr/bin/env bash
#
# Removes dotcom.os: the block install.sh added to your .zshrc and the
# ~/.dotcom-os folder. Your settings, themes and mod data in
# ~/.config/dotcom-os stay, in case you come back; --purge deletes them too.
# The Terminal.app profile stays until you delete it yourself
# (Terminal → Settings → Profiles → dotcom-os → the − button).
#
#   ./uninstall.sh            remove dotcom.os, keep your settings
#   ./uninstall.sh --purge    remove your settings too

set -euo pipefail

main() {
  local purge=0 arg
  for arg in "$@"; do
    case "$arg" in
      --purge) purge=1 ;;
      -h|--help) sed -n '2,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; return 0 ;;
      *) echo "uninstall.sh: unknown option $arg (try --help)" >&2; return 2 ;;
    esac
  done

  local here install_dir zshrc
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
  install_dir="${DOTCOM_INSTALL_DIR:-$HOME/.dotcom-os}"
  # run from inside an install (dotcom uninstall does that): that's the one
  [[ -f "$here/.dotcom-os-install" ]] && install_dir="$here"

  # the .zshrc install.sh edited (it records it), else where zsh reads it
  if [[ -r "$install_dir/zshrc-path" ]]; then
    zshrc="$(cat "$install_dir/zshrc-path")"
  else
    zshrc="$(zshrc_path)"
  fi

  local removed=0 rc=0
  remove_block "$zshrc" "$install_dir" || rc=$?
  # .zshrc couldn't be fixed safely: stop, so it never sources a deleted folder
  (( rc == 3 )) && return 1
  (( rc == 0 )) && removed=1
  restore_terminal "$install_dir"

  # Only the files install.sh puts there go, and the folder after them if
  # that leaves it empty: anything else of yours in it stays. Never your
  # home folder, / or a git checkout.
  if is_install_dir "$install_dir"; then
    local f
    for f in dotcom-os.zsh dotcom-os.plugin.zsh uninstall.sh lib sounds tools source-dir \
             installed-commit zshrc-path zshrc-no-final-newline previous-terminal-profile .dotcom-os-install; do
      rm -rf "${install_dir:?}/$f"
    done
    if rmdir "$install_dir" 2>/dev/null; then
      echo "✔ removed $(tilde "$install_dir")"
    else
      echo "✔ removed dotcom.os from $(tilde "$install_dir") (other files in it stay)"
    fi
    removed=1
  elif [[ -e "$install_dir" ]]; then
    echo "· left $(tilde "$install_dir") alone: it doesn't look like a dotcom.os install"
  fi

  local config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/dotcom-os"
  if [[ -d "$config_dir" ]]; then
    if (( purge )); then
      rm -rf "$config_dir"
      echo "✔ removed your settings, themes and mod data ($(tilde "$config_dir"))"
    else
      echo "· kept your settings, themes and mod data in $(tilde "$config_dir")"
      echo "  (to remove them too: rm -rf $(tilde "$config_dir"))"
    fi
  fi

  # caches (dev servers, Claude token counts, the webring) are only speed-ups
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/dotcom-os"
  if [[ -d "$cache_dir" ]]; then
    rm -rf "$cache_dir"
    echo "✔ removed the cache ($(tilde "$cache_dir"))"
  fi

  local src_dir="${XDG_DATA_HOME:-$HOME/.local/share}/dotcom-os"
  if [[ -d "$src_dir/.git" ]]; then
    echo "· the downloaded copy is still in $(tilde "$src_dir"); delete it if you like"
  fi
  if command -v claude >/dev/null 2>&1; then
    echo "· if you added the Claude Code plugin: claude plugin uninstall dotcom-os"
  fi

  if [[ -e "$zshrc.dotcom-os.bak" ]]; then
    echo "· your .zshrc from before dotcom.os is in $(tilde "$zshrc").dotcom-os.bak, if you want it"
  fi
  if (( removed )); then
    echo "dotcom.os is gone. Windows that are open keep it until you close them;"
    echo "a new one has your old prompt."
  else
    echo "dotcom.os wasn't installed with install.sh here, so there was nothing to remove."
    echo "If a plugin manager loads it, take dotcom-os out of its list (plugins=(…), .zsh_plugins.txt, zinit)."
  fi
}

# A path as you'd type it: ~/.zshrc, not /Users/you/.zshrc.
tilde() {
  local p="$1"
  [[ "$p" == "$HOME"/* ]] && p="~${p#"$HOME"}"
  printf '%s' "$p"
}

# Where zsh reads .zshrc. ZDOTDIR is often set in ~/.zshenv, which bash
# never reads, so ask zsh.
zshrc_path() {
  local dir="${ZDOTDIR:-}"
  if [[ -z "$dir" ]] && command -v zsh >/dev/null 2>&1; then
    # a marker first, so anything .zshenv prints doesn't end up in the path
    dir="$(zsh -c 'printf "@@dotcom@@%s" "${ZDOTDIR:-$HOME}"' 2>/dev/null || true)"
    dir="${dir##*@@dotcom@@}"
  fi
  [[ "$dir" == /* && "$dir" != *$'\n'* && -d "$dir" ]] || dir="$HOME"
  printf '%s/.zshrc\n' "$dir"
}

# Takes the block between the markers out of .zshrc, along with the blank
# line install.sh put before it. If the markers aren't exactly one start
# followed by one end, it changes nothing and says how to do it by hand.
remove_block() {
  local zshrc="$1" install_dir="$2"
  local start='# >>> dotcom-os >>>' end='# <<< dotcom-os <<<'
  if [[ ! -f "$zshrc" ]] || ! grep -qF "$start" "$zshrc"; then
    echo "· $(tilde "$zshrc") doesn't load dotcom.os, nothing to remove there"
    return 1
  fi

  # global, so the trap still sees it when the script exits
  tmp="$(mktemp "${TMPDIR:-/tmp}/dotcom-os-zshrc.XXXXXX")"
  trap 'rm -f "${tmp:-}"' EXIT
  if ! awk -v start="$start" -v end="$end" '
      { line = $0; sub(/\r$/, "", line); sub(/[ \t]+$/, "", line) }
      line == start { starts++; if (state != 0) bad = 1; state = 1; held = 0; next }
      line == end   { ends++;   if (state != 1) bad = 1; state = 2; next }
      state == 1    { next }
      {
        # hold one blank line back: the one right before the block goes
        if (held) { print ""; held = 0 }
        if (line == "" && state == 0) { held = 1; next }
        print
      }
      END {
        if (held && state != 1 && starts == 0) print ""
        if (starts != 1 || ends != 1 || bad) exit 3
      }
    ' "$zshrc" > "$tmp"; then
    rm -f "$tmp"
    echo "✖ $(tilde "$zshrc") has the dotcom.os start line without a matching end line (or more than one)." >&2
    echo "  It wasn't changed. Remove the lines between '$start' and '$end' by hand," >&2
    echo "  then run this again." >&2
    return 3
  fi

  cp "$zshrc" "$zshrc.dotcom-os-uninstall.bak"
  # write through the file, so a symlinked .zshrc stays a symlink; and if
  # it had no newline at the end before install.sh, it has none again
  if [[ -f "$install_dir/zshrc-no-final-newline" ]]; then
    printf '%s' "$(cat "$tmp")" > "$zshrc"
  else
    cat "$tmp" > "$zshrc"
  fi
  rm -f "$tmp"
  # install.sh created this .zshrc: if nothing else is in it, it goes too
  if [[ ! -s "$zshrc" || -z "$(tr -d ' \t\r\n' < "$zshrc")" ]] && [[ -f "$(dirname "$zshrc")/.zshrc.dotcom-os-created" ]]; then
    rm -f "$zshrc" "$(dirname "$zshrc")/.zshrc.dotcom-os-created" "$zshrc.dotcom-os.bak" "$zshrc.dotcom-os-uninstall.bak"
    echo "✔ removed the .zshrc dotcom.os made ($(tilde "$zshrc"))"
    return 0
  fi
  # the backup from install time says the same as .zshrc now: not needed
  if [[ -f "$zshrc.dotcom-os.bak" ]] && cmp -s "$zshrc" "$zshrc.dotcom-os.bak"; then
    rm -f "$zshrc.dotcom-os.bak"
  fi
  echo "✔ removed dotcom.os from $(tilde "$zshrc") (backup: $(tilde "$zshrc").dotcom-os-uninstall.bak)"
}

# Puts Terminal's old default profile back, if install.sh changed it and
# you haven't picked another one since.
restore_terminal() {
  local previous_file="$1/previous-terminal-profile" previous current
  [[ "$(uname)" == "Darwin" && -f "$previous_file" ]] || return 0
  previous="$(cat "$previous_file")"
  current="$(osascript -e 'tell application "Terminal" to get name of default settings' 2>/dev/null || true)"
  [[ "$current" == "dotcom-os" ]] || return 0
  if osascript - "$previous" >/dev/null 2>&1 <<'APPLESCRIPT'
on run argv
  set profileName to item 1 of argv
  tell application "Terminal"
    set default settings to settings set profileName
    set startup settings to settings set profileName
  end tell
end run
APPLESCRIPT
  then
    echo "✔ Terminal's default profile is back to \"$previous\""
  else
    echo "· couldn't switch Terminal back to \"$previous\". Do it in Terminal → Settings → Profiles."
  fi
}

# A folder install.sh made: it has the marker (or, from before 2.2, is
# ~/.dotcom-os with the theme in it), and it isn't home, / or a checkout.
is_install_dir() {
  local dir="$1" real home
  [[ -d "$dir" ]] || return 1
  real="$(cd "$dir" && pwd -P)" || return 1
  home="$(cd "$HOME" && pwd -P)"
  [[ "$real" != "/" && "$real" != "$home" && ! -e "$real/.git" ]] || return 1
  [[ -f "$real/.dotcom-os-install" ]] && return 0
  [[ "$real" == "$home/.dotcom-os" && -f "$real/dotcom-os.zsh" && -d "$real/lib" ]]
}

main "$@"
