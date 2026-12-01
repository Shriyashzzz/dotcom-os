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

typeset -ga _dotcom_screensavers=()
typeset -gA _dotcom_screensaver_desc=()

# ---------------------------------------------------------------------------
# Hooking into zsh
# ---------------------------------------------------------------------------

_dotcom_setup_screensaver() {
  # The trap below has to outlive this function. emulate -L (in the loader
  # and in dotcom) turns local_traps on, which would throw it away, and
  # TMOUT without TRAPALRM closes the shell instead of starting a screensaver.
  setopt localoptions no_local_traps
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
  emulate -L zsh
  # only while you're sitting at the prompt
  zle || return 0
  zle _dotcom_screensaver_widget
}

# Runs as a line-editor widget, because only widgets can see what's typed.
# zsh counts idle time from when the prompt appeared, not from your last
# key, so a half-typed line means you're busy: leave it alone.
#
# It doesn't start over SSH (all those frames would go down the wire), and
# once it has run for 30 minutes it rests until you use that window again,
# so a forgotten tab doesn't keep a CPU core busy all night.
typeset -gi _dotcom_ss_rested=0
_dotcom_screensaver_widget() {
  emulate -L zsh
  [[ -z $BUFFER ]] || return 0
  [[ -n ${SSH_CONNECTION:-} ]] && return 0
  (( _dotcom_ss_rested )) && return 0
  _dotcom_ss_seconds=${DOTCOM_SCREENSAVER_MAX:-1800} _dotcom_screensaver
  (( _dotcom_ss_ran_out )) && _dotcom_ss_rested=1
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
  # started on its own, it stops after this many seconds
  local -i until=0
  (( ${_dotcom_ss_seconds:-0} > 0 )) && until=$(( EPOCHSECONDS + _dotcom_ss_seconds ))
  typeset -gi _dotcom_ss_ran_out=0
  local frame key
  local -F delay=0.06
  # Keys come from the terminal itself: when the screensaver starts on its
  # own it runs inside the line editor, where stdin isn't the terminal.
  local keys=''
  if [[ -t 0 ]]; then
    keys=stdin
  elif { : </dev/tty } 2>/dev/null; then
    keys=tty
  fi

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
      (( until && EPOCHSECONDS >= until )) && { _dotcom_ss_ran_out=1; break }
      if [[ $keys == stdin ]]; then
        read -s -k -t $delay key && break
      elif [[ $keys == tty ]]; then
        read -s -k -t $delay key </dev/tty && break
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

# ── big pixel digits (the y2k and clock screensavers) ─────────────────────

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

# Each screensaver is its own file in lib/screensavers/. To add one, copy a
# file there, rename it, and give it _dotcom_ss_<name>_init and _frame.
() {
  local saver
  for saver in $_dotcom_dir/lib/screensavers/*.zsh(N); do
    source $saver
  done
}

_dotcom_setup_screensaver
