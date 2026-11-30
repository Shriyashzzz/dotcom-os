# Easter eggs:
#
#   dotcom ipo     take your terminal public
#   dotcom y2k     relive midnight, December 31 1999
#   dotcom crash   the Nasdaq from 1995 to 2002, as a chart

# Runs "$@" with the cursor hidden and keystrokes muted, and always puts
# them back, even after Ctrl+C.
_dotcom_quietly() {
  local saved_tty=$(stty -g 2>/dev/null)
  stty -echo 2>/dev/null
  print -n -- "\e[?25l"
  {
    "$@"
  } always {
    print -n -- "\e[?25h"
    [[ -n $saved_tty ]] && stty $saved_tty 2>/dev/null
  }
}

# ---------------------------------------------------------------------------
# dotcom ipo
# ---------------------------------------------------------------------------

_dotcom_ipo() {
  emulate -L zsh
  setopt no_prompt_subst
  local -A c=("${(@kv)_dotcom_color}")

  # a ticker symbol from your name: shriyash → SHRI
  local name=${DOTCOM_NAME:-$USERNAME}
  local ticker=${(U)${name//[^[:alpha:]]/}[1,4]}
  [[ -n $ticker ]] || ticker=DOTC

  local step
  print
  for step in 'Filing the paperwork' 'Hiring three investment banks' \
              'Printing the stock certificates' "Reserving the ticker \$$ticker"; do
    print -nP -- "  %F{${c[fg]}}${step//\%/%%}…%f"
    _dotcom_nap 45
    print -P -- " %F{${c[branch]}}✔%f"
  done

  print
  print -P -- "  %B%F{${c[spark]}}♪ ding ding ding%f%b %F{${c[dim]}}the opening bell rings…%f"
  _dotcom_nap 60
  print

  # the price climbs from $16 to $97, drawing a little chart as it goes
  local spark_chars='▁▂▃▄▅▆▇█'
  local -a prices=(16 18 17 22 29 27 35 41 39 52 61 58 70 79 76 88 97)
  local chart='' i
  local -i price level
  for (( i = 1; i <= ${#prices}; i++ )); do
    price=${prices[i]}
    level=$(( (price - 16) * 7 / 81 + 1 ))
    chart+=${spark_chars[level]}
    print -nP -- "\r  %B\$$ticker%b  %F{${c[branch]}}$chart%f  %B%F{${c[text]}}\$${price}.00%f%b  "
    _dotcom_nap 12
  done
  print
  print
  print -P -- "  %B%F{${c[branch]}}\$$ticker closes up 506%% on day one%f%b %F{${c[spark]}}✦%f"
  print -P -- "  %F{${c[dim]}}market cap%f %F{${c[text]}}\$4.2B%f %F{${c[dim]}}· revenue%f %F{${c[text]}}still \$0%f %F{${c[dim]}}· employees%f %F{${c[text]}}12%f"
  print
}

# ---------------------------------------------------------------------------
# dotcom y2k
# ---------------------------------------------------------------------------

_dotcom_y2k() {
  emulate -L zsh
  setopt no_prompt_subst
  local -A c=("${(@kv)_dotcom_color}")
  local -i s

  print
  print -P -- "  %F{${c[dim]}}December 31, 1999. Everyone is watching the clocks.%f"
  print
  for (( s = 10; s >= 1; s-- )); do
    print -nP -- "\r  %B%F{${c[text]}}23:59:$(( 60 - s ))%f%b  %F{${c[spark]}}${(l:s::●:)}%f%F{${c[dim]}}${(l:10-s::·:)}%f  "
    _dotcom_nap 40
  done

  # the dreaded rollover, briefly
  print -nP -- "\r\e[K  %B%F{${c[error]}}00:00:00  01/01/1900%f%b  %F{${c[error]}}?!%f"
  _dotcom_nap 120
  print -nP -- "\r\e[K  %B%F{${c[branch]}}00:00:00  01/01/2000%f%b  %F{${c[branch]}}✔%f"
  _dotcom_nap 40
  print
  print
  print -P -- "  %F{${c[fg]}}Just kidding. The planes are flying, the ATMs work, your VCR still blinks 12:00.%f"
  print -P -- "  %B%F{${c[spark]}}✦ Happy new millennium! ✦%f%b"
  print
}

# ---------------------------------------------------------------------------
# dotcom crash
#
# Approximate quarterly closes of the Nasdaq Composite, 1995 to 2002.
# The daily record was 5,048.62 on March 10, 2000; the bottom came on
# October 9, 2002, at 1,114.11, about 78% lower.
# ---------------------------------------------------------------------------

# the numbers are _dotcom_nasdaq, in bubble.zsh (1995 to 2002 here)

# The chart's rows for the first $1 quarters, top row first, in $reply.
_dotcom_crash_rows() {
  local -A c=("${(@kv)_dotcom_color}")
  local -i shown=$1 rows=10 max=5000 r q eighths cell
  local blocks=' ▁▂▃▄▅▆▇' line color
  reply=()

  for (( r = rows - 1; r >= 0; r-- )); do
    # y axis labels on three of the rows
    case $r in
      9) line="%F{${c[dim]}} 5000 ┤%f" ;;
      4) line="%F{${c[dim]}} 2500 ┤%f" ;;
      *) line="%F{${c[dim]}}      │%f" ;;
    esac
    for (( q = 1; q <= 32; q++ )); do
      if (( q > shown )); then
        line+='  '
        continue
      fi
      # up to the top (quarter 21 = Q1 2000) in green, after it in red
      (( q <= 21 )) && color=${c[branch]} || color=${c[error]}
      eighths=$(( _dotcom_nasdaq[q] * rows * 8 / max ))
      cell=$(( eighths - r * 8 ))
      if (( cell >= 8 )); then
        line+="%F{$color}█%f "
      elif (( cell <= 0 )); then
        line+='  '
      else
        line+="%F{$color}${blocks[cell + 1]}%f "
      fi
    done
    reply+=("$line")
  done
}

_dotcom_crash() {
  emulate -L zsh
  setopt no_prompt_subst
  local -A c=("${(@kv)_dotcom_color}")
  local -i q animate=1 total=32
  [[ ${DOTCOM_ANIMATION:-on} == off ]] && animate=0

  if (( COLUMNS < 74 )); then
    _dotcom_fail "the chart needs a window at least 74 columns wide"
    return 1
  fi

  print
  print -P -- "  %B%F{${c[text]}}NASDAQ COMPOSITE%f%b %F{${c[dim]}}1995 – 2002, approximate quarterly closes%f"
  print

  if (( animate )); then
    # make room first, so the window never scrolls mid-drawing
    print -n -- "${(pl:10::\n:)}"
    print -n -- "\e[10A"
    for (( q = 1; q <= total; q++ )); do
      _dotcom_crash_rows $q
      print -lP -- ${^reply}$'\e[K'
      _dotcom_nap 6
      (( q < total )) && print -n -- "\e[${#reply}A"
    done
  else
    _dotcom_crash_rows $total
    print -lP -- $reply
  fi

  print -P -- "%F{${c[dim]}}    0 └${(l:64::─:)}%f"
  print -P -- "%F{${c[dim]}}       1995    1996    1997    1998    1999    2000    2001    2002%f"

  # where your own banner is in the story today
  _dotcom_bubble_era
  local -i here=${_dotcom_era[quarter]}
  if (( here <= total )); then
    print -P -- "%F{${c[spark]}}${(l:7 + (here - 1) * 2:: :)}▲ you are here, ${_dotcom_era[label]}%f"
  else
    print -P -- "%F{${c[spark]}}       ▶ you are past the chart: ${_dotcom_era[label]}, Web 2.0%f"
  fi
  print
  print -P -- "  %F{${c[branch]}}▲ record%f %B5,048%b %F{${c[dim]}}on March 10, 2000%f   %F{${c[error]}}▼ bottom%f %B1,114%b %F{${c[dim]}}on October 9, 2002%f   %B%F{${c[error]}}−78%%%f%b"
  print -P -- "  %F{${c[dim]}}it took until 2015 to get back to 5,000.%f"
  print
}
