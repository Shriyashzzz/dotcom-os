# Screensaver: clock. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(clock)
_dotcom_screensaver_desc[clock]='the time, big and centered: the one your boss approves of'

# ---------------------------------------------------------------------------
# clock: a big digital clock and today's date, centered. Once a minute it
# drifts a few cells, the way screensavers kept old monitors from burning in.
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

  # a new minute: a new spot near the middle, and a clean screen. The block
  # is the digits, a blank row and the date (6 rows); the caption owns the
  # last row. It drifts a few cells around the center, not across the screen.
  if [[ $minute != ${st[minute]} ]]; then
    st[minute]=$minute
    local -i block=$width
    (( ${#date} > block )) && block=${#date}
    local -i cx=$(( (cols - block) / 2 + 1 )) cy=$(( (rows - 1 - 6) / 2 + 1 ))
    local -i dx=$(( RANDOM % 7 - 3 )) dy=$(( RANDOM % 3 - 1 ))
    st[x]=$(( cx + dx ))
    st[y]=$(( cy + dy ))
    (( st[x] + block > cols + 1 )) && st[x]=$(( cols + 1 - block ))
    (( st[y] + 6 > rows )) && st[y]=$(( rows - 6 ))
    (( st[x] < 1 )) && st[x]=1
    (( st[y] < 1 )) && st[y]=1
    (( block > width )) && st[x]=$(( st[x] + (block - width) / 2 ))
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
  # the date sits centered under the digits
  local -i dcol=$(( st[x] + (width - ${#date}) / 2 ))
  (( dcol < 1 )) && dcol=1
  _dotcom_ss_put $(( st[y] + 5 )) $dcol ${c[fg]} "$date"
  _dotcom_ss_caption "clock · press any key"
}
