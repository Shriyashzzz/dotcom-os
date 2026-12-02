# Mods: small add-ons, one file each in lib/mods/, listed by `dotcom mods`.
#
#   dotcom mods                 every mod, on or off, and what it does
#   dotcom <mod> on|off         turn one on or off (saved for every window),
#                               like any other switch: dotcom pet on
#   dotcom mods on|off <name…>  the same, for several at once
#
# Writing a mod: make lib/mods/<name>.zsh. Register it, then define any of
# these, all optional (<name> is the mod's name):
#
#   _dotcom_mod <name> <group> <on|off> 'what it does'
#   _dotcom_mod_cmd <word> <name>     `dotcom <word> …` runs _dotcom_mod_<name>_cmd
#   _dotcom_mod_example <name> 'text' how to use it, shown in `dotcom mods`
#
#   _dotcom_mod_<name>_preexec  "$cmd"           before a command runs
#   _dotcom_mod_<name>_after    status secs cmd  after it finishes
#   _dotcom_mod_<name>_chpwd                     after you change folder
#   _dotcom_mod_<name>_badge    → $REPLY         a badge for the prompt
#   _dotcom_mod_<name>_banner   → $REPLY         a line for the banner
#   _dotcom_mod_<name>_toggle   on|off           when it's switched
#   _dotcom_mod_<name>_cmd      args             for `dotcom <word> …`
#   _dotcom_mod_<name>_complete                  Tab after `dotcom <word>`
#
# `dotcom <word> on` and `off` switch the mod, so _cmd never gets a lone on
# or off. Tab after the word always lists on/off first, then whatever
# _complete adds (compadd -x 'hint' for a hint that always shows).
#
# A mod that's off does nothing: none of its functions run.

zmodload zsh/mathfunc 2>/dev/null   # int() for mods that round

typeset -ga _dotcom_mods=()
typeset -gA _dotcom_mod_group=() _dotcom_mod_default=() _dotcom_mod_desc=() _dotcom_mod_cmds=() _dotcom_mod_try=()
typeset -ga _dotcom_mod_groups=(useful safety fun)
typeset -gA _dotcom_mod_group_title=(
  useful 'USEFUL'
  safety 'SAFETY AND FOCUS'
  fun    'JUST FOR FUN'
)

# where mods keep their files: ~/.config/dotcom-os
typeset -g _dotcom_mod_dir=${_dotcom_config_file:h}

_dotcom_mod() {
  local name=$1
  (( ${_dotcom_mods[(Ie)$name]} )) || _dotcom_mods+=($name)
  # a group of your own gets its own heading in the list
  if [[ -n $2 ]] && (( ! ${_dotcom_mod_groups[(Ie)$2]} )); then
    _dotcom_mod_groups+=($2)
    _dotcom_mod_group_title[$2]=${(U)2}
  fi
  _dotcom_mod_group[$name]=${2:-useful}
  _dotcom_mod_default[$name]=$3
  _dotcom_mod_desc[$name]=$4
}

_dotcom_mod_cmd() { _dotcom_mod_cmds[$1]=$2 }

# how to use it, for the list: _dotcom_mod_example <name> 'dotcom fav add · dotcom fav'
_dotcom_mod_example() { _dotcom_mod_try[$1]=$2 }

# DOTCOM_MOD_<NAME>, e.g. DOTCOM_MOD_ETA
_dotcom_mod_var() { REPLY="DOTCOM_MOD_${(U)1//-/_}" }

_dotcom_mod_on() {
  _dotcom_mod_var $1
  [[ ${(P)REPLY:-${_dotcom_mod_default[$1]:-off}} == on ]]
}

# Runs one hook in every mod that's on and has it.
_dotcom_mods_run() {
  emulate -L zsh
  # Mods print text people typed (notes, examples, commands): with
  # prompt_subst on, print -P would run any $(…) in it. Off while mods run.
  setopt localoptions no_prompt_subst
  local hook=$1 name
  shift
  for name in $_dotcom_mods; do
    (( $+functions[_dotcom_mod_${name}_$hook] )) || continue
    _dotcom_mod_on $name || continue
    _dotcom_mod_${name}_$hook "$@"
  done
}

