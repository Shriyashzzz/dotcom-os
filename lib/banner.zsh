# dotcom.os startup banner
#
# Four styles (DOTCOM_BANNER_STYLE, or `dotcom banner style <name>`):
#
#   ticker   the box with the Nasdaq ticker (default)
#   logo     big block letters
#   matrix   a second of falling binary rain
#   minimal  one quiet line
#
# Every style tells the story of the bubble, a quarter a day (bubble.zsh):
# the Nasdaq, the valuation, the burn rate and the headlines follow it.
# Every style can add a headline (DOTCOM_HEADLINES) and a line of live
# stats: uptime, your commits and visitors today (DOTCOM_STATS).
#
#   DOTCOM_BANNER=off      no banner at all
#   DOTCOM_ANIMATION=off   no dial-up intro, ticker or rain

typeset -ga _dotcom_banner_styles=(ticker logo matrix minimal)

# Sleep for $1 hundredths of a second without starting a process.
# (Each `sleep` would be a new process, and Terminal shows the running
# process in its title, so the title would flicker during the intro.)
if zmodload zsh/zselect 2>/dev/null; then
  # zselect returns 1 when it times out, which is the normal case here
  _dotcom_nap() { zselect -t $1 2>/dev/null; return 0 }
else
  _dotcom_nap() { command sleep $(( $1 / 100.0 )) }
fi

# ---------------------------------------------------------------------------
# Headlines: one at random each time a window opens
# ---------------------------------------------------------------------------

typeset -ga _dotcom_headlines=(
  'Startup raises $80M to deliver socks online'
  'Analysts: "profit" is an outdated metric'
  'Y2K bug still not found; engineers keep looking'
  'Website gets one million hits, zero customers'
  'Company adds .com to its name, stock triples'
  'CEO, 22, promises to "disrupt" the mailbox'
  'Office installs its third ping-pong table'
  'IPO priced at $16 opens at $97'
  'Free pizza now the top employee benefit'
  'Experts: the internet is "probably not a fad"'
  'Banner ads now make up 47% of the web'
  'Grocery site promises delivery in 10 minutes, someday'
  'Business plan step 3 still reads "???"'
  'Engineers paid in stock options and beanbags'
  'Dial-up users report a busy signal, again'
  'Webmaster adds a visitor counter, feels powerful'
  'Portal site adds weather, horoscopes and a cat'
  'Burn rate hits a new record; team celebrates'
  'Domain name sells for more than a house'
  '"Under construction" GIF wins design award'
  'Investor funds an idea written on a napkin'
  'Survey: 9 in 10 startups plan to "go viral"'
  'Free email accounts now outnumber people'
  'Analyst raises price target to "the moon"'
  'Startup hires a Chief Synergy Officer'
  'Startup pivots from socks to socks-as-a-service'
  'Company'\''s only product is its stock'
  'Intern accidentally promoted to VP of Synergy'
  'Site sells nothing, valued at everything'
  'Analysts rename $0 revenue "pre-profit"'
  'Office swaps chairs for exercise balls; output unchanged'
  'Startup throws $2M party to celebrate first customer'
  'Company mascot now earns more than its engineers'
  'Webmaster demands "Webmaster" on business card, gets it'
  'Banner ad clicked for the first time; company goes public'
  'Free shipping on 400-lb couches; CFO "confident"'
  'Company registers a domain for every word in the dictionary'
  'Stock jumps 300% after CEO says "internet" on TV'
  'Eyeballs now accepted as currency in Silicon Valley'
  'Startup hires 400 people before deciding what it does'
  'Burn rate exceeds speed of light; physicists baffled'
  'Engineer finds the Y2K bug; it was a sticky note'
  'Venture capitalists fund each other in an infinite loop'
  'Company renames itself e-Company, triples overnight'
  'Pizza budget now larger than research budget'
  'Survey: 0 out of 1 customers satisfied'
  'Startup goes public, goes private, goes home'
  'Dial-up user finishes downloading 1999 movie trailer'
  'Investors mistake "vaporware" for hardware, invest anyway'
  'Office ping-pong league declares itself profitable'
  'CTO'\''s only job is updating the "under construction" GIF'
  'Mouse pad startup now worth more than the mouse'
  'Mission statement now longer than the runway'
  'Visitor counter rolls over to zero; servers panic'
  'Firm promises to "monetize later"; later never arrives'
  'Someone actually read the terms of service'
  'Company'\''s entire server is a laptop under a desk'
  'Analysts: it'\''s not a bubble, it'\''s a "very round market"'
  'Fax machine startup insists it is "the future"'
  'Online pet store accepts a goldfish as payment'
  'Startup offers stock options instead of a salary, and a parking spot'
  'Company adds a portal, a search box and a horoscope, calls it a strategy'
  'New browser plugin required to view the browser plugin'
  'Tech CEO wears a turtleneck; stock up 12%'
  'Startup'\''s logo is a swoosh, a planet and the letter e'
  'Customer support line answered by a fax machine'
  'Server room is just a closet with a fan pointed at it'
  'Company celebrates one millionth page view, all by the founder'
  'Website now 80% intro animation, 20% "skip intro" button'
  'CEO promises "clicks and mortar"; nobody knows what it means'
  'Business card lists job title as "Chief Evangelist of Tomorrow"'
  'Startup'\''s revenue forecast drawn by hand, upside down'
  'Modem screams for 45 seconds, connects at 28.8k'
  'Email inbox fills up at 10 MB; user deletes the internet'
  'Venture capitalist asks "but does it have a dot-com in it?"'
)

