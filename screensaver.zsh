# Screensavers for your terminal: after a few idle minutes at an empty
# prompt, one of these takes over the window. Any key brings everything
# back exactly as it was.
#
#   stars    fly through a starfield
#   bounce   the logo bounces; every corner adds a billion
#   burn     watch the money burn
#   rain     it's raining dot-com
#   tank     a startup aquarium, with a market crash
#   popups   pop-up ads until the computer gives up
#   y2k      midnight, December 31, 1999, forever
#   modem    a 56k modem that never quite finishes
#
#   DOTCOM_SCREENSAVER=10             minutes before it starts (default 10)
#   DOTCOM_SCREENSAVER=off            never
#   DOTCOM_SCREENSAVER_STYLE=random   which one (default: a random one each time)
#
# It uses zsh's TMOUT: when TMOUT seconds pass at the prompt, zsh calls
# TRAPALRM. If you already use TMOUT or TRAPALRM, the screensaver stays out
# of the way.

typeset -ga _dotcom_screensavers=(stars bounce burn rain tank popups y2k modem)
typeset -gA _dotcom_screensaver_desc=(
  stars  'fly through a starfield'
  bounce 'the logo bounces; every corner adds a billion'
  burn   'watch the money burn'
  rain   "it's raining dot-com"
  tank   'a startup aquarium, with a market crash'
  popups 'pop-up ads until the computer gives up'
  y2k    'midnight, December 31, 1999, forever'
  modem  'a 56k modem that never quite finishes'
)

# ---------------------------------------------------------------------------
# Hooking into zsh
# ---------------------------------------------------------------------------

_dotcom_setup_screensaver() {
  local mins=${DOTCOM_SCREENSAVER:-10}

  if [[ $mins == (off|0) ]]; then
    if [[ -n $_dotcom_owns_tmout ]]; then
      unset TMOUT _dotcom_owns_tmout
      unfunction TRAPALRM 2>/dev/null
    fi
    return
  fi
  [[ $mins == <-> ]] || mins=10

  if [[ -z $_dotcom_owns_tmout ]] && { [[ -n $TMOUT ]] || (( $+functions[TRAPALRM] )); }; then
    return
  fi

  typeset -g _dotcom_owns_tmout=1
  # TRAPALRM first: TMOUT without it would close the shell instead
  TRAPALRM() { _dotcom_screensaver_from_prompt }
  typeset -g TMOUT=$(( mins * 60 ))
}

_dotcom_screensaver_from_prompt() {
  # only while you're sitting at the prompt
  zle || return 0
  zle _dotcom_screensaver_widget
}

# Runs as a line-editor widget, because only widgets can see what's typed.
# zsh counts idle time from when the prompt appeared, not from your last
# key, so a half-typed line means you're busy: leave it alone.
_dotcom_screensaver_widget() {
  [[ -z $BUFFER ]] || return 0
  _dotcom_screensaver
  zle .reset-prompt
}
zle -N _dotcom_screensaver_widget

# ---------------------------------------------------------------------------
# The runner: alternate screen, one style, frames until a key
# ---------------------------------------------------------------------------