# Badges and banner lines from every mod that's on, in $reply.
_dotcom_mods_collect() {
  emulate -L zsh
  setopt localoptions no_prompt_subst
  local hook=$1 name
  local -a out=()
  for name in $_dotcom_mods; do
    (( $+functions[_dotcom_mod_${name}_$hook] )) || continue
    _dotcom_mod_on $name || continue
    REPLY=''
    _dotcom_mod_${name}_$hook && [[ -n $REPLY ]] && out+=("$REPLY")
  done
  reply=("${out[@]}")
}

# the command running now, and the one before it (for please and copy)
typeset -g _dotcom_cmd_now='' _dotcom_cmd_before=''
# 1 when the command that ran shouldn't be written down by any mod (recap,
# eta): you kept it out of your history with a leading space
# (hist_ignore_space) or HISTORY_IGNORE, or it holds a key or password
typeset -gi _dotcom_cmd_unlogged=0
_dotcom_mods_preexec() {
  # your history options, read before emulate resets them for us
  local -i ignore_space=0 no_history=0
  [[ -o hist_ignore_space ]] && ignore_space=1
  # history switched off (no HISTFILE, SAVEHIST=0, or fc -p for a private
  # session): nothing gets logged either
  [[ -z ${HISTFILE:-} ]] || (( ${SAVEHIST:-1} == 0 )) && no_history=1
  emulate -L zsh
  _dotcom_cmd_before=$_dotcom_cmd_now
  _dotcom_cmd_now=$1
  _dotcom_cmd_unlogged=0
  if (( no_history )); then
    _dotcom_cmd_unlogged=1
  elif (( ignore_space )) && [[ $1 == ' '* ]]; then
    _dotcom_cmd_unlogged=1
  elif [[ -n ${HISTORY_IGNORE:-} && $1 == ${~HISTORY_IGNORE} ]]; then
    _dotcom_cmd_unlogged=1
  elif (( $+functions[_dotcom_private_line] )) && _dotcom_mod_on privacy && _dotcom_private_line "$1"; then
    _dotcom_cmd_unlogged=1
  fi
  _dotcom_mods_run preexec "$1"
}

# What mods keep (notes, logs, estimates) is yours alone: the folder is
# readable only by you. Done once; a marker file remembers it.
() {
  local dir=$_dotcom_mod_dir
  [[ -d $dir ]] || command mkdir -p -m 700 $dir 2>/dev/null
  [[ -e $dir/.private ]] && return
  command chmod 700 $dir 2>/dev/null && : >| $dir/.private 2>/dev/null
}
_dotcom_mods_chpwd()   { _dotcom_mods_run chpwd }

# Called by the prompt after every command (lib/prompt.zsh).
_dotcom_modkit_after() {
  (( ${_dotcom_last_elapsed:-0} > 0 )) || return 0
  _dotcom_mods_run after ${_dotcom_last_status:-0} ${_dotcom_last_elapsed:-0} "$_dotcom_last_cmd"
}

