# Screensaver: rain. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(rain)
_dotcom_screensaver_desc[rain]="it's raining dot-com"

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
