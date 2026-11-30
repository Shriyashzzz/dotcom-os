# Screensaver: bounce. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(bounce)
_dotcom_screensaver_desc[bounce]='the logo bounces; every corner adds a billion'

# ---------------------------------------------------------------------------
# bounce: the logo bounces around; every corner adds a billion
# ---------------------------------------------------------------------------

_dotcom_ss_bounce_init() {
  st=(
    x $(( RANDOM % (cols - 14) + 1 ))
    y $(( RANDOM % (rows - 5) + 1 ))
    vx 2 vy 1 ci 1 corners 0 flash 0 ox 0 oy 0
  )
}

_dotcom_ss_bounce_frame() {
  local -a box=("╭───────────╮" "│ dotcom.os │" "╰───────────╯")
  local -a tints=(${c[user]} ${c[dir]} ${c[branch]} ${c[spark]} ${c[error]} ${c[text]})
  local -i w=13 h=3 i hitx=0 hity=0
  local -i x=${st[x]} y=${st[y]}
  local -i maxx=$(( cols - w + 1 )) maxy=$(( rows - h - 1 ))

  # rub out the box where it was
  if (( st[ox] )); then
    for (( i = 0; i < h; i++ )); do
      _dotcom_ss_blank $(( st[oy] + i )) ${st[ox]} $w
    done
  fi

  x+=${st[vx]}
  y+=${st[vy]}
  if (( x <= 1 )); then
    x=1; st[vx]=2; hitx=1
  elif (( x >= maxx )); then
    x=maxx; st[vx]=-2; hitx=1
  fi
  if (( y <= 1 )); then
    y=1; st[vy]=1; hity=1
  elif (( y >= maxy )); then
    y=maxy; st[vy]=-1; hity=1
  fi

  (( hitx || hity )) && st[ci]=$(( st[ci] % ${#tints} + 1 ))

  # a corner, or near enough to count
  if (( (hitx && (y <= 2 || y >= maxy - 1)) || (hity && (x <= 3 || x >= maxx - 2)) )); then
    if (( st[flash] == 0 )); then
      st[corners]=$(( st[corners] + 1 ))
      st[flash]=45
    fi
  fi

  local msg="CORNER!  valuation +\$1,000,000,000"
  local -i mrow=$(( rows / 2 )) mcol=$(( (cols - ${#msg}) / 2 + 1 ))
  if (( st[flash] > 0 )); then
    local tint=${c[spark]}
    (( (st[flash] / 8) % 2 )) && tint=${c[text]}
    _dotcom_ss_put $mrow $mcol $tint "$msg"
    st[flash]=$(( st[flash] - 1 ))
    (( st[flash] == 0 )) && _dotcom_ss_blank $mrow $mcol ${#msg}
  fi

  for (( i = 1; i <= h; i++ )); do
    _dotcom_ss_put $(( y + i - 1 )) $x ${tints[st[ci]]} "${box[i]}"
  done
  st[x]=$x st[y]=$y st[ox]=$x st[oy]=$y

  local worth='$0'
  if (( st[corners] )); then
    _dotcom_ss_commas ${st[corners]}
    worth="\$$REPLY,000,000,000"
  fi
  _dotcom_ss_caption "corners hit: ${st[corners]} · valuation added: $worth · press any key"
}
