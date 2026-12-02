# Mod: back. A browser's Back and Forward buttons, for folders:
#
#   back        the folder you were in before (back 3: three steps)
#   forward     undo a back
#   back -l     where Back and Forward would take you
#
# `back` and `forward` are only made when nothing else has those names;
# `dotcom back` and `dotcom forward` always work.

_dotcom_mod back useful on 'back and forward buttons for folders, like a browser'
_dotcom_mod_example back 'back · forward · back -l'
_dotcom_mod_cmd back back
_dotcom_mod_cmd forward back

typeset -ga _dotcom_back_stack=() _dotcom_fwd_stack=()
typeset -g _dotcom_back_last=$PWD _dotcom_back_moving=''

_dotcom_mod_back_chpwd() {
  if [[ -z $_dotcom_back_moving ]]; then
    # a normal cd: new history, like clicking a link
    [[ $_dotcom_back_last != $PWD ]] && _dotcom_back_stack+=($_dotcom_back_last)
    _dotcom_fwd_stack=()
    (( ${#_dotcom_back_stack} > 50 )) && _dotcom_back_stack=("${(@)_dotcom_back_stack[-50,-1]}")
  fi
  _dotcom_back_last=$PWD
}

_dotcom_back_go() {
  local dir=$1
  if [[ ! -d $dir ]]; then
    _dotcom_fail "404 not found: $(_dotcom_short_path $dir) isn't there anymore"
    return 1
  fi
  _dotcom_back_moving=1
  builtin cd -- $dir
  local rc=$?
  _dotcom_back_moving=''
  _dotcom_back_last=$PWD
  return rc
}

_dotcom_back_list() {
  local -A c=("${(@kv)_dotcom_color}")
  local -i i
  print -P -- "  %F{${c[dim]}}back:%f"
  if (( ! ${#_dotcom_back_stack} )); then
    print -P -- "    %F{${c[dim]}}(nothing yet)%f"
  fi
  for (( i = ${#_dotcom_back_stack}; i >= 1 && i > ${#_dotcom_back_stack} - 10; i-- )); do
    print -P -- "    %F{${c[text]}}$(( ${#_dotcom_back_stack} - i + 1 ))%f  %F{${c[fg]}}${$(_dotcom_short_path ${_dotcom_back_stack[i]})//\%/%%}%f"
  done
  print -P -- "  %F{${c[dim]}}you are here:%f %F{${c[dir]}}${$(_dotcom_short_path $PWD)//\%/%%}%f"
  if (( ${#_dotcom_fwd_stack} )); then
    print -P -- "  %F{${c[dim]}}forward:%f"
    for (( i = ${#_dotcom_fwd_stack}; i >= 1 && i > ${#_dotcom_fwd_stack} - 10; i-- )); do
      print -P -- "    %F{${c[text]}}$(( ${#_dotcom_fwd_stack} - i + 1 ))%f  %F{${c[fg]}}${$(_dotcom_short_path ${_dotcom_fwd_stack[i]})//\%/%%}%f"
    done
  fi
}

_dotcom_back_step() {
  local way=$1 n=${2:-1}
  if [[ $n == -l ]]; then
    _dotcom_back_list
    return
  fi
  if [[ $n != <1-> ]]; then
    _dotcom_fail "use: $way, $way <steps>, or $way -l"
    return 1
  fi
  local -i i
  local here=$PWD target
  for (( i = 0; i < n; i++ )); do
    if [[ $way == back ]]; then
      (( ${#_dotcom_back_stack} )) || break
      _dotcom_fwd_stack+=($here)
      target=${_dotcom_back_stack[-1]}
      _dotcom_back_stack[-1]=()
    else
      (( ${#_dotcom_fwd_stack} )) || break
      _dotcom_back_stack+=($here)
      target=${_dotcom_fwd_stack[-1]}
      _dotcom_fwd_stack[-1]=()
    fi
    here=$target
  done
  if [[ -z $target ]]; then
    _dotcom_note "nothing to go $way to"
    return 1
  fi
  _dotcom_back_go $target
}

_dotcom_mod_back_cmd() { _dotcom_back_step ${_dotcom_mod_word:-back} "$@" }

_dotcom_mod_back_complete() {
  (( CURRENT == 3 )) || return
  local -a opts=('-l:list where back and forward would take you')
  _describe -t commands 'back' opts
  compadd -x 'or how many folders to go, like 2'
}

# plain `back` and `forward`, unless something else already has the name
_dotcom_back_free() {
  (( $+commands[$1] || $+aliases[$1] )) && return 1
  (( $+functions[$1] )) && [[ ${functions[$1]} != *_dotcom_back_step* ]] && return 1
  return 0
}
_dotcom_back_free back && back() {
  setopt localoptions no_prompt_subst
  _dotcom_mod_on back || { _dotcom_fail "back is off. Turn it on: dotcom back on"; return 1 }
  _dotcom_back_step back "$@"
}
_dotcom_back_free forward && forward() {
  setopt localoptions no_prompt_subst
  _dotcom_mod_on back || { _dotcom_fail "back is off. Turn it on: dotcom back on"; return 1 }
  _dotcom_back_step forward "$@"
}
