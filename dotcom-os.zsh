# dotcom.os
# A zsh prompt straight out of the 2000 tech boom.
#
# Load it from your ~/.zshrc:
#   source /path/to/dotcom-os/dotcom-os.zsh

# Nothing to do for scripts and other non-interactive shells.
[[ -o interactive ]] || return 0

autoload -Uz vcs_info add-zsh-hook
setopt prompt_subst

# Where this file lives: ~/.dotcom-os once installed, or your clone.
typeset -g _dotcom_dir=${${(%):-%x}:A:h}

# ---------------------------------------------------------------------------
# Settings
#
# `dotcom theme`, `dotcom banner` and friends save your choices here.
# Anything you set in ~/.zshrc before sourcing this file wins over it.
# ---------------------------------------------------------------------------

typeset -g _dotcom_config_file=${XDG_CONFIG_HOME:-$HOME/.config}/dotcom-os/config
typeset -ga _dotcom_config_keys=(
  DOTCOM_THEME DOTCOM_BANNER DOTCOM_ANIMATION DOTCOM_NAME DOTCOM_NOT_FOUND
)

_dotcom_read_config() {
  # remember which settings ~/.zshrc already chose
  typeset -ga _dotcom_preset=()
  local key
  for key in $_dotcom_config_keys; do
    [[ -n ${(P)key} ]] && _dotcom_preset+=($key)
  done

  [[ -r $_dotcom_config_file ]] || return 0

  # read KEY=value lines; the file is never run as code
  local line value
  while IFS= read -r line; do
    [[ $line == DOTCOM_*=* ]] || continue
    key=${line%%=*}
    value=${line#*=}
    (( ${_dotcom_config_keys[(Ie)$key]} )) || continue
    (( ${_dotcom_preset[(Ie)$key]} )) && continue
    typeset -g "$key=$value"
  done < $_dotcom_config_file
}

# Saves KEY=value to the settings file; an empty value removes the key.
_dotcom_config_set() {
  local key=$1 value=${2//$'\n'/}
  local -a lines=()
  mkdir -p ${_dotcom_config_file:h}
  [[ -r $_dotcom_config_file ]] && lines=("${(@f)$(<$_dotcom_config_file)}")
  lines=(${lines:#$key=*})
  [[ -n $value ]] && lines+=("$key=$value")
  print -rl -- $lines > $_dotcom_config_file
}

_dotcom_read_config

# ---------------------------------------------------------------------------
# Colors
#
# The colors come from a theme (see themes.zsh, or run `dotcom theme`).
# Terminals with 24-bit color get them exactly. Anywhere else zsh picks the
# closest of the 256 standard colors. Single colors can be overridden in
# ~/.zshrc before this file is sourced, e.g.
#   DOTCOM_COLOR_DIR='#ffb86b'
# ---------------------------------------------------------------------------

_dotcom_has_truecolor() {
  if [[ -n $DOTCOM_TRUECOLOR ]]; then
    [[ $DOTCOM_TRUECOLOR == (1|on|yes|true) ]]
    return
  fi
  [[ $COLORTERM == (truecolor|24bit) ]] && return 0
  # Terminal.app supports 24-bit color from macOS 26 on (version 460+),
  # but doesn't set COLORTERM.
  [[ $TERM_PROGRAM == Apple_Terminal && ${TERM_PROGRAM_VERSION%%.*} -ge 460 ]] && return 0
  return 1
}

if _dotcom_has_truecolor; then
  typeset -g _dotcom_color_mode=truecolor
else
  typeset -g _dotcom_color_mode=256
  zmodload zsh/nearcolor 2>/dev/null
fi

source "$_dotcom_dir/themes.zsh"
_dotcom_apply_colors

# ---------------------------------------------------------------------------
# Git branch
# ---------------------------------------------------------------------------

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats       '%b'
zstyle ':vcs_info:git:*' actionformats '%b|%a'

# ---------------------------------------------------------------------------
# Prompt
#
#   ●●● you » ~/Desktop » ⎇ main ✦  ✖ 404
#   ➜
# ---------------------------------------------------------------------------

_dotcom_precmd() {
  local last_status=$?
  local -A c=("${(@kv)_dotcom_color}")

  vcs_info

  # A blank line between commands, but not above the very first prompt.
  if [[ -n $_dotcom_spaced ]]; then
    print
  else
    typeset -g _dotcom_spaced=1
  fi

  local p=""
  p+="%F{${c[error]}}●%F{${c[dir]}}●%F{${c[branch]}}●%f "
  if [[ -n $DOTCOM_NAME ]]; then
    typeset -g _dotcom_name=${DOTCOM_NAME//\%/%%}
    p+="%B%F{${c[user]}}"'${_dotcom_name}'"%f%b"
  else
    p+="%B%F{${c[user]}}%n%f%b"
  fi
  p+=" %F{${c[dim]}}»%f %F{${c[dir]}}%~%f"

  if [[ -n $vcs_info_msg_0_ ]]; then
    # The branch name goes in through a variable, never pasted into PROMPT,
    # so a branch called `$(something)` is shown, not run. % is doubled so
    # it isn't read as a prompt code either.
    typeset -g _dotcom_branch=${vcs_info_msg_0_//\%/%%}
    p+=" %F{${c[dim]}}»%f %F{${c[branch]}}⎇ "'${_dotcom_branch}'"%f"
  fi

  p+=" %F{${c[spark]}}✦%f"

  if (( last_status != 0 )); then
    _dotcom_http_status $last_status "$_dotcom_last_cmd"
    p+="  %B%F{${c[error]}}✖ ${reply[1]}%f%b %F{${c[error]}}${reply[2]}%f"
    if [[ -n $DOTCOM_SHOW_EXIT_CODE ]]; then
      p+=" %F{${c[dim]}}(exit ${last_status})%f"
    fi
  fi

  p+=$'\n'"%B%F{${c[arrow]}}➜%f%b "

  PROMPT=$p
  RPROMPT=''
}

# Turns an exit status into a web-server style code, in $reply:
#   127 command not found  → 404 not found
#   126 not allowed to run → 403 forbidden
#   130 stopped with Ctrl+C → 408 timeout
#   a failed cd, ls, cat…  → 404 not found
#   anything else          → 500 server error
_dotcom_http_status() {
  local exit_status=$1 cmd=${${2## #}%% *}
  case $exit_status in
    127) reply=(404 'not found') ;;
    126) reply=(403 'forbidden') ;;
    130) reply=(408 'timeout') ;;
    *)
      if [[ $cmd == (cd|pushd|popd|ls|cat|less|open|source|.) ]]; then
        reply=(404 'not found')
      else
        reply=(500 'server error')
      fi
      ;;
  esac
}

_dotcom_preexec() {
  typeset -g _dotcom_last_cmd=$1
  # After `clear`, start at the very top again.
  [[ $1 == (clear|reset)* ]] && unset _dotcom_spaced
}

add-zsh-hook precmd _dotcom_precmd
add-zsh-hook preexec _dotcom_preexec

# ---------------------------------------------------------------------------
# Startup banner and the `dotcom` command (they live next to this file)
# ---------------------------------------------------------------------------

source "$_dotcom_dir/banner.zsh"
source "$_dotcom_dir/command.zsh"
source "$_dotcom_dir/notfound.zsh"

# Only once per shell, so `dotcom reload` doesn't replay the intro.
if [[ -z $_dotcom_loaded ]]; then
  typeset -g _dotcom_loaded=1
  _dotcom_banner
fi
