# dotcom.os startup banner
#
# Plays a short dial-up intro, then draws:
#
#   ╭──────────────────────────────────────────────────────╮
#   │  dotcom.os ── Nasdaq 5,048 ▲ ── status: ONLINE ✦     │
#   │  valuation: $400,000,000   revenue: $0   burn: ████▌ │
#   ╰──────────────────────────────────────────────────────╯
#
#   DOTCOM_BANNER=off      no banner at all
#   DOTCOM_ANIMATION=off   banner, but no dial-up intro or ticker

# Sleep for $1 hundredths of a second without starting a process.
# (Each `sleep` would be a new process, and Terminal shows the running
# process in its title, so the title would flicker during the intro.)
if zmodload zsh/zselect 2>/dev/null; then
  # zselect returns 1 when it times out, which is the normal case here
  _dotcom_nap() { zselect -t $1 2>/dev/null; return 0 }
else
  _dotcom_nap() { sleep $(( $1 / 100.0 )) }
fi

# The ticker line for a given Nasdaq value, padded to the box width.
#   $1 = number, $2 = inner width of the box
_dotcom_ticker_line() {
  setopt localoptions no_prompt_subst
  local -A c=("${(@kv)_dotcom_color}")
  local n
  printf -v n '%d,%03d' $(( $1 / 1000 )) $(( $1 % 1000 ))
  local plain="dotcom.os ── Nasdaq ${n} ▲ ── status: ONLINE ✦"
  local pad=$(( $2 - 2 - ${(m)#plain} ))

  print -nP -- "%F{${c[dim]}}│%f  %B%F{${c[user]}}dotcom.os%f%b %F{${c[dim]}}──%f %F{${c[text]}}Nasdaq%f %B%F{${c[branch]}}${n} ▲%f%b %F{${c[dim]}}──%f status: %B%F{${c[branch]}}ONLINE%f%b %F{${c[spark]}}✦%f${(l:pad:: :)}%F{${c[dim]}}│%f"
}

_dotcom_dialup() {
  setopt localoptions no_prompt_subst
  local -A c=("${(@kv)_dotcom_color}")
  local steps=20 i pct

  for (( i = 0; i <= steps; i++ )); do
    pct=$(( i * 100 / steps ))
    print -nP -- "\r%F{${c[dim]}}dialing up…%f %F{${c[user]}}${(l:i::█:)}%f%F{${c[dim]}}${(l:steps-i::░:)}%f %F{${c[dir]}}${(l:3:: :)pct}%%%f  %F{${c[dim]}}56k%f"
    _dotcom_nap 3
  done

  _dotcom_nap 15
  print -nP -- "\r\e[K%F{${c[branch]}}✔ connected%f %F{${c[dim]}}at 56.6 kbps%f"
  _dotcom_nap 30
  print -n -- "\r\e[K"
}

_dotcom_banner() {
  # print -P must not expand $400 or $0 below as variables
  setopt localoptions no_prompt_subst
  [[ ${DOTCOM_BANNER:-on} == off ]] && return
  [[ -t 1 ]] || return
  # `zsh -i -c 'some command'` shouldn't get a banner
  [[ -n $ZSH_EXECUTION_STRING ]] && return

  local -A c=("${(@kv)_dotcom_color}")
  local line2="valuation: \$400,000,000   revenue: \$0   burn: ████▌"
  local line1_sample="dotcom.os ── Nasdaq 5,048 ▲ ── status: ONLINE ✦"
  local inner=$(( ${(m)#line2} > ${(m)#line1_sample} ? ${(m)#line2} : ${(m)#line1_sample} ))
  inner=$(( inner + 4 ))

  # Too narrow for the box: one quiet line instead.
  if (( COLUMNS < inner + 2 )); then
    print -P -- "%B%F{${c[user]}}dotcom.os%f%b %F{${c[dim]}}·%f %F{${c[branch]}}online%f %F{${c[spark]}}✦%f"
    return
  fi

  local animate=1
  [[ ${DOTCOM_ANIMATION:-on} == off ]] && animate=0

  local saved_tty
  if (( animate )); then
    # hide the cursor and keystrokes while the intro plays
    saved_tty=$(stty -g 2>/dev/null)
    stty -echo 2>/dev/null
    print -n -- "\e[?25l"
  fi

  {
    (( animate )) && _dotcom_dialup

    print -P -- "%F{${c[dim]}}╭${(l:inner::─:)}╮%f"

    if (( animate )); then
      local f frames=16 value
      for (( f = 0; f <= frames; f++ )); do
        # ease out, so the number slows down as it lands
        value=$(( 5048 - 5048 * (frames - f) ** 3 / frames ** 3 ))
        print -n -- "\r"
        _dotcom_ticker_line $value $inner
        _dotcom_nap 3
      done
      print
    else
      _dotcom_ticker_line 5048 $inner
      print
    fi

    local pad=$(( inner - 2 - ${(m)#line2} ))
    print -P -- "%F{${c[dim]}}│%f  valuation: %B%F{${c[dir]}}\$400,000,000%f%b   revenue: %F{${c[dir]}}\$0%f   burn: %F{${c[error]}}████▌%f${(l:pad:: :)}%F{${c[dim]}}│%f"
    print -P -- "%F{${c[dim]}}╰${(l:inner::─:)}╯%f"
  } always {
    if (( animate )); then
      print -n -- "\e[?25h"
      [[ -n $saved_tty ]] && stty $saved_tty 2>/dev/null
    fi
  }
}

_dotcom_banner