_dotcom_headline() {
  REPLY=''
  [[ ${DOTCOM_HEADLINES:-on} == off ]] && return 1
  # on the bubble's holidays, the holiday is the headline
  (( $+functions[_dotcom_holiday] )) && _dotcom_holiday && return 0
  # otherwise one from the part of the bubble we're in
  if (( $+functions[_dotcom_bubble_headline] )) && [[ -n ${_dotcom_era[phase]} ]]; then
    _dotcom_bubble_headline
  else
    REPLY=${_dotcom_headlines[$(( RANDOM % ${#_dotcom_headlines} + 1 ))]}
  fi
}

# ---------------------------------------------------------------------------
# The hit counter: every command you run today is a visitor, counted in
# ~/.config/dotcom-os/hits and shown in the banner like a 1998 homepage:
#   you are visitor #000042 today
# ---------------------------------------------------------------------------

typeset -g _dotcom_hits_file=${_dotcom_config_file:h}/hits

# Today's count, in $REPLY.
_dotcom_hits_read() {
  local today line=''
  strftime -s today '%Y-%m-%d' $EPOCHSECONDS
  [[ -r $_dotcom_hits_file ]] && line=$(<$_dotcom_hits_file)
  if [[ ${line%% *} == $today && ${line##* } == <-> ]]; then
    REPLY=${line##* }
  else
    REPLY=0
  fi
}

# Called before every command.
_dotcom_hits_count() {
  emulate -L zsh
  [[ ${DOTCOM_STATS:-on} == off ]] && return 0
  local today
  strftime -s today '%Y-%m-%d' $EPOCHSECONDS
  _dotcom_hits_read
  [[ -d ${_dotcom_hits_file:h} ]] || command mkdir -p ${_dotcom_hits_file:h} 2>/dev/null
  print -r -- "$today $(( REPLY + 1 ))" >| $_dotcom_hits_file 2>/dev/null
}
add-zsh-hook preexec _dotcom_hits_count

# ---------------------------------------------------------------------------
# Live stats: how long the computer has been on, commits and visitors today
# ---------------------------------------------------------------------------

_dotcom_stats() {
  REPLY=''
  [[ ${DOTCOM_STATS:-on} == off ]] && return 1

  local boot='' up
  if [[ $OSTYPE == darwin* ]]; then
    boot=$(sysctl -n kern.boottime 2>/dev/null)   # { sec = 1733000000, usec = 0 } …
    boot=${${boot#*sec = }%%,*}
  elif [[ -r /proc/uptime ]]; then
    up=$(</proc/uptime)
    boot=$(( EPOCHSECONDS - ${up%%.*} ))
  fi

  local -a parts=()
  if [[ $boot == <-> ]]; then
    local -i s=$(( EPOCHSECONDS - boot ))
    if (( s >= 86400 )); then
      parts+=("online $(( s / 86400 ))d $(( s % 86400 / 3600 ))h")
    elif (( s >= 3600 )); then
      parts+=("online $(( s / 3600 ))h $(( s % 3600 / 60 ))m")
    else
      parts+=("online $(( s / 60 ))m")
    fi
  fi

  # commits you made today, if the window opened inside a git repo
  local email
  # (an empty email would count everyone's commits, so then none are counted)
  if _dotcom_git rev-parse --is-inside-work-tree >/dev/null 2>&1 &&
     email=$(_dotcom_git config user.email 2>/dev/null) && [[ -n $email ]]; then
    local -a today=(${(f)"$(_dotcom_git log --since=midnight --author="$email" --format=%h 2>/dev/null)"})
    parts+=("${#today} commit${${${#today}:#1}:+s} today")
  fi

  # the hit counter, six digits like the real ones
  _dotcom_hits_read
  (( REPLY )) && parts+=("visitor #${(l:6::0:)REPLY} today")

  # Claude's 5-hour limit, when the claude switch is on and the Claude Code
  # mod has reported one lately
  if [[ ${DOTCOM_CLAUDE:-off} == on ]] && (( $+functions[_dotcom_claude_read_limits] )) && \
     _dotcom_claude_read_limits && [[ -n ${_dotcom_claude[five_hour]} ]]; then
    parts+=("claude 5h ${_dotcom_claude[five_hour]%%.*}% used")
  fi

  (( ${#parts} )) || return 1
  REPLY=${(j: · :)parts}
}

# ---------------------------------------------------------------------------
# The dial-up intro
# ---------------------------------------------------------------------------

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

# ---------------------------------------------------------------------------
# Style: ticker
#
#   ╭──────────────────────────────────────────────────────╮
#   │  dotcom.os ── Nasdaq 5,048 ▲ ── status: ONLINE ✦     │
#   │  valuation: $400,000,000   revenue: $0   burn: ████▌ │
#   │  ▸ Startup raises $80M to deliver socks online       │
#   │  online 3d 4h · 2 commits today                      │
#   ╰──────────────────────────────────────────────────────╯
# ---------------------------------------------------------------------------

# One row of the box. $1 = the text without colors (to measure it),
# $2 = the same text with colors, $3 = inner width of the box.
_dotcom_box_row() {
  local -i pad=$(( $3 - 2 - ${(m)#1} ))
  print -P -- "%F{${_dotcom_color[dim]}}│%f  $2${(l:pad:: :)}%F{${_dotcom_color[dim]}}│%f"
}

# The first row: $1 = the Nasdaq number to show, $2 = inner width of the box.
_dotcom_ticker_line() {
  local -A c=("${(@kv)_dotcom_color}") e=("${(@kv)_dotcom_era}")
  local n
  _dotcom_bubble_commas $1
  n=$REPLY
  local move=${c[branch]}
  [[ ${e[arrow]} == ▼ ]] && move=${c[error]}
  local plain="dotcom.os ── ${e[label]} ── Nasdaq ${n} ${e[arrow]} ── ${e[status]} ✦"
  local -i pad=$(( $2 - 2 - ${(m)#plain} ))

  print -nP -- "%F{${c[dim]}}│%f  %B%F{${c[user]}}dotcom.os%f%b %F{${c[dim]}}──%f %F{${c[text]}}${e[label]}%f %F{${c[dim]}}──%f %F{${c[text]}}Nasdaq%f %B%F{$move}${n} ${e[arrow]}%f%b %F{${c[dim]}}──%f %B%F{${c[${e[color]}]}}${e[status]}%f%b %F{${c[spark]}}✦%f${(l:pad:: :)}%F{${c[dim]}}│%f"
}

_dotcom_style_ticker() {
  local -A c=("${(@kv)_dotcom_color}")
  local animate=$1 headline=$2 stats=$3
  local -A e=("${(@kv)_dotcom_era}")
  local line2="valuation: ${e[valuation]}   revenue: \$0   burn: ${e[burn]}"
  _dotcom_bubble_commas ${e[nasdaq]}
  local line1="dotcom.os ── ${e[label]} ── Nasdaq $REPLY ${e[arrow]} ── ${e[status]} ✦"

  local -i inner=$(( ${(m)#line2} > ${(m)#line1} ? ${(m)#line2} : ${(m)#line1} ))
  inner+=4

  # Too narrow for the box: one quiet line instead.
  if (( COLUMNS < inner + 2 )); then
    _dotcom_style_minimal 0 "" ""
    return
  fi

  # a long headline makes the box wider, as far as the window allows
  if [[ -n $headline ]]; then
    local -i room=$(( COLUMNS - 8 ))
    (( ${(m)#headline} + 2 > room )) && headline="${headline[1,room-3]}…"
    (( ${(m)#headline} + 6 > inner )) && inner=$(( ${(m)#headline} + 6 ))
  fi

  (( animate )) && _dotcom_dialup
  print -P -- "%F{${c[dim]}}╭${(l:inner::─:)}╮%f"

  if (( animate )); then
    # from last quarter's number to this one's: up in a boom, down in a crash
    local -i f frames=16 value to=${e[nasdaq]} from=${e[prev]}
    for (( f = 0; f <= frames; f++ )); do
      # ease out, so the number slows down as it lands
      value=$(( to - (to - from) * (frames - f) ** 3 / frames ** 3 ))
      print -n -- "\r"
      _dotcom_ticker_line $value $inner
      _dotcom_nap 3
    done
    print
  else
    _dotcom_ticker_line ${e[nasdaq]} $inner
    print
  fi

  _dotcom_box_row "$line2" "valuation: %B%F{${c[dir]}}${e[valuation]}%f%b   revenue: %F{${c[dir]}}\$0%f   burn: %F{${c[error]}}${e[burn]}%f" $inner
  if [[ -n $headline ]]; then
    _dotcom_box_row "▸ $headline" "%F{${c[spark]}}▸%f %F{${c[text]}}${headline//\%/%%}%f" $inner
  fi
  if [[ -n $stats ]]; then
    _dotcom_box_row "$stats" "%F{${c[dim]}}${stats//\%/%%}%f" $inner
  fi
  print -P -- "%F{${c[dim]}}╰${(l:inner::─:)}╯%f"
}

# ---------------------------------------------------------------------------
# Style: minimal
#
#   dotcom.os · online ✦  ▸ Startup raises $80M to deliver socks online
# ---------------------------------------------------------------------------

_dotcom_style_minimal() {
  local -A c=("${(@kv)_dotcom_color}")
  local animate=$1 headline=$2 stats=$3
  local word=${(L)_dotcom_era[status]}
  local plain="dotcom.os · ${_dotcom_era[label]} · $word ✦"
  local line="%B%F{${c[user]}}dotcom.os%f%b %F{${c[dim]}}·%f %F{${c[text]}}${_dotcom_era[label]}%f %F{${c[dim]}}·%f %F{${c[${_dotcom_era[color]}]}}$word%f %F{${c[spark]}}✦%f"
  local head="%F{${c[spark]}}▸%f %F{${c[text]}}"
  if [[ -n $headline ]]; then
    if (( ${(m)#plain} + 4 + ${(m)#headline} <= ${COLUMNS:-80} )); then
      # it all fits on one line
      line+="  $head${headline//\%/%%}%f"
    else
      # too long: the headline gets its own line, shortened only if it must be
      local -i room=$(( ${COLUMNS:-80} - 3 ))
      (( ${(m)#headline} > room )) && headline="${headline[1,room-1]}…"
      line+=$'\n'"$head${headline//\%/%%}%f"
    fi
  fi
  print -P -- "$line"
  [[ -n $stats ]] && print -P -- "%F{${c[dim]}}${stats//\%/%%}%f"
}

# ---------------------------------------------------------------------------
# Style: logo
# ---------------------------------------------------------------------------

# Block letters drawn from a 5×7 pixel font. Each text row holds two pixel
# rows (▀ top, ▄ bottom, █ both), so a letter is four rows tall.
typeset -gA _dotcom_glyph1 _dotcom_glyph2 _dotcom_glyph3 _dotcom_glyph4
_dotcom_glyph1=(d '    █' o '     ' t ' █   ' c '     ' m '     ' . ' ' s '     ')
_dotcom_glyph2=(d '▄▀▀▀█' o '▄▀▀▀▄' t '▀█▀▀ ' c '▄▀▀▀▀' m '█▀▄▀▄' . ' ' s '▄▀▀▀▀')
_dotcom_glyph3=(d '█   █' o '█   █' t ' █  ▄' c '█    ' m '█ █ █' . ' ' s ' ▀▀▀▄')
_dotcom_glyph4=(d ' ▀▀▀▀' o ' ▀▀▀ ' t '  ▀▀ ' c ' ▀▀▀▀' m '▀ ▀ ▀' . '▀' s '▀▀▀▀ ')

_dotcom_style_logo() {
  local -A c=("${(@kv)_dotcom_color}")
  local animate=$1 headline=$2 stats=$3
  local word=dotcom.os
  # one color per part of the name: dot · com · . · os
  local -a tint=(user user user dir dir dir spark branch branch)

  if (( COLUMNS < 58 )); then
    _dotcom_style_minimal 0 "$headline" "$stats"
    return
  fi

  (( animate )) && _dotcom_dialup
  print

  local -i row i
  local line letter
  for row in 1 2 3 4; do
    line='  '
    for (( i = 1; i <= ${#word}; i++ )); do
      letter=${word[i]}
      local glyph="_dotcom_glyph${row}[$letter]"
      line+="%F{${c[${tint[i]}]}}${(P)glyph}%f  "
    done
    print -P -- "$line"
    (( animate )) && _dotcom_nap 8
  done
  print

  local -A e=("${(@kv)_dotcom_era}")
  local move=${c[branch]}
  [[ ${e[arrow]} == ▼ ]] && move=${c[error]}
  _dotcom_bubble_commas ${e[nasdaq]}
  print -P -- "  %F{${c[dim]}}── ${e[label]} ─ Nasdaq%f %B%F{$move}$REPLY ${e[arrow]}%f%b %F{${c[dim]}}─ status%f %F{${c[${e[color]}]}}${e[status]}%f %F{${c[spark]}}✦%f"
  [[ -n $headline ]] && print -P -- "  %F{${c[spark]}}▸%f %F{${c[text]}}${headline//\%/%%}%f"
  [[ -n $stats ]] && print -P -- "  %F{${c[dim]}}${stats//\%/%%}%f"
  print
}

# ---------------------------------------------------------------------------
# Style: matrix
# ---------------------------------------------------------------------------

_dotcom_style_matrix() {
  local -A c=("${(@kv)_dotcom_color}")
  local animate=$1 headline=$2 stats=$3

  if (( animate )); then
    local -i rows=6 cols=$(( COLUMNS > 72 ? 72 : COLUMNS - 1 )) frames=22 f r k
    local chars='0101010110$#*+=<>:01'
    local -a head
    for (( k = 1; k <= cols; k++ )); do
      head[k]=$(( -(RANDOM % 12) ))
    done

    for (( f = 0; f < frames; f++ )); do
      for (( r = 1; r <= rows; r++ )); do
        local line=''
        for (( k = 1; k <= cols; k++ )); do
          local -i d=$(( head[k] - r ))
          if (( d == 0 )); then
            line+="%F{${c[text]}}${chars[RANDOM % ${#chars} + 1]}%f"
          elif (( d > 0 && d < 4 )); then
            line+="%F{${c[branch]}}${chars[RANDOM % ${#chars} + 1]}%f"
          else
            line+=' '
          fi
        done
        print -P -- "$line"
      done
      for (( k = 1; k <= cols; k++ )); do
        (( head[k]++ ))
      done
      _dotcom_nap 5
      print -n -- "\e[${rows}A"
    done
    print -n -- "\e[J"
  fi

  local who=${${DOTCOM_NAME//\%/%%}:-%n}
  print -P -- "%F{${c[branch]}}wake up, $who…%f %F{${c[dim]}}the dot-com bubble has you.%f"
  _dotcom_style_minimal 0 "$headline" "$stats"
}

# ---------------------------------------------------------------------------
# The banner itself
# ---------------------------------------------------------------------------

_dotcom_banner() {
  emulate -L zsh
  # print -P must not expand $400 or $0 as variables
  setopt localoptions no_prompt_subst
  [[ ${DOTCOM_BANNER:-on} == off ]] && return
  [[ -t 1 ]] || return
  # `zsh -i -c 'some command'` shouldn't get a banner
  [[ -n $ZSH_EXECUTION_STRING ]] && return

  local style=${DOTCOM_BANNER_STYLE:-ticker}
  (( ${_dotcom_banner_styles[(Ie)$style]} )) || style=ticker

  local -i animate=1
  [[ ${DOTCOM_ANIMATION:-on} == off ]] && animate=0

  _dotcom_bubble_era
  (( $+functions[_dotcom_bubble_watch] )) && _dotcom_bubble_watch

  local headline='' stats=''
  _dotcom_headline && headline=$REPLY
  _dotcom_stats && stats=$REPLY

  _dotcom_play dialup

  local saved_tty
  if (( animate )); then
    # hide the cursor and keystrokes while the intro plays
    saved_tty=$(stty -g 2>/dev/null)
    stty -echo 2>/dev/null
    print -n -- "\e[?25l"
  fi

  {
    _dotcom_style_$style $animate "$headline" "$stats"
    (( $+functions[_dotcom_mods_banner_lines] )) && _dotcom_mods_banner_lines
  } always {
    if (( animate )); then
      print -n -- "\e[?25h"
      [[ -n $saved_tty ]] && stty $saved_tty 2>/dev/null
    fi
  }
}
