#!/usr/bin/env bash
#
# One-line installer for dotcom.os:
#
#   curl -fsSL https://raw.githubusercontent.com/shriyashzzz/dotcom-os/main/get.sh | bash
#
# Unattended (installs a missing zsh or git, switches your shell, and sets
# up Terminal.app without asking):
#
#   curl -fsSL https://raw.githubusercontent.com/shriyashzzz/dotcom-os/main/get.sh | bash -s -- --yes
#
# Clones (or updates) the repo in ~/.local/share/dotcom-os, then runs
# install.sh from there, which is also where `dotcom update` pulls from.
#
# Everything is inside main(), which runs on the last line: if the download
# is cut short, nothing runs at all.

set -euo pipefail

main() {
  local yes="${DOTCOM_YES:-0}" arg
  for arg in "$@"; do
    case "$arg" in
      -y|--yes) yes=1 ;;
      -h|--help) sed -n '2,17p' "${BASH_SOURCE[0]:-get.sh}" 2>/dev/null | sed 's/^# \{0,1\}//' || echo "get.sh [--yes]"; exit 0 ;;
      *) echo "get.sh: unknown option $arg (the only one is --yes)" >&2; exit 2 ;;
    esac
  done

  local repo_url="${DOTCOM_REPO:-https://github.com/shriyashzzz/dotcom-os.git}"
  local src_dir="${DOTCOM_SRC_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/dotcom-os}"

  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      echo "dotcom.os runs on macOS and Linux, not Windows." >&2
      exit 1
      ;;
  esac

  install_missing "$yes"

  if [[ -d "$src_dir/.git" ]]; then
    echo "dotcom.os: updating $src_dir"
    if ! git -C "$src_dir" pull --ff-only --quiet; then
      echo "dotcom.os couldn't update the copy in $src_dir." >&2
      if [[ -n "$(git -C "$src_dir" status --porcelain 2>/dev/null)" ]]; then
        echo "It has changes of its own. To throw them away and get the newest version:" >&2
        echo "  git -C \"$src_dir\" reset --hard origin/HEAD && git -C \"$src_dir\" pull" >&2
      else
        echo "Check your internet connection and try again." >&2
      fi
      exit 1
    fi
  elif [[ -e "$src_dir" ]]; then
    echo "dotcom.os wants to download to $src_dir, but something else is there." >&2
    echo "Move it out of the way, or pick another folder with DOTCOM_SRC_DIR." >&2
    exit 1
  else
    echo "dotcom.os: downloading to $src_dir"
    mkdir -p "$(dirname "$src_dir")"
    git clone --quiet --depth 1 "$repo_url" "$src_dir"
  fi

  local -a flags=()
  [[ "$yes" == 1 ]] && flags=(--yes)
  # When piped from curl, stdin is this script, so the installer's
  # questions read from the terminal instead.
  if has_tty; then
    exec bash "$src_dir/install.sh" ${flags[@]+"${flags[@]}"} < /dev/tty
  else
    exec bash "$src_dir/install.sh" ${flags[@]+"${flags[@]}"} < /dev/null
  fi
}

has_tty() { [[ -r /dev/tty ]] && { : < /dev/tty; } 2>/dev/null; }

# Questions come from the terminal: when piped from curl, stdin is this script.
ask() {
  local answer=''
  if [[ "$2" == 1 ]]; then
    return 0
  fi
  has_tty || return 1   # nobody to ask
  read -r -p "$1 [Y/n] " answer < /dev/tty || answer=''
  [[ ! "$answer" =~ ^[Nn] ]]
}

# Installs what's missing (git, zsh), so this one command is all it takes.
install_missing() {
  local yes="$1"
  local -a missing=()
  if [[ "$(uname -s)" == Darwin ]]; then
    # /usr/bin/git is always there on a Mac, but it's only a stub until
    # Apple's Command Line Tools are installed
    xcode-select -p >/dev/null 2>&1 || missing+=(git)
  else
    command -v git >/dev/null 2>&1 || missing+=(git)
  fi
  command -v zsh >/dev/null 2>&1 || missing+=(zsh)
  (( ${#missing[@]} )) || return 0

  if [[ "$(uname -s)" == Darwin ]]; then
    # zsh comes with macOS; git comes with Apple's Command Line Tools
    echo "dotcom.os needs git, which comes with Apple's Command Line Tools." >&2
    if ask "Open Apple's installer for them now?" "$yes"; then
      xcode-select --install 2>/dev/null || true
      echo "When Apple's installer finishes, run this command again." >&2
    else
      echo "Install them with: xcode-select --install, then run this command again." >&2
    fi
    exit 1
  fi

  local sudo=''
  if (( EUID != 0 )); then
    if ! command -v sudo >/dev/null 2>&1; then
      echo "dotcom.os needs ${missing[*]}. Install them as root with your package manager, then run this again." >&2
      exit 1
    fi
    sudo='sudo'
  fi

  local install_cmd='' refresh=''
  if   command -v apt-get >/dev/null 2>&1; then install_cmd="$sudo apt-get install -y"; refresh="$sudo apt-get update -qq"
  elif command -v dnf     >/dev/null 2>&1; then install_cmd="$sudo dnf install -y"
  elif command -v yum     >/dev/null 2>&1; then install_cmd="$sudo yum install -y"
  elif command -v pacman  >/dev/null 2>&1; then install_cmd="$sudo pacman -S --noconfirm"
  elif command -v zypper  >/dev/null 2>&1; then install_cmd="$sudo zypper install -y"
  elif command -v apk     >/dev/null 2>&1; then install_cmd="$sudo apk add"
  fi

  local shown="${refresh:+$refresh && }$install_cmd ${missing[*]}"
  if [[ -n "$install_cmd" ]] && ask "dotcom.os needs ${missing[*]}. Install with \`${shown# }\`?" "$yes"; then
    if [[ -n "$refresh" ]]; then
      # shellcheck disable=SC2086
      $refresh || true
    fi
    # shellcheck disable=SC2086
    $install_cmd "${missing[@]}"
  else
    echo "dotcom.os needs ${missing[*]}. Install them with your package manager, then run this again." >&2
    exit 1
  fi
}

main "$@"