# $1 = style name, or empty for DOTCOM_SCREENSAVER_STYLE (random by default).
# DOTCOM_SS_FRAMES=n stops after n frames (used by the tests and demos).
_dotcom_screensaver() {
  emulate -L zsh
  setopt no_prompt_subst
  zmodload zsh/mathfunc 2>/dev/null

  local style=${1:-${DOTCOM_SCREENSAVER_STYLE:-random}}
  if (( ! ${_dotcom_screensavers[(Ie)$style]} )); then
    style=${_dotcom_screensavers[RANDOM % ${#_dotcom_screensavers} + 1]}
  fi

  local -A c=("${(@kv)_dotcom_color}")
  local -i rows=${LINES:-24} cols=${COLUMNS:-80} tick=0
  local -i max_frames=${DOTCOM_SS_FRAMES:-0}
  local frame key
  local -F delay=0.06

  # scratch state the styles share; each style uses what it needs
  local -a fx fy fz fv sx sy sv sw sn ox oy bx by grid
  local -A st

  print -n -- "\e[?1049h\e[?25l\e[2J"
  {
    _dotcom_ss_${style}_init
    while true; do
      frame=''
      _dotcom_ss_${style}_frame
      print -nP -- "$frame"
      (( tick++ ))
      (( max_frames && tick >= max_frames )) && break
      if [[ -t 0 ]]; then
        read -s -k -t $delay key && break
      else
        _dotcom_nap $(( int(delay * 100) ))
      fi
    done
  } always {
    print -n -- "\e[0m\e[?25h\e[?1049l"
  }
}

# ── drawing helpers (they write into the runner's $frame) ─────────────────

# text at row $1, column $2, in color $3
_dotcom_ss_put() {
  frame+="\e[${1};${2}H%F{${3}}${4//\%/%%}%f"
}

# text on a background: row, column, foreground, background, text
_dotcom_ss_putbg() {
  frame+="\e[${1};${2}H%K{${4}}%F{${3}}${5//\%/%%}%f%k"
}

# rub out $3 cells at row $1, column $2
_dotcom_ss_blank() {
  frame+="\e[${1};${2}H${(l:$3:: :)}"
}

# centered text on row $1
_dotcom_ss_center() {
  local -i x=$(( (cols - ${(m)#3}) / 2 + 1 ))
  (( x < 1 )) && x=1
  _dotcom_ss_put $1 $x $2 "$3"
}

_dotcom_ss_caption() {
  _dotcom_ss_center $rows ${c[dim]} "$1"
}

# 1234567 → 1,234,567 in $REPLY
_dotcom_ss_commas() {
  local n=$1 out=''
  while (( ${#n} > 3 )); do
    out=",${n[-3,-1]}$out"
    n=${n[1,-4]}
  done
  REPLY="$n$out"
}

# A string clipped to the screen when it starts at column $2 (may be < 1).
# Sets REPLY (the visible part) and REPLY2 (its start column).
_dotcom_ss_clip() {
  local s=$1
  local -i x=$2
  if (( x < 1 )); then
    s=${s[$(( 2 - x )),-1]}
    x=1
  fi
  (( x + ${#s} - 1 > cols )) && s=${s[1,$(( cols - x + 1 ))]}
  REPLY=$s
  typeset -g REPLY2=$x
}

# ---------------------------------------------------------------------------
# stars: fly through a starfield
# ---------------------------------------------------------------------------

_dotcom_ss_star_new() {
  fx[$1]=$(( (RANDOM / 32767.0) * 2 - 1 ))
  fy[$1]=$(( (RANDOM / 32767.0) * 2 - 1 ))
  fz[$1]=${2:-1.0}
}

_dotcom_ss_stars_init() {
  local -i i
  for (( i = 1; i <= 45; i++ )); do
    _dotcom_ss_star_new $i $(( 0.1 + (RANDOM / 32767.0) * 0.9 ))
    sx[i]=0 sy[i]=0
  done
}

_dotcom_ss_stars_frame() {
  local -F cx=$(( cols / 2.0 )) cy=$(( rows / 2.0 ))
  local -i i px py
  local star color

  for (( i = 1; i <= 45; i++ )); do
    (( sx[i] > 0 )) && frame+="\e[${sy[i]};${sx[i]}H "
    fz[i]=$(( fz[i] - 0.018 ))
    px=$(( int(cx + fx[i] / fz[i] * cx) ))
    py=$(( int(cy + fy[i] / fz[i] * cy) ))
    if (( fz[i] <= 0.02 || px < 1 || px > cols || py < 1 || py >= rows )); then
      _dotcom_ss_star_new $i
      sx[i]=0
      continue
    fi
    # nearer stars are brighter and bigger
    if (( fz[i] > 0.66 )); then
      star='.' color=${c[dim]}
    elif (( fz[i] > 0.33 )); then
      star='+' color=${c[fg]}
    else
      star='✦' color=${c[text]}
    fi
    _dotcom_ss_put $py $px $color $star
    sx[i]=$px sy[i]=$py
  done
  _dotcom_ss_caption "dotcom.os ✦ press any key"
}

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

# ---------------------------------------------------------------------------
# burn: money falls into an ASCII fire
# ---------------------------------------------------------------------------

_dotcom_ss_bill_new() {
  sx[$1]=$(( RANDOM % (cols - 4) + 1 ))
  fy[$1]=$(( -(RANDOM % 12) ))
  sy[$1]=0
}

_dotcom_ss_burn_init() {
  local -i H=$(( rows / 3 < 8 ? 8 : rows / 3 )) n i
  st=(W $cols H $H burned 0 max $(( H * 3 )))
  n=$(( cols * H ))
  grid=()
  for (( i = 1; i <= n; i++ )); do grid[i]=0; done
  # the bottom row burns at full heat forever
  for (( i = n - cols + 1; i <= n; i++ )); do grid[i]=${st[max]}; done
  for (( i = 1; i <= 7; i++ )); do _dotcom_ss_bill_new $i; done
}

_dotcom_ss_burn_frame() {
  local -i W=${st[W]} H=${st[H]} max=${st[max]}
  local -i n=$(( W * H )) top=$(( rows - H )) src dst rnd v r col i q
  # flame colors, coolest to hottest
  local -a heat_color=('#3a1212' '#8b1a1a' '#d9480f' '#f76707' '#fcc419' '#fff3bf')
  local heat_chars=' .:-*#█'

  # each cell takes its heat from the one below, drifting and cooling
  for (( src = W + 1; src <= n; src++ )); do
    rnd=$(( RANDOM & 3 ))
    dst=$(( src - W - rnd + 1 ))
    (( dst < 1 )) && dst=1
    v=$(( grid[src] - (RANDOM % 7) ))
    (( v < 0 )) && v=0
    grid[dst]=$v
  done

  # draw the fire, one row at a time, grouping runs of one color
  local line run_color cell_color ch
  for (( r = 1; r < H; r++ )); do
    line="\e[$(( top + r - 1 ));1H"
    run_color=''
    for (( col = 1; col <= W; col++ )); do
      v=${grid[$(( (r - 1) * W + col ))]}
      q=$(( v * 6 / max ))
      (( q > 6 )) && q=6
      ch=${heat_chars[q + 1]}
      if (( q == 0 )); then
        cell_color=''
      else
        cell_color=${heat_color[q]}
      fi
      if [[ $cell_color != $run_color ]]; then
        [[ -n $run_color ]] && line+='%f'
        [[ -n $cell_color ]] && line+="%F{$cell_color}"
        run_color=$cell_color
      fi
      line+=$ch
    done
    [[ -n $run_color ]] && line+='%f'
    frame+=$line
  done

  # the money
  for (( i = 1; i <= 7; i++ )); do
    (( sy[i] > 0 )) && _dotcom_ss_blank ${sy[i]} ${sx[i]} 3
    fy[i]=$(( fy[i] + 0.5 ))
    r=$(( int(fy[i]) ))
    if (( r >= top )); then
      st[burned]=$(( st[burned] + (RANDOM % 900 + 100) * 10000 ))
      _dotcom_ss_bill_new $i
      continue
    fi
    if (( r >= 3 )); then
      _dotcom_ss_put $r ${sx[i]} ${c[branch]} '[$]'
      sy[i]=$r
    else
      sy[i]=0
    fi
  done

  _dotcom_ss_commas ${st[burned]}
  _dotcom_ss_center 1 ${c[text]} "BURN RATE ████▌   burned so far: \$$REPLY"
  _dotcom_ss_caption "money goes in, nothing comes out · press any key"
}

# ---------------------------------------------------------------------------
# rain: it's raining dot-com
# ---------------------------------------------------------------------------

typeset -ga _dotcom_ss_words=(
  IPO '$$$' .COM SYNERGY 0110 B2B EYEBALLS BURN MOON PIVOT 56K
  E-COMMERCE VAPORWARE PORTAL STICKY CLICKS DISRUPT WEB2000
)

_dotcom_ss_rain_init() {
  local -i k n=$(( cols / 2 ))
  for (( k = 1; k <= n; k++ )); do
    sy[k]=$(( -(RANDOM % rows) ))
    sv[k]=$(( rows / 4 + RANDOM % (rows / 3 + 1) ))
    sn[k]=$(( RANDOM % ${#_dotcom_ss_words} + 1 ))
    sw[k]=$(( RANDOM % 3 == 0 ? 2 : 1 ))
  done
}

_dotcom_ss_rain_frame() {
  local -i k n=$(( cols / 2 )) col h t bottom=$(( rows - 1 ))
  local word

  for (( k = 1; k <= n; k++ )); do
    (( tick % sw[k] )) && continue
    col=$(( 2 * k - 1 ))
    h=$(( sy[k] + 1 ))
    sy[k]=$h
    word=${_dotcom_ss_words[sn[k]]}

    # the old head cools to green, the new head glows
    if (( h - 1 >= 1 && h - 1 <= bottom )); then
      _dotcom_ss_put $(( h - 1 )) $col ${c[branch]} "${word[$(( (h - 2) % ${#word} + 1 ))]}"
    fi
    if (( h >= 1 && h <= bottom )); then
      _dotcom_ss_put $h $col ${c[text]} "${word[$(( (h - 1) % ${#word} + 1 ))]}"
    fi
    t=$(( h - sv[k] ))
    (( t >= 1 && t <= bottom )) && _dotcom_ss_blank $t $col 1

    if (( t > bottom )); then
      sy[k]=$(( -(RANDOM % (rows / 2 + 1)) ))
      sn[k]=$(( RANDOM % ${#_dotcom_ss_words} + 1 ))
      sv[k]=$(( rows / 4 + RANDOM % (rows / 3 + 1) ))
    fi
  done
  _dotcom_ss_caption " it's raining dot-com · press any key "
}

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

# ---------------------------------------------------------------------------
# popups: pop-up ads until the computer gives up
# ---------------------------------------------------------------------------

typeset -ga _dotcom_ss_popups=(
  'Congratulations!|You are visitor #1,000,000!|[ Claim prize ]'
  'Warning|Your computer is running SLOW.|[ Speed it up ] [ Also speed it up ]'
  'Hot IPOs in your area|3 startups near you want your money.|[ Invest ] [ Invest more ]'
  'Pre-approved!|You qualify for a $400M valuation.|[ Accept ]'
  'Error 404|Profit not found.|[ OK ] [ Pivot ]'
  'Download|trailer.mpg: 3% done, 6 hours left.|[ Cancel ]'
  'Install toolbar?|Get 14 toolbars for faster browsing!|[ Yes ] [ Also yes ]'
  'Y2K update|Restart now to survive the millennium?|[ Restart ] [ Panic ]'
  'Are you sure?|Do you really want to quit?|[ OK ] [ Cancel ] [ Maybe ]'
  'New message|Synergy Weekly, issue #4,812.|[ Read ] [ Read later ]'
  'Free screensaver!|You are looking at it right now.|[ Wow ]'
  'Low disk space|Only 3 MB left on drive C:.|[ Delete everything ]'
  'Security alert|Your password is "password".|[ Change it ] [ Keep it ]'
  'Survey|Rate this pop-up from 1 to 10.|[ 10 ] [ 10 ] [ 10 ]'
  'Click here!|Clicking here does nothing. Click anyway.|[ Click ]'
  'Business plan|Step 3 is still "???".|[ Ship it ]'
  'Stock options|Your 40,000 options are worth $0.00.|[ Frame them ]'
  'Burn rate alert|You spent $2M on a launch party.|[ Worth it ]'
)

_dotcom_ss_popups_init() {
  st=(count 0 phase add timer 0)
}

# draws one pop-up: title, message, buttons at row $1 col $2, width $3
_dotcom_ss_popup_draw() {
  local -i y=$1 x=$2 w=$3
  local title=$4 msg=$5 buttons=$6
  local bar=' ' gray='#c0c0c0' blue='#1673d1' ink='#000000' white='#ffffff'
  local head=" ${title}"
  head+="${(l:$(( w - ${#head} - 4 )):: :)}[x] "
  _dotcom_ss_putbg $y $x $white $blue "$head"
  _dotcom_ss_putbg $(( y + 1 )) $x $ink $gray "${(r:$w:: :)bar}"
  _dotcom_ss_putbg $(( y + 2 )) $x $ink $gray "${(r:$w:: :)${:-  $msg}}"
  _dotcom_ss_putbg $(( y + 3 )) $x $ink $gray "${(r:$w:: :)bar}"
  local -i pad=$(( (w - ${#buttons}) / 2 ))
  _dotcom_ss_putbg $(( y + 4 )) $x $ink $gray "${(r:$w:: :)${(l:$(( pad + ${#buttons} )):: :)buttons}}"
  _dotcom_ss_putbg $(( y + 5 )) $x $ink $gray "${(r:$w:: :)bar}"
}

_dotcom_ss_popups_frame() {
  st[timer]=$(( st[timer] + 1 ))

  if [[ ${st[phase]} == add ]]; then
    if (( st[timer] % 10 == 1 )); then
      local -a parts=("${(@s:|:)_dotcom_ss_popups[RANDOM % ${#_dotcom_ss_popups} + 1]}")
      local -i w=$(( ${#parts[2]} + 6 ))
      (( ${#parts[3]} + 6 > w )) && w=$(( ${#parts[3]} + 6 ))
      (( ${#parts[1]} + 10 > w )) && w=$(( ${#parts[1]} + 10 ))
      (( w > cols )) && w=$cols
      local -i x=$(( RANDOM % (cols - w + 1) + 1 )) y=$(( RANDOM % (rows - 7) + 1 ))
      _dotcom_ss_popup_draw $y $x $w "${parts[@]}"
      st[count]=$(( st[count] + 1 ))
      if (( st[count] >= 24 )); then
        st[phase]=oom st[timer]=0
        local -i bw=52
        (( bw > cols )) && bw=$cols
        _dotcom_ss_popup_draw $(( rows / 2 - 3 )) $(( (cols - bw) / 2 + 1 )) $bw \
          'System error' 'Out of memory: too many pop-ups.' '[ Close all windows ]'
      fi
    fi
  elif (( st[timer] > 45 )); then
    frame+="\e[2J"
    st=(count 0 phase add timer 0)
  fi
  _dotcom_ss_putbg $rows 1 ${c[text]} ${c[bg]} "${(r:$cols:: :)${:- pop-ups: ${st[count]} · press any key}}"
}

# ---------------------------------------------------------------------------
# y2k: midnight, December 31, 1999, forever
# ---------------------------------------------------------------------------

# 5×7 pixel digits, drawn four text rows tall with half blocks
typeset -gA _dotcom_ss_digits_px=(
  0 '.###. #...# #..## #.#.# ##..# #...# .###.'
  1 '..#.. .##.. ..#.. ..#.. ..#.. ..#.. .###.'
  2 '.###. #...# ....# ...#. ..#.. .#... #####'
  3 '####. ....# ....# .###. ....# ....# ####.'
  4 '...#. ..##. .#.#. #..#. ##### ...#. ...#.'
  5 '##### #.... ####. ....# ....# #...# .###.'
  6 '..##. .#... #.... ####. #...# #...# .###.'
  7 '##### ....# ...#. ..#.. .#... .#... .#...'
  8 '.###. #...# #...# .###. #...# #...# .###.'
  9 '.###. #...# #...# .#### ....# ...#. .##..'
  : '. # . . . # .'
)
typeset -gA _dotcom_ss_digits

# turns the pixel rows into four text rows per glyph, once
_dotcom_ss_build_digits() {
  (( ${#_dotcom_ss_digits} )) && return
  local g row top bot out
  local -a px
  local -i r i
  for g in ${(k)_dotcom_ss_digits_px}; do
    px=(${=_dotcom_ss_digits_px[$g]} ${(l:${#${${=_dotcom_ss_digits_px[$g]}[1]}}::.:)})
    for (( r = 0; r < 4; r++ )); do
      top=${px[2 * r + 1]} bot=${px[2 * r + 2]} out=''
      for (( i = 1; i <= ${#top}; i++ )); do
        if [[ ${top[i]} == '#' && ${bot[i]} == '#' ]]; then out+='█'
        elif [[ ${top[i]} == '#' ]]; then out+='▀'
        elif [[ ${bot[i]} == '#' ]]; then out+='▄'
        else out+=' '
        fi
      done
      _dotcom_ss_digits[$g,$r]=$out
    done
  done
}

# a big clock for "HH:MM:SS" at row $1, color $3, centered
_dotcom_ss_big_clock() {
  local time=$2 line ch
  local -i r i y=$1 width
  for (( r = 0; r < 4; r++ )); do
    line=''
    for (( i = 1; i <= ${#time}; i++ )); do
      ch=${time[i]}
      line+="${_dotcom_ss_digits[$ch,$r]}  "
    done
    _dotcom_ss_center $(( y + r )) $3 "$line"
  done
}

_dotcom_ss_y2k_init() {
  _dotcom_ss_build_digits
  st=(sec 50 phase count sub 0 t 0)
  delay=0.1
}

_dotcom_ss_y2k_frame() {
  local -i y0=$(( rows / 2 - 4 )) i
  local glitch='01#%&?!@$*<>/\\'
  st[sub]=$(( st[sub] + 1 ))

  case ${st[phase]} in
    count)
      if (( st[sub] % 10 == 0 )); then
        st[sec]=$(( st[sec] + 1 ))
        (( st[sec] == 60 )) && { st[phase]=rollover; st[t]=0; }
      fi
      if [[ ${st[phase]} == count ]]; then
        _dotcom_ss_big_clock $y0 "23:59:${st[sec]}" ${c[text]}
        _dotcom_ss_center $(( y0 + 5 )) ${c[fg]} "  December 31, 1999  "
        _dotcom_ss_center $(( y0 + 7 )) ${c[dim]} "the whole world is watching the clocks"
      fi
      ;;
    rollover)
      st[t]=$(( st[t] + 1 ))
      _dotcom_ss_big_clock $y0 "00:00:00" ${c[error]}
      _dotcom_ss_center $(( y0 + 5 )) ${c[error]} "  January 1, 1900  "
      _dotcom_ss_center $(( y0 + 7 )) ${c[error]} "          uh oh.          "
      (( st[t] > 18 )) && { st[phase]=glitch; st[t]=0; }
      ;;
    glitch)
      st[t]=$(( st[t] + 1 ))
      for (( i = 0; i < 25 + st[t] * 3; i++ )); do
        _dotcom_ss_put $(( RANDOM % (rows - 1) + 1 )) $(( RANDOM % cols + 1 )) \
          ${c[$(( RANDOM % 2 ? 1 : 0 )) == 1 ? error : dim]:-${c[error]}} "${glitch[RANDOM % ${#glitch} + 1]}"
      done
      (( st[t] > 30 )) && { st[phase]=fine; st[t]=0; frame+="\e[2J"; }
      ;;
    fine)
      st[t]=$(( st[t] + 1 ))
      _dotcom_ss_center $(( rows / 2 - 1 )) ${c[fg]} "Just kidding. The planes are flying and the ATMs work."
      _dotcom_ss_center $(( rows / 2 + 1 )) ${c[spark]} "✦ Happy new millennium! ✦"
      if (( st[t] > 40 )); then
        st=(sec 50 phase count sub 0 t 0)
        frame+="\e[2J"
      fi
      ;;
  esac
  _dotcom_ss_caption "y2k · press any key"
}

# ---------------------------------------------------------------------------
# modem: a 56k modem that never quite finishes
# ---------------------------------------------------------------------------

typeset -ga _dotcom_ss_dial_script=(
  'ATZ' 'OK' 'ATDT 555-0100' '(beep boop beep beep boop)' 'RING' 'RING'
  'CARRIER 2100' 'PROTOCOL: V.90' 'COMPRESSION: V.42bis' 'CONNECT 56000/ARQ/V90'
)

_dotcom_ss_modem_init() {
  st=(phase dial step 0 t 0 bytes 0 drop $(( 150 + RANDOM % 150 )))
  sn=()
  grid=()   # the waveform
  delay=0.08
}

_dotcom_ss_modem_log() {
  sn+=("$1")
  (( ${#sn} > 9 )) && sn=("${(@)sn[-9,-1]}")
}

_dotcom_ss_modem_frame() {
  local -i w=56 i
  local -i x0=$(( (cols - w) / 2 + 1 )) y0=$(( rows / 2 - 8 ))
  (( x0 < 1 )) && x0=1
  (( y0 < 1 )) && y0=1
  st[t]=$(( st[t] + 1 ))

  case ${st[phase]} in
    dial)
      if (( st[t] % 9 == 0 )); then
        st[step]=$(( st[step] + 1 ))
        _dotcom_ss_modem_log "${_dotcom_ss_dial_script[st[step]]}"
        if (( st[step] >= ${#_dotcom_ss_dial_script} )); then
          st[phase]=online st[t]=0 st[bytes]=0 st[drop]=$(( 150 + RANDOM % 150 ))
        fi
      fi
      ;;
    online)
      st[bytes]=$(( st[bytes] + 300 + RANDOM % 700 ))
      if (( st[t] >= st[drop] )); then
        _dotcom_ss_modem_log 'NO CARRIER'
        _dotcom_ss_modem_log '(someone picked up the phone)'
        st[phase]=hangup st[t]=0
      fi
      ;;
    hangup)
      if (( st[t] > 30 )); then
        _dotcom_ss_modem_log 'redialing...'
        st[phase]=dial st[step]=0 st[t]=0
      fi
      ;;
  esac

  # the lights
  local on=${c[branch]} off=${c[dim]} rd=$off sd=$off hs=$off cd=$off oh=$off
  case ${st[phase]} in
    online) hs=$on cd=$on oh=$on; (( RANDOM % 2 )) && rd=$on; (( RANDOM % 3 == 0 )) && sd=$on ;;
    dial)   oh=$on; (( RANDOM % 4 == 0 )) && sd=$on ;;
  esac
  local -a labels=(HS AA CD OH RD SD TR MR) leds=($hs $on $cd $oh $rd $sd $on $on)

  _dotcom_ss_put $y0 $x0 ${c[dim]} "╭${(l:$(( w - 2 ))::─:)}╮"
  _dotcom_ss_put $y0 $(( x0 + 3 )) ${c[text]} " 56K EXTERNAL MODEM "
  local labels_line='' leds_line=''
  for (( i = 1; i <= 8; i++ )); do
    labels_line+="  ${labels[i]}  "
  done
  _dotcom_ss_put $(( y0 + 1 )) $x0 ${c[dim]} "│${(r:$(( w - 2 )):: :)labels_line}│"
  frame+="\e[$(( y0 + 2 ));${x0}H%F{${c[dim]}}│%f"
  for (( i = 1; i <= 8; i++ )); do
    frame+="   %F{${leds[i]}}●%f  "
  done
  frame+="${(l:$(( w - 2 - 48 )):: :)}%F{${c[dim]}}│%f"

  # the waveform scrolls left
  local bars='▁▂▃▄▅▆▇█' wave=''
  local -i level
  case ${st[phase]} in
    online) level=$(( RANDOM % 8 + 1 )) ;;
    dial)   level=$(( RANDOM % 3 == 0 ? RANDOM % 8 + 1 : 1 )) ;;
    *)      level=1 ;;
  esac
  grid+=($level)
  (( ${#grid} > w - 4 )) && grid=("${(@)grid[-$(( w - 4 )),-1]}")
  for i in $grid; do wave+=${bars[i]}; done
  _dotcom_ss_put $(( y0 + 3 )) $x0 ${c[dim]} "│ "
  _dotcom_ss_put $(( y0 + 3 )) $(( x0 + 2 )) ${c[user]} "${(r:$(( w - 4 )):: :)wave}"
  _dotcom_ss_put $(( y0 + 3 )) $(( x0 + w - 2 )) ${c[dim]} " │"
  _dotcom_ss_put $(( y0 + 4 )) $x0 ${c[dim]} "╰${(l:$(( w - 2 ))::─:)}╯"

  # the log
  for (( i = 1; i <= 9; i++ )); do
    _dotcom_ss_put $(( y0 + 5 + i )) $x0 ${c[fg]} "${(r:$w:: :)sn[i]}"
  done

  # the download that never finishes
  local status_line=''
  if [[ ${st[phase]} == online ]]; then
    _dotcom_ss_commas ${st[bytes]}
    local -i pct=$(( st[bytes] / 400000 ))
    status_line="downloading trailer.mpg  $REPLY bytes  ${pct}%  about 6 hours left"
  fi
  _dotcom_ss_put $(( y0 + 16 )) $x0 ${c[branch]} "${(r:$w:: :)status_line}"
  _dotcom_ss_caption "56k · please don't pick up the phone · press any key"
}

_dotcom_setup_screensaver
