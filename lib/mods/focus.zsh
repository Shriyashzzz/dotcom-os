# Mod: focus. A work timer in the prompt, and a nudge when it's time for
# a break:
#
#   dotcom focus              25 minutes
#   dotcom focus 50 docs      50 minutes, labeled "docs"
#   dotcom focus stop         stop early
#
#   ◷ 18m left · docs         in the prompt, in every window
#
# When the time's up you get a notification (even in another app) and,
# at your next prompt, a line saying so.

_dotcom_mod focus safety on 'a focus timer in the prompt, and a nudge when it is break time'
_dotcom_mod_example focus 'dotcom focus 25 · dotcom focus stop'
_dotcom_mod_cmd focus focus

typeset -g _dotcom_focus_file=$_dotcom_mod_dir/focus

# end<TAB>minutes<TAB>label<TAB>this timer's id, in $reply
_dotcom_focus_read() {
  reply=()
  [[ -r $_dotcom_focus_file ]] || return 1
  local line=$(<$_dotcom_focus_file)
  reply=("${(@ps:\t:)line}")
  [[ ${reply[1]} == <-> ]]
}

# Stops the timer. Nothing is killed: the notifier checks the file before
# it taps you, and stays quiet once its timer is gone (killing a saved pid
# could hit some other program that got the same number after a reboot).
_dotcom_focus_clear() {
  command rm -f $_dotcom_focus_file
}

_dotcom_mod_focus_badge() {
  _dotcom_focus_read || return 1
  local -i left=$(( reply[1] - EPOCHSECONDS ))
  local label=${reply[3]}
  if (( left <= 0 )); then
    REPLY="☕ break time"
    return 0
  fi
  local -i mins=$(( (left + 59) / 60 ))
  REPLY="◷ ${mins}m left${label:+ · $label}"
}

# at the prompt after the time is up: say so once, then clear it
_dotcom_mod_focus_after() {
  _dotcom_focus_read || return 0
  (( reply[1] <= EPOCHSECONDS )) || return 0
  local -A c=("${(@kv)_dotcom_color}")
  print -P -- "%F{${c[spark]}}☕ ${reply[2]} minutes of focus${reply[3]:+ on ${reply[3]//\%/%%}} done. Time for a break.%f"
  command rm -f $_dotcom_focus_file
}

_dotcom_mod_focus_cmd() {
  local -A c=("${(@kv)_dotcom_color}")
  case $1 in
    stop|cancel)
      if _dotcom_focus_read; then
        _dotcom_focus_clear
        _dotcom_ok "focus timer stopped"
      else
        _dotcom_note "no focus timer running"
      fi
      return
      ;;
    '')
      if _dotcom_focus_read && (( reply[1] > EPOCHSECONDS )); then
        local -i left=$(( (reply[1] - EPOCHSECONDS + 59) / 60 ))
        _dotcom_note "${left} of ${reply[2]} minutes left${reply[3]:+ on ${reply[3]}}. Stop early: dotcom focus stop"
        return
      fi
      set -- 25
      ;;
  esac

  local -i mins
  local label
  if [[ $1 == <1-600> ]]; then
    mins=$1
    shift
  elif [[ $1 =~ '^[0-9.]+$' ]]; then
    _dotcom_fail "minutes are a whole number from 1 to 600, like: dotcom focus 25 docs"
    return 1
  else
    mins=25
  fi
  label="$*"
  label=${label//$'\t'/ }

  _dotcom_focus_clear
  [[ -d ${_dotcom_focus_file:h} ]] || command mkdir -p ${_dotcom_focus_file:h} 2>/dev/null
  local -i end=$(( EPOCHSECONDS + mins * 60 ))
  local id="$$.$EPOCHREALTIME"
  print -r -- "$end"$'\t'"$mins"$'\t'"$label"$'\t'"$id" >| $_dotcom_focus_file
  # the notifier: sleeps in the background, then taps you on the shoulder,
  # unless this timer was stopped or replaced meanwhile
  (
    # wakes every 30 seconds to check it's still wanted: a stopped or
    # replaced timer goes away within half a minute, not at its end
    while (( EPOCHSECONDS < end )); do
      command sleep $(( end - EPOCHSECONDS < 30 ? end - EPOCHSECONDS : 30 ))
      _dotcom_focus_read && [[ ${reply[4]} == $id ]] || exit 0
    done
    _dotcom_notify "Time for a break" "${mins} minutes of focus${label:+ on $label} done."
    _dotcom_play done
  ) &>/dev/null &!
  local until
  strftime -s until '%l:%M%p' $end
  _dotcom_ok "${label:+$label: }focus for $mins minutes, until ${(L)${until## }}. Do not disturb."
}

_dotcom_mod_focus_complete() {
  if (( CURRENT == 3 )); then
    local -a picks=(
      '25:a classic pomodoro'
      '50:a long stretch'
      '90:deep work, phone in another room'
      'stop:stop the timer early'
    )
    _describe -t focus 'minutes of focus' picks
    compadd -x 'any whole number of minutes, then what it is for: 25 docs'
  elif [[ $words[3] == <-> ]]; then
    compadd -x 'what it is for (optional), like: docs'
  fi
}

# switched off with a timer running: the timer stops too
_dotcom_mod_focus_toggle() {
  [[ $1 == off ]] && _dotcom_focus_read || return 0
  _dotcom_focus_clear
  _dotcom_note "your focus timer stopped too. (Just stopping it, next time: dotcom focus stop)"
}
