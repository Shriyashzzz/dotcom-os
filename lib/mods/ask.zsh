# Mod: ask. Forgot how a command goes? Ask Dial, the helpful modem:
#
#   ?? tar                 examples for tar
#   ?? add 'tar -xzf x.tgz' unpack a tgz     save your own, with a note
#   ?? forget 3            remove one of yours
#
# Answers come from your own saved examples first, then tldr (if you have
# it installed), then the EXAMPLES section of the command's manual page.
# Everything is on your computer: nothing is looked up online.

_dotcom_mod ask useful on '?? tar shows examples: yours, then tldr, then the manual'
_dotcom_mod_example ask '?? tar · ?? add '\''cmd'\'' what it does'
_dotcom_mod_cmd ask ask

typeset -g _dotcom_ask_file=$_dotcom_mod_dir/snippets

# `??` works without quotes: noglob keeps zsh from reading it as a pattern.
# Only if you don't have a ?? of your own; `dotcom ask` always works.
if [[ -z ${aliases[??]} || ${aliases[??]} == 'noglob _dotcom_ask_run' ]]; then
  alias '??'='noglob _dotcom_ask_run'
fi

_dotcom_mod_ask_complete() {
  if (( CURRENT == 3 )); then
    local -a opts=(
      'add:save an example of your own: add '\''cmd'\'' what it does'
      'forget:delete one of your examples'
      'mine:list your own examples'
    )
    _describe -t commands 'ask' opts
    compadd -x 'or a command to look up, like: tar'
  fi
}
# switched off: ?? goes away, and comes back when it's switched on
_dotcom_mod_ask_toggle() {
  if [[ $1 == off && ${aliases[??]} == 'noglob _dotcom_ask_run' ]]; then
    unalias '??'
  elif [[ $1 == on && -z ${aliases[??]} ]]; then
    alias '??'='noglob _dotcom_ask_run'
  fi
}
_dotcom_ask_run() {
  emulate -L zsh
  setopt localoptions no_prompt_subst
  _dotcom_mod_on ask || { _dotcom_fail "ask is off. Turn it on: dotcom ask on"; return 1 }
  _dotcom_mod_ask_cmd "$@"
}

# your examples, in $reply as command note command note …
_dotcom_ask_read() {
  reply=()
  [[ -r $_dotcom_ask_file ]] || return 0
  local cmd note
  while IFS=$'\t' read -r cmd note; do
    [[ -n $cmd ]] && reply+=("$cmd" "$note")
  done < $_dotcom_ask_file
}

_dotcom_ask_write() {
  [[ -d ${_dotcom_ask_file:h} ]] || command mkdir -p ${_dotcom_ask_file:h} 2>/dev/null
  local -a all=("$@") lines=()
  local -i i
  for (( i = 1; i < ${#all}; i += 2 )); do
    lines+=("${all[i]}"$'\t'"${all[i+1]}")
  done
  if (( ${#lines} )); then
    print -rl -- $lines >| $_dotcom_ask_file
  else
    command rm -f $_dotcom_ask_file
  fi
}

# The EXAMPLES section of a manual page, at most $2 lines.
_dotcom_ask_man() {
  local page=$1 line
  local -i on=0 n=0 max=${2:-24}
  local text
  text=$(MANWIDTH=88 man $page 2>/dev/null | col -bx 2>/dev/null) || return 1
  [[ -n $text ]] || return 1
  for line in "${(@f)text}"; do
    if (( ! on )); then
      [[ $line == (#i)[[:space:]]#example(s|)[[:space:]]# ]] && on=1
      continue
    fi
    # the next all-caps heading ends the section
    [[ $line == [A-Z][A-Z\ ]## ]] && break
    # long manual lines are cut to the window rather than wrapped mid-word
    (( ${#line} > ${COLUMNS:-80} - 3 )) && line="${line[1,${COLUMNS:-80}-4]}…"
    print -r -- "$line"
    (( ++n >= max )) && { print -r -- "    …  (the rest: man $page)"; break }
  done
  (( n > 0 ))
}

_dotcom_mod_ask_cmd() {
  setopt localoptions extendedglob
  local -A c=("${(@kv)_dotcom_color}")
  _dotcom_ask_read
  local -a mine=("${reply[@]}")
  local -i i n

  case $1 in
    '')
      _dotcom_note "ask about a command: ?? tar   ·   save your own: ?? add 'command' what it does"
      return
      ;;
    add|save)
      if [[ -z $2 ]]; then
        _dotcom_fail "use: ?? add 'tar -xzf file.tgz' unpack a tgz"
        return 1
      fi
      local cmd=$2 note="${*[3,-1]}"
      mine+=("${cmd//$'\t'/ }" "${note//$'\t'/ }")
      _dotcom_ask_write "${mine[@]}"
      local -a words=(${(z)cmd})
      _dotcom_ok "saved. Find it again with: ?? ${words[1]}"
      return
      ;;
    forget|rm)
      if [[ $2 != <1-> ]] || (( $2 * 2 > ${#mine} )); then
        _dotcom_fail "use: ?? forget <number>   (see yours: ?? mine)"
        return 1
      fi
      local gone=${mine[$2 * 2 - 1]}
      mine[$2*2-1,$2*2]=()
      _dotcom_ask_write "${mine[@]}"
      _dotcom_ok "forgot: $gone"
      return
      ;;
    mine|list)
      if (( ! ${#mine} )); then
        _dotcom_note "none saved yet: ?? add 'command' what it does"
        return
      fi
      print
      for (( i = 1; i < ${#mine}; i += 2 )); do
        print -P -- "  %F{${c[text]}}${(l:2:)$(( (i + 1) / 2 ))}%f  %F{${c[branch]}}${mine[i]//\%/%%}%f  %F{${c[dim]}}${mine[i+1]//\%/%%}%f"
      done
      print
      return
      ;;
  esac

  local topic="$*"
  print
  print -P -- "  %F{${c[user]}}[:|]%f %F{${c[dim]}}Dial looked up%f %B%F{${c[text]}}${topic//\%/%%}%f%b"
  print

  # 1. yours
  n=0
  for (( i = 1; i < ${#mine}; i += 2 )); do
    [[ ${(L)mine[i]} == *${(L)topic}* || ${(L)mine[i+1]} == *${(L)topic}* ]] || continue
    (( n++ == 0 )) && print -P -- "  %F{${c[dir]}}your examples%f"
    print -P -- "    %F{${c[branch]}}${mine[i]//\%/%%}%f  %F{${c[dim]}}${mine[i+1]//\%/%%}%f"
  done
  (( n )) && print

  # 2. tldr, if it's installed; 3. the manual's examples
  local -a words=(${(z)topic})
  local page=${words[1]}
  if (( $+commands[tldr] )) && tldr $page 2>/dev/null; then
    return
  fi
  local examples line
  if examples=$(_dotcom_ask_man $page 12) && [[ -n $examples ]]; then
    print -P -- "  %F{${c[dir]}}from the manual%f"
    for line in "${(@f)examples}"; do
      print -r -- "  $line"
    done
    print
    return
  fi
  if (( ! n )); then
    if (( $+commands[$page] )) || man -w $page &>/dev/null; then
      print -P -- "  %F{${c[fg]}}No examples in its manual. The whole manual: %F{${c[user]}}man $page%f%F{${c[fg]}}, or try %F{${c[user]}}$page --help%f"
    else
      print -P -- "  %F{${c[error]}}404%f %F{${c[fg]}}Dial couldn't find $page. Save your own: ?? add '$page …' what it does%f"
    fi
    print
  fi
}
