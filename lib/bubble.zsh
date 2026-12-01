# The bubble, one quarter a day.
#
# The banner tells the story of the dot-com bubble in order: every real day
# since you installed dotcom.os is one quarter, from Q1 1995 to the bottom in
# Q4 2002, then a short "Web 2.0" second act in 2003, then a new company is
# founded and it starts again (36 days a lap).
#
#   DOTCOM_BUBBLE_YEAR=1999      stay in one year (or 2000q3 for one quarter)
#   DOTCOM_BUBBLE_YEAR=auto      a quarter a day (the default)
#
# The Nasdaq numbers are approximate quarterly closes. Everything about the
# company is made up, and revenue stays $0 the whole way.

typeset -g _dotcom_founded_file=${XDG_CONFIG_HOME:-$HOME/.config}/dotcom-os/founded

# Nasdaq Composite, approximate quarterly closes, Q1 1995 to Q4 2003
typeset -ga _dotcom_nasdaq=(
   817  933 1044 1052   # 1995
  1101 1185 1227 1291   # 1996
  1222 1442 1686 1570   # 1997
  1835 1895 1694 2193   # 1998
  2461 2686 2746 4069   # 1999
  4573 3966 3673 2471   # 2000
  1840 2161 1499 1950   # 2001
  1845 1463 1172 1336   # 2002
  1341 1623 1787 2003   # 2003: Web 2.0
)
# the banner shows the record itself in its quarter: 5,048 on March 10, 2000
typeset -gi _dotcom_bubble_peak=21 _dotcom_bubble_peak_value=5048

# dotcom.os, Inc.'s valuation, in dollars, quarter by quarter
typeset -ga _dotcom_valuation=(
  2000000 3000000 5000000 8000000
  12000000 18000000 25000000 40000000
  60000000 80000000 120000000 150000000
  200000000 260000000 300000000 400000000
  500000000 650000000 800000000 1000000000
  1200000000 900000000 700000000 300000000
  120000000 80000000 25000000 12000000
  2000000 400000 3 3
  50000 2000000 10000000 40000000
)

# how fast the money burns, in half blocks (0 to 10)
typeset -ga _dotcom_burn=(
  1 1 1 2  2 2 3 3  3 4 4 5  5 6 6 7  7 8 9 9
  10 10 9 8  7 6 5 4  2 1 0 0  1 2 2 3
)

# ---------------------------------------------------------------------------
# Headlines for each part of the story. The 1999 ones are the big list in
# banner.zsh. All made up; real moments are described, never named.
# ---------------------------------------------------------------------------

typeset -ga _dotcom_headlines_dawn=(
  'Browser company IPO doubles on its first day of trading'
  'Experts explain what a "home page" is, slowly'
  'Company puts its phone number on the internet, just in case'
  'Bookstore that only exists online confuses bookstores'
  'Modem upgraded to 28.8k; family celebrates'
  'Magazine predicts the web is a passing fad'
  'Office gets its first email address, shared by everyone'
  'Startup founded in a garage, office is still the garage'
  'Analyst calls the internet "a bit like CB radio"'
  'First banner ad goes live; one person clicks it'
  'Search engine indexes the whole web: 25,000 pages'
  'Venture capitalist learns to double-click'
)

typeset -ga _dotcom_headlines_crash=(
  'Nasdaq falls for the third week; analysts call it "a buying opportunity"'
  'Startup lays off 200, keeps the ping-pong tables'
  'Office chairs from failed startups flood online auctions'
  'Company removes .com from its name, stock unchanged'
  '"Pink slip parties" are the hottest ticket in town'
  'Sock puppet mascot outlives the company'
  'Analyst who said "the moon" now says "the floor"'
  'Startup burns its last $10M on a farewell party'
  'Stock options now worth less than the paper they are printed on'
  'Founder updates resume: "visionary (former)"'
  'Revenue still $0, but now that is a problem'
  'Delivery startup delivers its own furniture to the auction'
  'Investors discover the word "profit"'
  'CEO announces a "pivot" to whatever still has funding'
)

typeset -ga _dotcom_headlines_bottom=(
  'Nasdaq still falling; somebody has to buy at the bottom'
  'Office is now a sandwich shop; the sandwiches make money'
  'Former startup sells its domain name for $3'
  'Engineers who wrote HTML in 1999 are writing HTML again'
  'The server room is a closet again'
  'Last remaining employee turns off the lights, then the servers'
  'Beanbags available, free to a good home'
  'Analysts agree the internet was a passing fad, again'
  'Business plan rediscovered: sell things for more than they cost'
  'Venture capitalist now says "no" in under a minute'
)

typeset -ga _dotcom_headlines_web2=(
  'Startup founded again; this time it is "Web 2.0"'
  'Company drops a vowel from its name, raises $5M'
  'Every button is now glossy and has rounded corners'
  'Investors cautiously return, holding their wallets'
  'Blog about a startup gets more readers than the startup'
  'Startup promises revenue "soon", for real this time'
  'New office has one ping-pong table. Just one. For now'
  'Tagline "the social web" tested on three users'
  'Beta label added to the website, permanently'
)

