# The extra mods:
#
#   achievements   ★ ACHIEVEMENT UNLOCKED ★ banners; `dotcom achievements`
#   mascot         Dial, the helpful modem, after three failures in a row
#   stock          `dotcom stock`: your session as a stock chart
#   holidays       Y2K eve, Nasdaq peak day, and 418 I'm a teapot on April 1
#   webring        `dotcom webring`: hop between your git projects
#
# Switches: dotcom achievements on|off, dotcom mascot on|off.

typeset -g _dotcom_trophy_file=${_dotcom_config_file:h}/achievements

# ---------------------------------------------------------------------------
# Achievements
# ---------------------------------------------------------------------------

typeset -ga _dotcom_trophy_order=(
  first-404 dialup-survivor rage-quit night-owl burn-rate day-trader
  webmaster ipo y2k-compliant bubble-burst margin-call teapot webring
  bagholder
)
typeset -gA _dotcom_trophies=(
  first-404        'First 404|you found a page that does not exist'
  dialup-survivor  'Dial-Up Survivor|waited five whole minutes for one command'
  rage-quit        'Rage Quit|pressed Ctrl+C five times in one session'
  night-owl        'Night Owl|still typing after 2 a.m., like a real startup'
  burn-rate        'Burn Rate|ten failed commands in one session'
  day-trader       'Day Trader|a hundred commands in one session'
  webmaster        'Webmaster|ten commits in one session'
  ipo              'Initial Public Offering|took your terminal public'
  y2k-compliant    'Y2K Compliant|survived midnight, December 31, 1999'
  bubble-burst     'Bubble Burst|watched the Nasdaq fall 78%'
  margin-call      'Margin Call|used 80% of a Claude limit'
  teapot           "I'm a Teapot|failed a command on April Fools' Day"
  webring          'Webring Member|surfed to the next site in the ring'
  bagholder        'Bagholder|rode the bubble all the way down to the bottom'
)

# The banner calls this: reaching the 2002 bottom the long way (one quarter
# a day, not a pinned year) earns the Bagholder.
_dotcom_bubble_watch() {
  [[ ${(L)DOTCOM_BUBBLE_YEAR:-auto} == auto ]] || return 0
  [[ ${_dotcom_era[phase]} == bottom ]] && _dotcom_unlock bagholder
  return 0
}

typeset -gA _dotcom_unlocked
typeset -gi _dotcom_session_cmds=0 _dotcom_session_fails=0 _dotcom_session_ctrl_c=0
typeset -gi _dotcom_session_commits=0 _dotcom_fail_streak=0

_dotcom_load_trophies() {
  _dotcom_unlocked=()
  [[ -r $_dotcom_trophy_file ]] || return 0
  local line
  for line in ${(f)"$(<$_dotcom_trophy_file)"}; do
    [[ -n ${_dotcom_trophies[${line%% *}]} ]] && _dotcom_unlocked[${line%% *}]=${line#* }
  done
}

# Unlocks one, once, and prints the banner.
_dotcom_unlock() {
  emulate -L zsh
  setopt no_prompt_subst
  [[ ${DOTCOM_ACHIEVEMENTS:-on} == off ]] && return
  [[ -n ${_dotcom_trophies[$1]} && -z ${_dotcom_unlocked[$1]} ]] || return 0
  local today
  strftime -s today '%Y-%m-%d' $EPOCHSECONDS
  _dotcom_unlocked[$1]=$today
  command mkdir -p ${_dotcom_trophy_file:h}
  print -r -- "$1 $today" >>| $_dotcom_trophy_file

  local -A c=("${(@kv)_dotcom_color}")
  local -a parts=("${(@s:|:)_dotcom_trophies[$1]}")
  print -P -- "%K{${c[spark]}}%F{${c[bg]}}%B ★ ACHIEVEMENT UNLOCKED ★ %b%f%k %B%F{${c[text]}}${parts[1]//\%/%%}%f%b %F{${c[dim]}}${parts[2]//\%/%%}%f"
}

_dotcom_cmd_achievements() {
  emulate -L zsh
  setopt no_prompt_subst
  case $1 in
    on|off) _dotcom_cmd_toggle achievements $1; return ;;
  esac
  local -A c=("${(@kv)_dotcom_color}")
  local id
  local -a parts
  print
  print -P -- "  %B%F{${c[dir]}}TROPHY CASE%f%b   %F{${c[dim]}}${#_dotcom_unlocked} of ${#_dotcom_trophy_order} unlocked%f"
  print
  for id in $_dotcom_trophy_order; do
    parts=("${(@s:|:)_dotcom_trophies[$id]}")
    if [[ -n ${_dotcom_unlocked[$id]} ]]; then
      print -P -- "  %F{${c[spark]}}★%f %B%F{${c[text]}}${(r:24:)parts[1]}%f%b %F{${c[fg]}}${parts[2]//\%/%%}%f %F{${c[dim]}}(${_dotcom_unlocked[$id]})%f"
    else
      print -P -- "  %F{${c[dim]}}☆ ${(r:24:)${:-???}} ${parts[2]//\%/%%}%f"
    fi
  done
  print
}

