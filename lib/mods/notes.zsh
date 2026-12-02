# Mod: notes. Sticky notes on folders. Leave one, and the next time you
# come in, it's there:
#
#   dotcom note "fix the login bug"   leave a note in this folder
#   dotcom note                       the notes here
#   dotcom note done <n>              take one down
#   dotcom notes                      every note, in every folder
#
#   ✎ under construction here: fix the login bug
#
# Kept in ~/.config/dotcom-os/notes as "folder<TAB>when<TAB>note" lines.

_dotcom_mod notes useful on 'sticky notes on folders: they show up when you come back'
_dotcom_mod_example notes 'dotcom note "fix login" · dotcom notes'
_dotcom_mod_cmd note notes
_dotcom_mod_cmd notes notes

typeset -g _dotcom_notes_file=$_dotcom_mod_dir/notes

# every note, in $reply as folder when text folder when text …
_dotcom_notes_read() {
  reply=()
  [[ -r $_dotcom_notes_file ]] || return 0
  local dir when text
  while IFS=$'\t' read -r dir when text; do
    [[ -n $dir && -n $text ]] && reply+=("$dir" "$when" "$text")
  done < $_dotcom_notes_file
}

_dotcom_notes_write() {
  [[ -d ${_dotcom_notes_file:h} ]] || command mkdir -p ${_dotcom_notes_file:h} 2>/dev/null
  local -a all=("$@") lines=()
  local -i i
  for (( i = 1; i + 2 <= ${#all}; i += 3 )); do
    lines+=("${all[i]}"$'\t'"${all[i+1]}"$'\t'"${all[i+2]}")
  done
  if (( ${#lines} )); then
    print -rl -- $lines >| $_dotcom_notes_file
  else
    command rm -f $_dotcom_notes_file
  fi
}

# "3d ago" for an epoch, in $REPLY
_dotcom_notes_age() {
  local -i s=$(( EPOCHSECONDS - $1 ))
  if (( s < 60 )); then REPLY="just now"
  elif (( s < 3600 )); then REPLY="$(( s / 60 ))m ago"
  elif (( s < 86400 )); then REPLY="$(( s / 3600 ))h ago"
  else REPLY="$(( s / 86400 ))d ago"
  fi
}

# the notes for one folder, printed; $2 = short (for cd)
_dotcom_notes_show() {
  local dir=$1 short=$2
  local -A c=("${(@kv)_dotcom_color}")
  _dotcom_notes_read
  local -a all=("${reply[@]}")
  local -i i n=0
  for (( i = 1; i + 2 <= ${#all}; i += 3 )); do
    [[ ${all[i]} == $dir ]] || continue
    n+=1
    _dotcom_notes_age ${all[i+1]}
    if [[ -n $short ]]; then
      print -P -- "%F{${c[spark]}}✎ under construction here:%f %F{${c[text]}}${all[i+2]//\%/%%}%f %F{${c[dim]}}(${REPLY})%f"
    else
      print -P -- "  %F{${c[text]}}${(l:2:)n}%f  %F{${c[fg]}}${all[i+2]//\%/%%}%f  %F{${c[dim]}}${REPLY}%f"
    fi
  done
  REPLY=$n
}

_dotcom_mod_notes_chpwd() {
  # not inside $(cd dir && pwd) or a script's subshell: that output is data
  [[ -o interactive ]] && (( ZSH_SUBSHELL == 0 )) || return 0
  [[ -r $_dotcom_notes_file ]] || return 0
  _dotcom_notes_show $PWD short
}

_dotcom_mod_notes_cmd() {
  local -A c=("${(@kv)_dotcom_color}")
  _dotcom_notes_read
  local -a all=("${reply[@]}")
  local -i i n

  # dotcom notes: everything, grouped by folder
  if [[ $_dotcom_mod_word == notes && -z $1 ]]; then
    if (( ! ${#all} )); then
      _dotcom_note "no notes anywhere. Leave one: dotcom note \"something to remember\""
      return
    fi
    print
    print -P -- "  %B%F{${c[dir]}}UNDER CONSTRUCTION%f%b   %F{${c[dim]}}every folder with notes%f"
    local -a dirs=()
    for (( i = 1; i + 2 <= ${#all}; i += 3 )); do
      (( ${dirs[(Ie)${all[i]}]} )) || dirs+=(${all[i]})
    done
    local dir
    for dir in $dirs; do
      print
      print -P -- "  %F{${c[dir]}}${$(_dotcom_short_path $dir)//\%/%%}%f"
      _dotcom_notes_show $dir
    done
    print
    return
  fi

  case $1 in
    '')
      print
      _dotcom_notes_show $PWD
      if (( REPLY == 0 )); then
        _dotcom_note "no notes here. Leave one: dotcom note \"something to remember\""
      else
        print
        _dotcom_note "done with one? dotcom note done <number>"
      fi
      ;;
    done|rm|remove)
      if [[ $2 != <1-> ]]; then
        _dotcom_fail "use: dotcom note done <number>   (see them: dotcom note)"
        return 1
      fi
      n=0
      for (( i = 1; i + 2 <= ${#all}; i += 3 )); do
        [[ ${all[i]} == $PWD ]] || continue
        n+=1
        if (( n == $2 )); then
          local text=${all[i+2]}
          all[i,i+2]=()
          _dotcom_notes_write "${all[@]}"
          _dotcom_ok "done: $text"
          return
        fi
      done
      _dotcom_fail "there's no note $2 in this folder   (dotcom note lists this folder's; to clear one from another folder, cd there first)"
      return 1
      ;;
    *)
      local text="$*"
      text=${text//$'\t'/ }
      text=${text//$'\n'/ }
      all+=("$PWD" "$EPOCHSECONDS" "$text")
      _dotcom_notes_write "${all[@]}"
      _dotcom_ok "noted. It'll be here when you come back to $(_dotcom_short_path $PWD)"
      ;;
  esac
}

_dotcom_mod_notes_complete() {
  (( CURRENT == 3 )) || return
  if [[ $words[2] == note ]]; then
    local -a picks=('done:clear a note here when it is done: done 1')
    _describe -t notes 'notes' picks
    compadd -x 'or type the note, like: "fix the login bug"'
    _dotcom_menu_only
  else
    compadd -x 'or nothing: every note, in every folder'
  fi
}
