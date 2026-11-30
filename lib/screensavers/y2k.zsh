# Screensaver: y2k. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(y2k)
_dotcom_screensaver_desc[y2k]='midnight, December 31, 1999, forever'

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
      # rub out the countdown's longer lines first, so nothing peeks out
      _dotcom_ss_blank $(( y0 + 5 )) 1 $cols
      _dotcom_ss_blank $(( y0 + 7 )) 1 $cols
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