# ---------------------------------------------------------------------------
# Dial, the helpful modem
# ---------------------------------------------------------------------------

typeset -ga _dotcom_mascot_lines=(
  "It looks like that didn't work. Have you tried adding .com to it?"
  'Three errors in a row! In 2000 that was called a business model.'
  'Tip: press the up arrow to get the last command back, fix it, press Enter.'
  'Errors are just pre-success. Ask any investor.'
  'Have you tried turning it off and on again? Please do not, I am a modem.'
  'Tip: dotcom help lists everything I can do. Even me.'
  'It looks like you are trying to type. Would you like a toolbar for that?'
  'Our analysts rate your last three commands a strong sell.'
  'I could help, but I am still connecting at 28.8k.'
)

_dotcom_mascot() {
  [[ ${DOTCOM_MASCOT:-on} == off ]] && return
  # at most once every ten minutes
  (( EPOCHSECONDS - ${_dotcom_mascot_last:-0} < 600 )) && return
  typeset -gi _dotcom_mascot_last=$EPOCHSECONDS

  local -A c=("${(@kv)_dotcom_color}")
  local say=${_dotcom_mascot_lines[RANDOM % ${#_dotcom_mascot_lines} + 1]}
  # the bubble wraps to fit the window: the modem takes 12 columns
  _dotcom_wrap "$say" $(( ${COLUMNS:-80} - 17 ))
  local -a said=("${(@)reply2#  }")
  local -i w=0 i
  local line
  for line in $said; do (( ${(m)#line} > w )) && w=${(m)#line}; done
  local -a robot=(
    "%F{${c[dim]}}  ╭────╮   %f"
    "%F{${c[dim]}}  │%f%F{${c[branch]}}◉ ◉%f %F{${c[dim]}}│ ──%f"
    "%F{${c[dim]}}  │%f%F{${c[error]}}▂▂▂▂%f%F{${c[dim]}}│   %f"
    "%F{${c[dim]}}  ╰────╯   %f"
  )
  local -a bubble=("%F{${c[dim]}}╭${(l:w+2::─:)}╮%f")
  for line in $said; do
    bubble+=("%F{${c[dim]}}│%f %F{${c[text]}}${(r:w:)line//\%/%%}%f %F{${c[dim]}}│%f")
  done
  bubble+=("%F{${c[dim]}}╰${(l:w+2::─:)}╯%f")
  local blank="           "
  for (( i = 1; i <= ${#bubble}; i++ )); do
    print -P -- "${robot[i]:-$blank}${bubble[i]}"
  done
  (( ${#bubble} < ${#robot} )) && print -P -- "${robot[-1]}"
  print -P -- "%F{${c[dim]}}  Dial, your helpful modem · dotcom mascot off%f"
}

# ---------------------------------------------------------------------------
# dotcom stock: your session as a stock chart
# ---------------------------------------------------------------------------

_dotcom_cmd_stock() {
  emulate -L zsh
  setopt no_prompt_subst
  zmodload zsh/mathfunc 2>/dev/null
  local -A c=("${(@kv)_dotcom_color}")
  local sym=${(U)${${DOTCOM_NAME:-$USERNAME}//[^A-Za-z]/}[1,4]}
  [[ -n $sym ]] || sym=DCOS
  local -a h=($_dotcom_stock_history)
  local -F lo=${h[1]} hi=${h[1]} p
  for p in $h; do
    (( p < lo )) && lo=$p
    (( p > hi )) && hi=$p
  done
  local bars='▁▂▃▄▅▆▇█' line='' tint
  local -i i level
  for (( i = 1; i <= ${#h}; i++ )); do
    if (( hi > lo )); then level=$(( int((h[i] - lo) / (hi - lo) * 7) + 1 )); else level=4; fi
    if (( i > 1 && h[i] < h[i - 1] )); then tint=${c[error]}; else tint=${c[branch]}; fi
    line+="%F{$tint}${bars[level]}%f"
  done
  local -F now=$_dotcom_stock open=$_dotcom_stock_open
  local -F change=$(( (now - open) / open * 100 ))
  local arrow='▲' verdict='a STRONG BUY' cr ps
  (( change < 0 )) && { arrow='▼'; verdict='a strong sell (but buy the dip)'; }
  (( change > 20 )) && verdict='TO THE MOON'
  printf -v ps '%.2f' $now
  printf -v cr '%+.2f' $change
  print
  print -P -- "  %B%F{${c[user]}}\$$sym%f%b  %B%F{${c[text]}}$ps%f%b  %F{$([[ $arrow == ▲ ]] && print ${c[branch]} || print ${c[error]})}$arrow $cr%%%f %F{${c[dim]}}since the opening bell%f"
  print -P -- "  $line"
  local lo_text hi_text
  printf -v lo_text '%.2f' $lo
  printf -v hi_text '%.2f' $hi
  print -P -- "  %F{${c[dim]}}high $hi_text · low $lo_text · ${_dotcom_session_cmds} trade${${${_dotcom_session_cmds}:#1}:+s} · ${_dotcom_session_fails} halt${${${_dotcom_session_fails}:#1}:+s}%f"
  print -P -- "  %F{${c[fg]}}Analysts rate \$$sym ${verdict}.%f"
  print
}

# ---------------------------------------------------------------------------
# Holidays: the calendar of the bubble. DOTCOM_TODAY=MM-DD pretends.
# ---------------------------------------------------------------------------

_dotcom_holiday() {
  local today=$DOTCOM_TODAY
  [[ -n $today ]] || strftime -s today '%m-%d' $EPOCHSECONDS
  case $today in
    12-31) REPLY='Y2K eve: tonight the clocks roll over. Back up everything. Twice.' ;;
    01-01) REPLY='Happy new millennium! The planes are flying and the ATMs work.' ;;
    03-10) REPLY='Happy Nasdaq Peak Day: 5,048.62 on March 10, 2000. It was all downhill from here.' ;;
    04-01) REPLY="April Fools: every error today is 418 I'm a teapot." ;;
    10-09)
      local year
      strftime -s year '%Y' $EPOCHSECONDS
      REPLY="Nasdaq Bottom Day: 1,114 on October 9, 2002. Buy the dip, $(( year - 2002 )) years late."
      ;;
    *) REPLY=''; return 1 ;;
  esac
}

_dotcom_is_april_fools() {
  local today=$DOTCOM_TODAY
  [[ -n $today ]] || strftime -s today '%m-%d' $EPOCHSECONDS
  [[ $today == 04-01 ]]
}

# ---------------------------------------------------------------------------
# dotcom webring: your git projects, joined like it's 1998
# ---------------------------------------------------------------------------

typeset -g _dotcom_webring_cache=${XDG_CACHE_HOME:-$HOME/.cache}/dotcom-os/webring

_dotcom_webring_sites() {
  local -a dirs=(${=DOTCOM_WEBRING_DIRS:-$HOME/Desktop $HOME/Documents $HOME/repos $HOME/Projects $HOME/projects $HOME/code $HOME/src $HOME/dev $HOME/IdeaProjects})
  local d git_dir key="dirs: ${dirs[*]}"
  local -a cached
  reply=()
  # the list is kept for a day, for the same folders; `dotcom webring
  # refresh` rebuilds it
  if [[ $1 != refresh && -r $_dotcom_webring_cache ]] && \
     (( EPOCHSECONDS - $(zstat +mtime $_dotcom_webring_cache 2>/dev/null || print 0) < 86400 )); then
    cached=(${(f)"$(<$_dotcom_webring_cache)"})
    if [[ ${cached[1]} == $key ]] && (( ${#cached} > 1 )); then
      reply=("${(@)cached[2,-1]}")
      return
    fi
  fi
  for d in $dirs; do
    [[ -d $d ]] || continue
    # three levels deep at most, never inside node_modules or a repo's own .git
    for git_dir in ${(f)"$(find $d -maxdepth 4 \( -name node_modules -o -name .Trash \) -prune -o -name .git -print -prune 2>/dev/null)"}; do
      [[ -n $git_dir ]] && reply+=(${git_dir:h:A})
    done
  done
  reply=(${(ou)reply})
  (( ${#reply} )) || return 0   # nothing found: don't keep an empty list
  command mkdir -p ${_dotcom_webring_cache:h}
  print -rl -- $key $reply >| $_dotcom_webring_cache
}

_dotcom_cmd_webring() {
  emulate -L zsh
  setopt no_prompt_subst
  zmodload -F zsh/stat b:zstat 2>/dev/null
  local -A c=("${(@kv)_dotcom_color}")
  local action=${1:-next}
  _dotcom_webring_sites $action
  local -a sites=($reply)
  if (( ! ${#sites} )); then
    _dotcom_fail "no git projects found to make a webring from"
    _dotcom_note "set DOTCOM_WEBRING_DIRS to the folders that hold your projects"
    return 1
  fi

  local here=$(_dotcom_git rev-parse --show-toplevel 2>/dev/null)
  [[ -n $here ]] && here=${here:A}
  local -i at=${sites[(Ie)$here]} n=${#sites} to
  case $action in
    list|refresh)
      print
      local ring_name=${(U)${${DOTCOM_NAME:-$USERNAME}//\%/%%}}
      local -i width=${#n}
      print -P -- "  %B%F{${c[dir]}}THE ${ring_name} WEBRING%f%b  %F{${c[dim]}}$n member${${n:#1}:+s}%f"
      local s
      local -i i=0
      for s in $sites; do
        (( ++i ))
        if [[ $s == $here ]]; then
          print -P -- "  %F{${c[spark]}}▸%f %F{${c[text]}}${(l:width:)i}. ${${s/#$HOME/~}//\%/%%}%f"
        else
          print -P -- "    %F{${c[fg]}}${(l:width:)i}. ${${s/#$HOME/~}//\%/%%}%f"
        fi
      done
      print
      return
      ;;
    next)   to=$(( at % n + 1 )) ;;
    prev)   to=$(( at <= 1 ? n : at - 1 )) ;;
    random) to=$(( RANDOM % n + 1 )); (( n > 1 && to == at )) && to=$(( to % n + 1 )) ;;
    *)
      _dotcom_fail "use: dotcom webring [next | prev | random | list | refresh]"
      return 1
      ;;
  esac

  cd -- ${sites[to]} || return 1
  print -P -- "%F{${c[dim]}}←%f %F{${c[fg]}}prev%f %F{${c[dim]}}|%f %F{${c[fg]}}random%f %F{${c[dim]}}|%f %F{${c[fg]}}next%f %F{${c[dim]}}→   you are visiting%f %B%F{${c[text]}}${${sites[to]:t}//\%/%%}%f%b %F{${c[dim]}}· member $to of $n%f"
  _dotcom_unlock webring
}

# ---------------------------------------------------------------------------
# After every command (called by the prompt)
# ---------------------------------------------------------------------------

_dotcom_mods_after() {
  emulate -L zsh
  setopt no_prompt_subst
  local -i exit_status=$1
  local -a words=(${(z)_dotcom_last_cmd})
  local cmd=${words[1]} hour
  _dotcom_session_cmds+=1
  if (( exit_status == 0 )); then
    _dotcom_fail_streak=0
    [[ $_dotcom_last_cmd == git\ commit* ]] && _dotcom_session_commits+=1
  elif (( exit_status == 130 )); then
    # Ctrl+C means you stopped it, not that it failed
    _dotcom_session_ctrl_c+=1
  else
    _dotcom_fail_streak+=1
    _dotcom_session_fails+=1
    (( exit_status == 127 )) && _dotcom_unlock first-404
    _dotcom_is_april_fools && _dotcom_unlock teapot
  fi

  (( ${_dotcom_last_elapsed%%.*} >= 300 )) && _dotcom_unlock dialup-survivor
  (( _dotcom_session_ctrl_c >= 5 )) && _dotcom_unlock rage-quit
  (( _dotcom_session_fails >= 10 )) && _dotcom_unlock burn-rate
  (( _dotcom_session_cmds >= 100 )) && _dotcom_unlock day-trader
  (( _dotcom_session_commits >= 10 )) && _dotcom_unlock webmaster
  strftime -s hour '%H' $EPOCHSECONDS
  (( 10#$hour >= 2 && 10#$hour < 5 )) && _dotcom_unlock night-owl
  case $_dotcom_last_cmd in
    'dotcom ipo'*)   (( exit_status == 0 )) && _dotcom_unlock ipo ;;
    'dotcom y2k'*)   (( exit_status == 0 )) && _dotcom_unlock y2k-compliant ;;
    'dotcom crash'*) (( exit_status == 0 )) && _dotcom_unlock bubble-burst ;;
  esac
  if [[ ${DOTCOM_CLAUDE:-off} == on ]] && (( $+functions[_dotcom_claude_read_limits] )) && _dotcom_claude_read_limits; then
    (( ${${_dotcom_claude[five_hour]:-0}%%.*} >= 80 || ${${_dotcom_claude[seven_day]:-0}%%.*} >= 80 )) && _dotcom_unlock margin-call
  fi

  (( _dotcom_fail_streak >= 3 )) && { _dotcom_mascot; _dotcom_fail_streak=0; }
  return 0
}

_dotcom_load_trophies
