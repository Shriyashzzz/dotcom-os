# A screensaver for your terminal: after a few idle minutes at the prompt,
# stars fly toward you. Any key brings everything back as it was.
#
#   DOTCOM_SCREENSAVER=10    minutes before it starts (default 10)
#   DOTCOM_SCREENSAVER=off   never
#
# It uses zsh's TMOUT: when TMOUT seconds pass at the prompt, zsh calls
# TRAPALRM. If you already use TMOUT or TRAPALRM, the screensaver stays out
# of the way.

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

_dotcom_screensaver() {
  emulate -L zsh
  setopt no_prompt_subst
  zmodload zsh/mathfunc 2>/dev/null

  local -A c=("${(@kv)_dotcom_color}")
  local -i rows=${LINES:-24} cols=${COLUMNS:-80} n=45 i sx sy
  local -F cx=$(( cols / 2.0 )) cy=$(( rows / 2.0 ))
  local -a x y z oldx oldy
  local frame key star color

  _dotcom_new_star() {
    x[$1]=$(( (RANDOM / 32767.0) * 2 - 1 ))
    y[$1]=$(( (RANDOM / 32767.0) * 2 - 1 ))
    z[$1]=${2:-1.0}
  }
  for (( i = 1; i <= n; i++ )); do
    _dotcom_new_star $i $(( 0.1 + (RANDOM / 32767.0) * 0.9 ))
    oldx[i]=0 oldy[i]=0
  done

  local caption="dotcom.os ✦ press any key"
  local -i capx=$(( (cols - ${(m)#caption}) / 2 + 1 ))

  # the alternate screen keeps your scrollback exactly as it was
  print -n -- "\e[?1049h\e[?25l\e[2J"
  {
    while true; do
      frame=''
      for (( i = 1; i <= n; i++ )); do
        # rub out where the star was
        (( oldx[i] > 0 )) && frame+="\e[${oldy[i]};${oldx[i]}H "

        z[i]=$(( z[i] - 0.018 ))
        sx=$(( int(cx + x[i] / z[i] * cx) ))
        sy=$(( int(cy + y[i] / z[i] * cy) ))
        if (( z[i] <= 0.02 || sx < 1 || sx > cols || sy < 1 || sy >= rows )); then
          _dotcom_new_star $i
          oldx[i]=0
          continue
        fi

        # nearer stars are brighter and bigger
        if (( z[i] > 0.66 )); then
          star='.' color=${c[dim]}
        elif (( z[i] > 0.33 )); then
          star='+' color=${c[fg]}
        else
          star='✦' color=${c[text]}
        fi
        frame+="\e[${sy};${sx}H%F{$color}$star%f"
        oldx[i]=$sx oldy[i]=$sy
      done
      frame+="\e[${rows};${capx}H%F{${c[dim]}}$caption%f"
      print -nP -- "$frame"

      # wait a frame; a key press ends it
      read -s -k -t 0.06 key && break
    done
  } always {
    print -n -- "\e[?25h\e[?1049l"
    unfunction _dotcom_new_star
  }
}

_dotcom_setup_screensaver