typeset -ga _dotcom_headlines_peak=(
  'Nasdaq closes above 5,000 for the first time ever'
  'Analysts raise price target to "the moon", then higher'
  'Startup with no product valued above the steel industry'
  'Everyone you know is a millionaire on paper'
  'Startups buy every ad during the big game'
  'Investors fight over the right to give a startup money'
)

# ---------------------------------------------------------------------------
# Where are we?
# ---------------------------------------------------------------------------

# Today's quarter, 1 to 36, in REPLY. Pinned by DOTCOM_BUBBLE_YEAR, else the
# days since dotcom.os, Inc. was founded (your first window with it).
_dotcom_bubble_quarter() {
  emulate -L zsh
  setopt extended_glob
  local pin=${(L)DOTCOM_BUBBLE_YEAR:-auto}
  if [[ $pin == (#b)(<1995-2003>)(q(<1-4>)|) ]]; then
    REPLY=$(( (match[1] - 1995) * 4 + ${match[3]:-1} ))
    return
  fi

  local today founded=''
  strftime -s today '%Y-%m-%d' $EPOCHSECONDS
  [[ -r $_dotcom_founded_file ]] && founded=$(<$_dotcom_founded_file)
  if [[ $founded != <->-<->-<-> ]]; then
    founded=$today
    command mkdir -p ${_dotcom_founded_file:h} 2>/dev/null
    print -r -- $founded >| $_dotcom_founded_file 2>/dev/null
  fi

  local -i then now
  strftime -r -s then '%Y-%m-%d' $founded 2>/dev/null || then=$EPOCHSECONDS
  strftime -r -s now '%Y-%m-%d' $today
  # noon to noon, so a daylight-saving hour never skips a day
  local -i days=$(( (now - then + 43200) / 86400 ))
  (( days < 0 )) && days=0
  REPLY=$(( days % ${#_dotcom_nasdaq} + 1 ))
}

# 1234567 → 1,234,567 in REPLY
_dotcom_bubble_commas() {
  local n=$1 out=''
  while (( ${#n} > 3 )); do
    out=",${n[-3,-1]}$out"
    n=${n[1,-4]}
  done
  REPLY="$n$out"
}

# Everything the banner needs for quarter $1 (default: today), in the
# associative array _dotcom_era: quarter label year nasdaq prev arrow
# valuation burn status color phase.
typeset -gA _dotcom_era
_dotcom_bubble_era() {
  emulate -L zsh
  local -i q=${1:-0}
  if (( q < 1 || q > ${#_dotcom_nasdaq} )); then
    _dotcom_bubble_quarter
    q=$REPLY
  fi

  local -i year=$(( 1995 + (q - 1) / 4 )) part=$(( (q - 1) % 4 + 1 ))
  local -i value=${_dotcom_nasdaq[q]} prev=0
  (( q == _dotcom_bubble_peak )) && value=$_dotcom_bubble_peak_value
  (( q > 1 )) && prev=${_dotcom_nasdaq[q - 1]}

  local phase word color
  if (( q <= 8 )); then
    phase=dawn word=ONLINE color=branch
  elif (( q <= 20 )); then
    phase=mania word=ONLINE color=branch
  elif (( q == _dotcom_bubble_peak )); then
    phase=peak word=ONLINE color=branch
  elif (( q <= 28 )); then
    phase=crash word='BUSY SIGNAL' color=spark
  elif (( q <= 32 )); then
    phase=bottom word=OFFLINE color=error
  else
    phase=web2 word=REBOOTING color=dir
  fi

  local -i half=${_dotcom_burn[q]}
  local burn=${(l:half / 2::█:)}
  (( half % 2 )) && burn+='▌'
  [[ -z $burn ]] && burn='▏'

  _dotcom_bubble_commas ${_dotcom_valuation[q]}
  _dotcom_era=(
    quarter $q
    label "Q$part $year"
    year $year
    nasdaq $value
    prev $prev
    arrow ▲
    valuation "\$$REPLY"
    burn $burn
    status $word
    color $color
    phase $phase
  )
  # down from the quarter before? (the first quarter has nothing to fall from)
  (( prev && value < prev )) && _dotcom_era[arrow]=▼
}

# A headline from the part of the story we're in, in REPLY.
_dotcom_bubble_headline() {
  local -a pool
  case ${_dotcom_era[phase]} in
    dawn)   pool=($_dotcom_headlines_dawn) ;;
    peak)   pool=($_dotcom_headlines_peak $_dotcom_headlines) ;;
    crash)  pool=($_dotcom_headlines_crash) ;;
    bottom) pool=($_dotcom_headlines_bottom) ;;
    web2)   pool=($_dotcom_headlines_web2) ;;
    *)      pool=($_dotcom_headlines) ;;
  esac
  REPLY=${pool[$(( RANDOM % ${#pool} + 1 ))]}
}
