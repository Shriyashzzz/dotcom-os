# Screensaver: clock. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(clock)
_dotcom_screensaver_desc[clock]='just the time and date, drifting so nothing burns in'

# ---------------------------------------------------------------------------
# clock: a big digital clock and today's date. Once a minute it moves to a
# new spot, the way screensavers kept old monitors from burning in.
# ---------------------------------------------------------------------------

_dotcom_ss_clock_init() {
  _dotcom_ss_build_digits
  st=(minute '' x 0 y 0)
  delay=0.5
}

_dotcom_ss_clock_frame() {
  local time ampm date minute line ch
  strftime -s time '%l:%M:%S' $EPOCHSECONDS
  strftime -s ampm '%p' $EPOCHSECONDS
  strftime -s date '%A, %B %e, %Y' $EPOCHSECONDS
  strftime -s minute '%H%M' $EPOCHSECONDS
  time=${time## }
  date=${date//  / }

  # how wide the big digits are: 5 cells a digit, 1 a colon, 2 between
  local -i width=0 i r
  for (( i = 1; i <= ${#time}; i++ )); do
    width+=$(( ${#_dotcom_ss_digits[${time[i]},0]} + 2 ))
  done
  width+=$(( ${#ampm} ))

  # a new minute: a new spot, and a clean screen
  if [[ $minute != ${st[minute]} ]]; then
    st[minute]=$minute
    local -i room_x=$(( cols - width )) room_y=$(( rows - 9 ))
    (( room_x < 1 )) && room_x=1
    (( room_y < 1 )) && room_y=1
    st[x]=$(( RANDOM % room_x + 1 ))
    st[y]=$(( RANDOM % room_y + 1 ))
    frame+="\e[2J"
  fi

  for (( r = 0; r < 4; r++ )); do
    line=''
    for (( i = 1; i <= ${#time}; i++ )); do
      ch=${time[i]}
      line+="${_dotcom_ss_digits[$ch,$r]}  "
    done
    _dotcom_ss_put $(( st[y] + r )) ${st[x]} ${c[text]} "$line"
  done
  # am/pm sits by the last row of digits, like a bedside clock
  _dotcom_ss_put $(( st[y] + 3 )) $(( st[x] + width - ${#ampm} )) ${c[dir]} "${(L)ampm}"
  _dotcom_ss_put $(( st[y] + 5 )) ${st[x]} ${c[fg]} "$date"
  _dotcom_ss_caption "clock · press any key"
}
