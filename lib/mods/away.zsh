# Mod: away. An away message, 2000-style:
#
#   dotcom away "lunch, back at 1"
#
#   away: lunch, back at 1       in the prompt, in every window
#
# The next command you run, in any window, ends it:
#
#   ✉ welcome back! you were away 47m (lunch, back at 1)
#     meanwhile: npm run build finished in another window, 4m 12s ✔
#
# "Meanwhile" comes from the recap mod's log, so it needs recap on.

_dotcom_mod away fun on 'an away message in every window, and what finished while you were gone'
_dotcom_mod_example away 'dotcom away "lunch"'
_dotcom_mod_cmd away away

typeset -g _dotcom_away_file=$_dotcom_mod_dir/away

_dotcom_away_read() {
  reply=()
  [[ -r $_dotcom_away_file ]] || return 1
  local line=$(<$_dotcom_away_file)
  reply=("${line%%$'\t'*}" "${line#*$'\t'}")
  [[ ${reply[1]} == <-> ]]
}

_dotcom_mod_away_badge() {
  _dotcom_away_read || return 1
  REPLY="away${reply[2]:+: ${reply[2][1,30]}}"
}

# any command (except setting it again) means you're back
_dotcom_mod_away_preexec() {
  [[ -r $_dotcom_away_file ]] || return 0
  [[ $1 == (dotcom away*|dotcom mods*) ]] && return 0
  _dotcom_away_read || { command rm -f $_dotcom_away_file; return 0; }
  local -i since=${reply[1]}
  local why=${reply[2]}
  command rm -f $_dotcom_away_file
  local -A c=("${(@kv)_dotcom_color}")
  _dotcom_format_duration $(( EPOCHSECONDS - since ))
  print -P -- "%F{${c[spark]}}✉ welcome back!%f %F{${c[fg]}}you were away ${REPLY}${why:+ (${why//\%/%%})}%f"

  # what finished in other windows meanwhile (from the recap log)
  local day when pid secs st dir cmd mark
  local -a done_list=()
  for day in $_dotcom_mod_dir/log/*.tsv(N.mh-48); do
    while IFS=$'\t' read -r when pid secs st dir cmd; do
      [[ $when == <-> && $secs == <-> ]] || continue
      (( when >= since && pid != $$ && secs >= 10 )) || continue
      mark='✔'
      (( st != 0 )) && mark='✖'
      _dotcom_format_duration $secs
      done_list+=("${cmd[1,40]} finished in another window, $REPLY $mark")
    done < $day
  done
  local item
  (( ${#done_list} > 5 )) && done_list=("${(@)done_list[-5,-1]}")
  for item in "${done_list[@]}"; do
    print -P -- "  %F{${c[dim]}}meanwhile:%f %F{${c[fg]}}${item//\%/%%}%f"
  done
}

_dotcom_mod_away_cmd() {
  if [[ $1 == (back|clear) ]]; then
    command rm -f $_dotcom_away_file
    _dotcom_ok "welcome back"
    return
  fi
  # already away and no new message: say so, rather than resetting the clock
  if (( ! $# )) && _dotcom_away_read; then
    _dotcom_format_duration $(( EPOCHSECONDS - reply[1] ))
    _dotcom_note "you've been away ${REPLY}${reply[2]:+: ${reply[2]}}. dotcom away back ends it; any command does too."
    return
  fi
  local msg="$*"
  msg=${msg//$'\t'/ }
  msg=${msg//$'\n'/ }
  [[ -d ${_dotcom_away_file:h} ]] || command mkdir -p ${_dotcom_away_file:h} 2>/dev/null
  print -r -- "$EPOCHSECONDS"$'\t'"$msg" >| $_dotcom_away_file
  _dotcom_ok "away${msg:+: $msg}. The next command you run, in any window, means you're back."
  [[ -n $msg ]] || _dotcom_note "add a message for every window to show: dotcom away \"lunch, back at 1\""
}

_dotcom_mod_away_complete() {
  (( CURRENT == 3 )) || { compadd -x 'the rest of your away message'; return }
  local -a opts=('back:end the away message now (you are back)')
  _describe -t commands 'away' opts
  compadd -x 'or type a message, like: lunch, back at 1'
  _dotcom_menu_only
}

# switched off while you're away: the away message ends too
_dotcom_mod_away_toggle() {
  [[ $1 == off && -e $_dotcom_away_file ]] || return 0
  command rm -f $_dotcom_away_file
  _dotcom_note "your away message ended too. (Just ending it, next time: dotcom away back)"
}
