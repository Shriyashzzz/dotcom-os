# Screensaver: tank. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(tank)
_dotcom_screensaver_desc[tank]='a startup aquarium, with a market crash'

# ---------------------------------------------------------------------------
# tank: a startup aquarium, with a market crash
# ---------------------------------------------------------------------------

typeset -ga _dotcom_ss_tickers=(
  SOCKS NAPKIN SYNRGY BEANBAG ZEROREV MOON PIVOT BURN EYEBALL VAPOR
  PORTAL CLICKS PETFOOD WEBVAN0 MASCOT PIZZA SHIPPING EGROCER
)

# one fish: row, x, direction, speed, ticker
_dotcom_ss_fish_new() {
  sy[$1]=$(( 3 + RANDOM % (rows - 8) ))
  sv[$1]=$(( RANDOM % 2 ? 1 : -1 ))
  fv[$1]=$(( 0.25 + (RANDOM % 70) / 100.0 ))
  sn[$1]=${_dotcom_ss_tickers[RANDOM % ${#_dotcom_ss_tickers} + 1]}
  sw[$1]=0
  if (( sv[$1] > 0 )); then
    fx[$1]=$(( -(12 + RANDOM % 30) ))
  else
    fx[$1]=$(( cols + RANDOM % 30 ))
  fi
  ox[$1]=0
  fz[$1]=0
}

_dotcom_ss_fish_shape() {   # $1 = fish index → REPLY
  local name=${sn[$1]} eye='°'
  (( sw[$1] )) && eye='x'
  if (( sv[$1] > 0 )); then
    REPLY="><((${name})${eye}>"
  else
    REPLY="<${eye}(${name}))><"
  fi
}

_dotcom_ss_tank_init() {
  local -i i n=$(( (rows - 6) / 2 ))
  (( n > 8 )) && n=8
  (( n < 3 )) && n=3
  st=(n $n crash $(( 250 + RANDOM % 200 )) phase open msg 0)
  for (( i = 1; i <= n; i++ )); do _dotcom_ss_fish_new $i; done
  for (( i = 1; i <= 6; i++ )); do bx[i]=0 by[i]=0; done
}

_dotcom_ss_tank_frame() {
  local -i i n=${st[n]} x alive=0 sand=$(( rows - 1 ))
  local shape tint
  local -a tints=(${c[user]} ${c[dir]} ${c[branch]} ${c[spark]} ${c[arrow]} ${c[text]})

  # seaweed sways
  local weed=')' weed2='('
  (( (tick / 15) % 2 )) && { weed='('; weed2=')'; }
  for (( x = 4; x < cols; x += 11 )); do
    _dotcom_ss_put $(( sand - 1 )) $x ${c[branch]} $weed
    _dotcom_ss_put $sand $x ${c[branch]} $weed2
  done

  # fish
  for (( i = 1; i <= n; i++ )); do
    (( sw[i] == 2 )) && continue
    if (( fz[i] )); then
      _dotcom_ss_clip "${(l:${fz[i]}:: :)}" ${ox[i]}
      [[ -n $REPLY ]] && _dotcom_ss_blank ${oy[i]} $REPLY2 ${#REPLY}
      fz[i]=0
    fi
    _dotcom_ss_fish_shape $i
    shape=$REPLY

    if (( sw[i] == 0 )); then
      alive+=1
      fx[i]=$(( fx[i] + sv[i] * fv[i] ))
      if (( (sv[i] > 0 && fx[i] > cols + 2) || (sv[i] < 0 && fx[i] < -${#shape} - 2) )); then
        _dotcom_ss_fish_new $i
        continue
      fi
      # now and then, a bubble
      if (( RANDOM % 40 == 0 )); then
        local -i b=$(( RANDOM % 6 + 1 ))
        (( by[b] == 0 )) && { bx[b]=$(( int(fx[i]) + (sv[i] > 0 ? ${#shape} : -1) )); by[b]=${sy[i]}; }
      fi
    else
      # belly up: float to the surface
      (( tick % 4 == 0 )) && sy[i]=$(( sy[i] - 1 ))
      if (( sy[i] < 2 )); then
        sw[i]=2
        continue
      fi
    fi

    x=$(( int(fx[i]) ))
    _dotcom_ss_clip "$shape" $x
    if [[ -n $REPLY ]]; then
      tint=${tints[$(( i % ${#tints} + 1 ))]}
      (( sw[i] )) && tint=${c[dim]}
      _dotcom_ss_put ${sy[i]} $REPLY2 $tint "$REPLY"
    fi
    ox[i]=$x oy[i]=${sy[i]} fz[i]=${#shape}
  done

  # bubbles rise
  for (( i = 1; i <= 6; i++ )); do
    (( by[i] == 0 )) && continue
    _dotcom_ss_blank ${by[i]} ${bx[i]} 1
    (( tick % 3 == 0 )) && by[i]=$(( by[i] - 1 ))
    if (( by[i] < 2 || bx[i] < 1 || bx[i] > cols )); then
      by[i]=0
    else
      _dotcom_ss_put ${by[i]} ${bx[i]} ${c[fg]} 'o'
    fi
  done

  # the market
  local headline=''
  case ${st[phase]} in
    open)
      st[crash]=$(( st[crash] - 1 ))
      if (( st[crash] <= 0 )); then
        st[phase]=crash
        for (( i = 1; i <= n; i++ )); do (( sw[i] == 0 )) && sw[i]=1; done
      fi
      ;;
    crash)
      headline="MARKET CRASH: every startup is belly up"
      tint=${c[error]}
      if (( alive == 0 )); then
        local -i gone=1
        for (( i = 1; i <= n; i++ )); do (( sw[i] != 2 )) && gone=0; done
        if (( gone )); then
          st[phase]=ipo st[msg]=60
          for (( i = 1; i <= n; i++ )); do _dotcom_ss_fish_new $i; done
        fi
      fi
      ;;
    ipo)
      headline="NEW IPOs! a fresh batch of startups swims in"
      tint=${c[branch]}
      st[msg]=$(( st[msg] - 1 ))
      if (( st[msg] <= 0 )); then
        st[phase]=open st[crash]=$(( 250 + RANDOM % 200 ))
      fi
      ;;
  esac
  frame+="\e[1;1H\e[2K"
  [[ -n $headline ]] && _dotcom_ss_center 1 $tint "$headline"
  _dotcom_ss_caption "STARTUP AQUARIUM · market ${st[phase]} · press any key"
}