# Banner lines, printed under the banner (lib/banner.zsh).
_dotcom_mods_banner_lines() {
  setopt localoptions no_prompt_subst
  _dotcom_mods_collect banner
  (( ${#reply} )) || return 0
  local -A c=("${(@kv)_dotcom_color}")
  local line part
  for line in "${reply[@]}"; do
    # wrapped at a space to fit the window, the rest indented under it
    _dotcom_wrap "$line" $(( ${COLUMNS:-80} - 3 ))
    for part in "${reply2[@]}"; do
      print -P -- "  %F{${c[dim]}}${part//\%/%%}%f"
    done
  done
}


autoload -Uz add-zsh-hook
add-zsh-hook preexec _dotcom_mods_preexec
add-zsh-hook chpwd _dotcom_mods_chpwd

# ---------------------------------------------------------------------------
# dotcom mods
# ---------------------------------------------------------------------------

_dotcom_cmd_mods() {
  emulate -L zsh
  setopt no_prompt_subst
  local -A c=("${(@kv)_dotcom_color}")
  local action=$1
  (( $# )) && shift

  case $action in
    ''|list)
      print
      print -P -- "  %B%F{${c[dir]}}MODS%f%b   %F{${c[dim]}}turn one on or off: dotcom <name> on|off%f"
      local group name state cmds w part shown st
      for group in $_dotcom_mod_groups; do
        print
        print -P -- "  %F{${c[text]}}${_dotcom_mod_group_title[$group]}%f"
        for name in $_dotcom_mods; do
          [[ ${_dotcom_mod_group[$name]} == $group ]] || continue
          if _dotcom_mod_on $name; then
            state="%F{${c[branch]}}on %f"
          else
            state="%F{${c[dim]}}off%f"
          fi
          cmds=${_dotcom_mod_try[$name]:+ ${_dotcom_mod_try[$name]}}
          if [[ -z $cmds ]]; then
            for w in ${(k)_dotcom_mod_cmds}; do
              [[ ${_dotcom_mod_cmds[$w]} == $name ]] && cmds+=" dotcom $w"
            done
          fi
          _dotcom_wrap "${_dotcom_mod_desc[$name]}" $(( ${COLUMNS:-80} - 24 ))
          shown=$name st=$state
          for part in "${reply2[@]}"; do
            print -P -- "    %F{${c[user]}}${(r:12:)shown}%f ${st:-   }  %F{${c[fg]}}${part//\%/%%}%f"
            shown='' st=''
          done
          # "try: dotcom fav", or just how it works when there's nothing to type
          if [[ $cmds == ' nothing to type'* ]]; then
            print -P -- "    ${(r:12:): }      %F{${c[dim]}}${${cmds# nothing to type: }//\%/%%}%f"
          elif [[ -n $cmds ]]; then
            print -P -- "    ${(r:12:): }      %F{${c[dim]}}try:${cmds//\%/%%}%f"
          fi
        done
      done
      print
      ;;
    on|off)
      if (( ! $# )); then
        _dotcom_fail "which mod? e.g. dotcom mods $action pet   (see them all: dotcom mods)"
        return 1
      fi
      local name
      local -i bad=0
      for name in "$@"; do
        if (( ! ${_dotcom_mods[(Ie)$name]} )); then
          _dotcom_fail "no mod called $name   (see them all: dotcom mods)"
          bad=1
          continue
        fi
        _dotcom_mod_var $name
        typeset -g "$REPLY=$action"
        _dotcom_config_set $REPLY $action
        _dotcom_ok "$name $action"
        (( $+functions[_dotcom_mod_${name}_toggle] )) && _dotcom_mod_${name}_toggle $action
      done
      return $bad   # (not the toggle line's status: false for mods without that hook)
      ;;
    *)
      _dotcom_fail "use: dotcom <name> on, dotcom <name> off, or dotcom mods for the list"
      return 1
      ;;
  esac
}

# `dotcom <word>` for a mod's own command; says so when the mod is off.
_dotcom_mod_dispatch() {
  local word=$1 name=${_dotcom_mod_cmds[$1]}
  shift
  # dotcom np on, dotcom pet off: a mod switches like any other switch
  if (( $# == 1 )) && [[ $1 == (on|off) ]]; then
    _dotcom_cmd_mods $1 $name
    return
  fi
  if ! _dotcom_mod_on $name; then
    _dotcom_fail "$name is off. Turn it on: dotcom $word on"
    return 1
  fi
  # the word you typed, for mods with more than one (back and forward)
  typeset -g _dotcom_mod_word=$word
  _dotcom_mod_${name}_cmd "$@"
}

# load every mod in lib/mods/, and your own from ~/.config/dotcom-os/mods/
# (that folder survives updates). A file of yours with a built-in's name
# is loaded instead of the built-in, not on top of it.
() {
  local mod
  local -F t
  local -A file=()
  for mod in $_dotcom_dir/lib/mods/*.zsh(N) $_dotcom_mod_dir/mods/*.zsh(N); do
    file[${mod:t:r}]=$mod
  done
  local name
  for name in ${(ok)file}; do      # in name order, so the list is stable
    mod=${file[$name]}
    t=$EPOCHREALTIME
    source $mod
    _dotcom_load_ms[mod:${mod:t:r}]=$(( (EPOCHREALTIME - t) * 1000 ))
  done
}
