# dotcom.os
# A zsh prompt straight out of the 2000 tech boom.
#
# Load it from your ~/.zshrc:
#   source /path/to/dotcom-os/dotcom-os.zsh

# Nothing to do for scripts and other non-interactive shells.
[[ -o interactive ]] || return 0

autoload -Uz vcs_info add-zsh-hook
setopt prompt_subst

# ---------------------------------------------------------------------------
# Colors
#
# Terminals that support truecolor (iTerm2, Ghostty, WezTerm, kitty, VS Code)
# get the exact hex colors. Everything else, like Terminal.app, gets the
# matching ANSI color, which the bundled Terminal profile sets to the same
# palette. Any color can be overridden before this file is sourced, e.g.
#   DOTCOM_COLOR_DIR='#ffb86b'
# ---------------------------------------------------------------------------

typeset -gA _dotcom_hex=(
  user   '#b9c8e6'
  dir    '#8fb3ff'
  branch '#9fd3a8'
  spark  '#e8b4d8'
  arrow  '#8fb3ff'
  dim    '#56617a'
  error  '#f08a8a'
  text   '#e7ecf5'
)

typeset -gA _dotcom_ansi=(
  user   12
  dir    4
  branch 2
  spark  5
  arrow  4
  dim    8
  error  1
  text   15
)

typeset -gA _dotcom_color
() {
  local role var
  for role in ${(k)_dotcom_hex}; do
    var="DOTCOM_COLOR_${(U)role}"
    if [[ -n ${(P)var} ]]; then
      _dotcom_color[$role]=${(P)var}
    elif [[ $COLORTERM == (truecolor|24bit) ]]; then
      _dotcom_color[$role]=${_dotcom_hex[$role]}
    else
      _dotcom_color[$role]=${_dotcom_ansi[$role]}
    fi
  done
}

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
    p+="  %B%F{${c[error]}}✖ 404%f%b"
    if [[ -n $DOTCOM_SHOW_EXIT_CODE ]]; then
      p+=" %F{${c[dim]}}(exit ${last_status})%f"
    fi
  fi

  p+=$'\n'"%B%F{${c[arrow]}}➜%f%b "

  PROMPT=$p
  RPROMPT=''
}

# After `clear`, start at the very top again.
_dotcom_preexec() {
  [[ $1 == (clear|reset)* ]] && unset _dotcom_spaced
}

add-zsh-hook precmd _dotcom_precmd
add-zsh-hook preexec _dotcom_preexec

# ---------------------------------------------------------------------------
# Startup banner (lives next to this file)
# ---------------------------------------------------------------------------

source "${${(%):-%x}:A:h}/banner.zsh"
