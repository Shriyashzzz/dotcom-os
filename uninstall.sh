#!/usr/bin/env bash
#
# Removes dotcom.os: the block in ~/.zshrc and the ~/.dotcom-os folder.
# The Terminal.app profile stays until you delete it yourself
# (Terminal → Settings → Profiles → dotcom-os → the − button).

set -euo pipefail

INSTALL_DIR="${DOTCOM_INSTALL_DIR:-$HOME/.dotcom-os}"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"
MARK_START="# >>> dotcom-os >>>"
MARK_END="# <<< dotcom-os <<<"

if [[ -f "$ZSHRC" ]] && grep -qF "$MARK_START" "$ZSHRC"; then
  cp "$ZSHRC" "$ZSHRC.dotcom-os-uninstall.bak"
  # delete everything between the two markers, markers included
  awk -v start="$MARK_START" -v end="$MARK_END" '
    $0 == start { skip = 1; next }
    $0 == end   { skip = 0; next }
    !skip
  ' "$ZSHRC.dotcom-os-uninstall.bak" > "$ZSHRC"
  echo "✔ removed dotcom.os from $ZSHRC (backup: $ZSHRC.dotcom-os-uninstall.bak)"
else
  echo "· $ZSHRC doesn't load dotcom.os, nothing to remove there"
fi

# Put Terminal's old default profile back, if install.sh changed it.
PREVIOUS_FILE="$INSTALL_DIR/previous-terminal-profile"
if [[ "$(uname)" == "Darwin" && -f "$PREVIOUS_FILE" ]]; then
  previous="$(cat "$PREVIOUS_FILE")"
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
fi

if [[ -f "$INSTALL_DIR/dotcom-os.zsh" ]]; then
  rm -f "$INSTALL_DIR/dotcom-os.zsh" "$INSTALL_DIR/banner.zsh" "$INSTALL_DIR/themes.zsh" \
        "$INSTALL_DIR/command.zsh" "$INSTALL_DIR/uninstall.sh" "$PREVIOUS_FILE"
  rmdir "$INSTALL_DIR" 2>/dev/null || true
  echo "✔ removed $INSTALL_DIR"
fi

# Settings saved by `dotcom theme`, `dotcom banner` and so on.
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/dotcom-os/config"
if [[ -f "$CONFIG_FILE" ]]; then
  rm -f "$CONFIG_FILE"
  rmdir "$(dirname "$CONFIG_FILE")" 2>/dev/null || true
  echo "✔ removed your dotcom.os settings"
fi

echo "dotcom.os is gone. Open a new terminal window to see your old prompt."
echo "The Terminal.app profile is still there if you want it: Terminal → Settings → Profiles."
