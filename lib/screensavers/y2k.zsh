# Screensaver: y2k. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(y2k)
_dotcom_screensaver_desc[y2k]='midnight, December 31, 1999, forever'

# ---------------------------------------------------------------------------
# y2k: midnight, December 31, 1999, forever
# ---------------------------------------------------------------------------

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
