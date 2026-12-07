# dotcom.os layouts, part two: the themes with a shape of their own.
#   win98 winamp receipt arcade blueprint metro heist spreadsheet
#   vitals mission script weather pill swiss http dialup
# Loaded by dotcom-os.zsh after lib/prompt.zsh.
#
# Each _dotcom_layout_<name> builds PROMPT from what precmd gathered:
# $git, $badges and $err (locals of _dotcom_render). Every theme shows the
# same facts a developer needs: the folder, the branch with ✱ ↑ ↓, the
# Python or Node badge, the clock, and the error of a failed command; how
# long a slow command took is its own line (_dotcom_timer_<name>).
#
# Anything from outside (a folder or branch name, a badge) goes in through a
# variable, never pasted into PROMPT, so a folder called $(something) is
# shown, not run, and a % in it is doubled so it isn't read as a prompt code.
#
# Optional, per layout:
#   _dotcom_timer_<name> <took> <seconds>   draws the slow-command line
#   _dotcom_tick_<name> <failed>            runs once after each command
#   _dotcom_preview_<name>                  the sample in `dotcom theme`
#                                           (colors in $v, flavor in $f)

# ── shared parts ──────────────────────────────────────────────────────────

# Counted for the layouts that number things (receipt, spreadsheet,
# blueprint) or draw a history (vitals): commands run, failures, and the
# last few results (0 worked, 1 failed).
typeset -gi _dotcom_lay_no=0 _dotcom_lay_fails=0
typeset -ga _dotcom_lay_beats=()

_dotcom_lay_tick() {
  (( _dotcom_lay_no++ ))
  (( $1 )) && (( _dotcom_lay_fails++ ))
  _dotcom_lay_beats+=($1)
  (( ${#_dotcom_lay_beats} > 6 )) && shift _dotcom_lay_beats
  (( $+functions[_dotcom_tick_${_dotcom_fl[layout]}] )) && _dotcom_tick_${_dotcom_fl[layout]} $1
  return 0
}

# "main ✱ ↑2 ↓1" without colors, in $REPLY; returns 1 outside a repo
_dotcom_lay_git() {
  REPLY=''
  (( ${#git} )) || return 1
  REPLY='${_dotcom_branch}'
  (( git[2] )) && REPLY+=' ✱'
  (( git[3] )) && REPLY+=" ↑${git[3]}"
  (( git[4] )) && REPLY+=" ↓${git[4]}"
  return 0
}

# The badges (node 22, py app…) joined by $1, in $REPLY; returns 1 if none.
# A narrow window (under 72 columns) leaves them out first, as the classic
# layout does, so the folder, branch and error still fit on their lines.
_dotcom_lay_badges() {
  typeset -ga _dotcom_badge_text=("${(@)${(@V)badges}//\%/%%}")
  REPLY=''
  (( ${COLUMNS:-80} < 72 )) && return 1
  local -i i
  for (( i = 1; i <= ${#badges}; i++ )); do
    (( i > 1 )) && REPLY+=$1
    REPLY+='${_dotcom_badge_text['$i']}'
  done
  [[ -n $REPLY ]]
}

# The folder, as _dotcom_dir_part works it out, without colors, in $REPLY.
# Also sets _dotcom_lay_from: the folders above, without the last slash.
_dotcom_lay_dir() {
  _dotcom_dir_part
  typeset -g _dotcom_lay_from=${_dotcom_dir_parent%/}
  REPLY='${_dotcom_dir_parent}${_dotcom_dir_here}'
}

# The time, 24-hour, in $REPLY; returns 1 with the clock off
_dotcom_lay_clock24() {
  [[ ${DOTCOM_CLOCK:-on} == off ]] && { REPLY=''; return 1; }
  strftime -s REPLY '%H:%M' $EPOCHSECONDS
}

# n copies of a character, in $REPLY
_dotcom_lay_repeat() {
  local out=''
  (( $1 > 0 )) && out=${(pl:$1::$2:)out}
  REPLY=$out
}

# left … right as wide as the window, the gap filled with $3 (a space by
# default) in whatever color is current. With no room, the right side goes.
_dotcom_lay_spread() {
  local left=$1 right=$2 ch=${3:- }
  local -i cols=$(( ${COLUMNS:-80} - 1 )) lw rw gap
  _dotcom_prompt_width "$left"; lw=$REPLY
  _dotcom_prompt_width "$right"; rw=$REPLY
  gap=$(( cols - lw - rw ))
  typeset -gi _dotcom_lay_dropped=0
  if (( gap < 1 )); then
    (( rw )) && _dotcom_lay_dropped=1
    right=''
    gap=$(( cols - lw ))
  fi
  _dotcom_lay_repeat $gap "$ch"
  REPLY="$left$REPLY$right"
}

# left … middle … right, both gaps filled with $4 in color $5
_dotcom_lay_spread3() {
  local -i cols=$(( ${COLUMNS:-80} - 1 )) a m b gap
  local right=$3 f1 f2
  _dotcom_prompt_width "$1"; a=$REPLY
  _dotcom_prompt_width "$2"; m=$REPLY
  _dotcom_prompt_width "$3"; b=$REPLY
  gap=$(( cols - a - m - b ))
  if (( gap < 2 )); then
    right=''
    gap=$(( cols - a - m ))
  fi
  (( gap < 2 )) && gap=2
  _dotcom_lay_repeat $(( gap / 2 )) "$4"; f1=$REPLY
  _dotcom_lay_repeat $(( gap - gap / 2 )) "$4"; f2=$REPLY
  REPLY="$1%F{$5}$f1%f$2%F{$5}$f2%f$right"
}

# Where you type: the theme's mark in its arrow color.
_dotcom_lay_input() {
  typeset -g _dotcom_lay_mark=${_dotcom_fl[arrow]}
  REPLY="%B%F{${_dotcom_color[arrow]}}"'${_dotcom_lay_mark//\%/%%}'"%f%b "
}

# ── win98: every prompt is a window title bar ─────────────────────────────
#    ⊗  Error  dotcom-os has performed an illegal operation: 500 …   OK
#    ▣ dotcom-os/src — main ✱ ↑2  node 22            2:05PM  _  □  ×
#   ►

_dotcom_layout_win98() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local face=${fl[face]} bar=${fl[bar]} dim=${fl[bardim]} p='' title right=''
  if [[ -n $err ]]; then
    # the whole joke when it fits, "illegal operation: …" when it doesn't
    (( ${COLUMNS:-80} < 84 )) && err="illegal operation: ${err#*illegal operation: }"
    _dotcom_lay_spread "%K{#ffffff}%B%F{${fl[alert]}} ⊗ %b%K{$face}%F{#000000}%B  Error  %b${err}" \
      "%K{#dcdcdc} OK %K{$face}"
    p+="%K{$face}%F{#000000}${REPLY}%k%f"$'\n'
  fi
  _dotcom_lay_dir
  title=" ▣ %B$REPLY%b"
  _dotcom_lay_git && title+=" — %F{${fl[barfg]}}$REPLY%F{#ffffff}"
  _dotcom_lay_badges ' · ' && title+="  %F{$dim}$REPLY%F{#ffffff}"
  _dotcom_clock_part && right="%F{$dim}${(U)REPLY} "
  right+="%K{$face}%F{#000000} _ %K{$bar} %K{$face} □ %K{$bar} %K{$face} × %K{$bar}"
  _dotcom_lay_spread "%F{#ffffff}$title" "$right"
  p+="%K{$bar}${REPLY}%k%f"$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_timer_win98() {
  _dotcom_lay_spread " ⌛ Copying files… done.  %B$1%b" ''
  print -P -- "%K{${_dotcom_fl[face]}}%F{#000000}${REPLY}%k%f"
}

_dotcom_preview_win98() {
  REPLY="%K{#000080}%F{#ffffff} ▣ ~/code — main  %K{#c0c0c0}%F{#000000} × %K{$v[1]}%f"
}

# ── winamp: the folder is the track on a green LCD ────────────────────────
#    ■ STOPPED  1. dotcom-os/src  ♫ main ✱ ↑2           500 server error
#     ◀◀  ▶  ❚❚  ■  ▶▶     node 22                                2:05pm
#   ▸▸

_dotcom_layout_winamp() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' left right=''
  if [[ -n $err ]]; then
    left=" %B%F{${c[error]}}■ STOPPED%b"
    right="%F{${c[error]}}${err} "
  else
    left=" %B%F{${c[user]}}▶ PLAYING%b"
  fi
  _dotcom_lay_dir
  left+="  %B%F{${c[dir]}}1. $REPLY%b"
  _dotcom_lay_git && left+="  %F{${c[branch]}}♫ $REPLY"
  _dotcom_lay_spread "$left" "$right"
  local moved=$_dotcom_lay_dropped
  p+="%K{${fl[lcd]}}${REPLY}%k%f"$'\n'
  left="%F{${c[dim]}}  ◀◀  ▶  ❚❚  ■  ▶▶"
  _dotcom_lay_badges ' · ' && left+="     $REPLY"
  right=''
  if (( moved )); then right="%F{${c[error]}}${err} "
  elif _dotcom_clock_part; then right="$REPLY "
  fi
  _dotcom_lay_spread "$left" "$right"
  p+="%K{${fl[lcd2]}}${REPLY}%k%f"$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

# ♪ 3.2s ▮▮▯▯▯▯▯▯ : the meter fills as a command takes longer
_dotcom_timer_winamp() {
  local -A c=("${(@kv)_dotcom_color}")
  local -F secs=$2
  local -i lit=0 i t
  local meter=''
  for t in 3 6 12 30 60 120 300 600; do
    (( secs >= t )) && (( lit++ ))
  done
  for (( i = 1; i <= 8; i++ )); do
    if (( i > lit )); then meter+="%F{${_dotcom_fl[unlit]}}▮"
    elif (( i <= 5 )); then meter+="%F{${c[user]}}▮"
    elif (( i == 6 )); then meter+="%F{${c[spark]}}▮"
    else meter+="%F{${c[error]}}▮"
    fi
  done
  print -P -- "%F{${c[user]}}♪ $1 ${meter}%f"
}

_dotcom_preview_winamp() {
  REPLY="%K{#142014}%F{$v[5]} ▶ 1. ~/code %F{$v[7]}♫ main %K{$v[1]}%f"
}

# ── receipt: a till printout ──────────────────────────────────────────────
#    VOID   item #0042 · 500 server error · no charge
#   #0043  dotcom-os/src ......... main ✱ ↑2 ......... node 22 · 2:05PM
#   $

_dotcom_layout_receipt() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' left mid='' right=''
  local -a tail=()
  if [[ -n $err ]]; then
    p+="%B%K{${c[error]}}%F{${c[bg]}} VOID %k%b%F{${c[error]}}  item #${(l:4::0:)_dotcom_lay_no} · ${err} · no charge%f"$'\n'
  fi
  _dotcom_lay_dir
  left="%F{${c[dim]}}#${(l:4::0:)$(( _dotcom_lay_no + 1 ))}%f  %B%F{${c[dir]}}$REPLY%f%b "
  _dotcom_lay_git && mid=" %F{${c[branch]}}$REPLY%f "
  _dotcom_lay_badges ' · ' && tail+=("$REPLY")
  _dotcom_clock_part && tail+=("${(U)REPLY}")
  (( ${#tail} )) && right=" %F{${c[dim]}}${(j: · :)tail}%f"
  _dotcom_lay_spread3 "$left" "$mid" "$right" '.' "${fl[leader]}"
  p+=$REPLY$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_timer_receipt() {
  _dotcom_lay_spread3 "%F{${_dotcom_color[dim]}}  subtotal%f " '' \
    " %B%F{${_dotcom_color[text]}}$1%f%b" '.' "${_dotcom_fl[leader]}"
  print -P -- "$REPLY"
}

_dotcom_preview_receipt() {
  REPLY="%F{$v[4]}#0043%f %B%F{$v[6]}~/code%b%F{#9a927f} ..... %F{$v[7]}main%f"
}

# ── arcade: score points, lose lives ──────────────────────────────────────
#   1UP 004200   ♥♥♡   STAGE dotcom-os/src   ⚑ main ✱ ↑2   node 22   2:05pm
#   -1 LIFE  500 server error
#   ▶

typeset -gi _dotcom_arcade_score=0 _dotcom_arcade_lives=3 _dotcom_arcade_over=0

_dotcom_tick_arcade() {
  _dotcom_arcade_over=0
  if (( $1 )); then
    (( _dotcom_arcade_lives-- ))
    if (( _dotcom_arcade_lives <= 0 )); then
      _dotcom_arcade_over=1 _dotcom_arcade_lives=3 _dotcom_arcade_score=0
    fi
  else
    (( _dotcom_arcade_score += 100 ))
  fi
}

_dotcom_layout_arcade() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' left right='' full empty
  _dotcom_lay_repeat $_dotcom_arcade_lives ♥; full=$REPLY
  _dotcom_lay_repeat $(( 3 - _dotcom_arcade_lives )) ♡; empty=$REPLY
  left="%B%F{${c[error]}}1UP%b %F{${c[text]}}${(l:6::0:)_dotcom_arcade_score}%f   %F{${c[error]}}$full%F{${fl[lost]}}$empty%f"
  _dotcom_lay_dir
  left+="   %F{${c[branch]}}STAGE%f %B%F{${c[dir]}}$REPLY%f%b"
  _dotcom_lay_git && left+="   %F{${c[branch]}}⚑ $REPLY%f"
  _dotcom_lay_badges ' · ' && left+="   %F{${c[dim]}}$REPLY%f"
  _dotcom_clock_part && right="%F{${c[dim]}}$REPLY%f"
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'
  if [[ -n $err ]]; then
    if (( _dotcom_arcade_over )); then
      p+="%B%F{${c[error]}}GAME OVER%b  ${err}  %F{${c[arrow]}}insert coin to continue%f"$'\n'
    else
      p+="%B%F{${c[error]}}-1 LIFE%b  ${err}%f"$'\n'
    fi
  fi
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_preview_arcade() {
  REPLY="%B%F{$v[10]}1UP%b %F{$v[3]}004200 %F{$v[10]}♥♥♡ %F{$v[7]}STAGE %B%F{$v[6]}code%b%f"
}

# ── blueprint: a technical drawing ────────────────────────────────────────
#   ┌─ dotcom-os/src ─ main ✱ ↑2 ─ node 22 ─────────── DWG 0043 · 2:05pm ─┐
#   │ △ REV A  500 server error                                           │
#   └▶

_dotcom_layout_blueprint() {
  local -A c=("${(@kv)_dotcom_color}")
  local ln=${c[dim]} p='' left right
  _dotcom_lay_dir
  left="%F{$ln}┌─ %B%F{${c[dir]}}$REPLY%b"
  _dotcom_lay_git && left+="%F{$ln} ─ %F{${c[branch]}}$REPLY"
  _dotcom_lay_badges ' · ' && left+="%F{$ln} ─ %F{${c[fg]}}$REPLY"
  left+="%F{$ln} "
  right=" DWG ${(l:4::0:)$(( _dotcom_lay_no + 1 ))}"
  _dotcom_clock_part && right+=" · $REPLY"
  right+=" ─┐%f"
  _dotcom_lay_spread "$left" "$right" '─'
  p+=$REPLY$'\n'
  if [[ -n $err ]]; then
    local -i code=$(( 65 + (_dotcom_lay_fails > 0 ? _dotcom_lay_fails - 1 : 0) % 26 ))
    _dotcom_lay_spread "%F{$ln}│ %B%F{${c[error]}}△ REV ${(#)code}%b  ${err}" "%F{$ln}│%f"
    p+=$REPLY$'\n'
  fi
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

# ├────────── 3.2s ──────────┤ : a dimension line, measuring the command
_dotcom_timer_blueprint() {
  local ln=${_dotcom_color[dim]}
  _dotcom_lay_spread3 "%F{$ln}├" "%F{${_dotcom_color[text]}} $1 " "%F{$ln}┤%f" '─' "$ln"
  print -P -- "$REPLY"
}

_dotcom_preview_blueprint() {
  REPLY="%F{$v[4]}┌─ %B%F{$v[6]}~/code%b%F{$v[4]} ─ %F{$v[7]}main%F{$v[4]} ──┐%f"
}

# ── metro: your path is a subway line ─────────────────────────────────────
#    M  main line  ✱ minor delays  ↑2 waiting to depart     node 22 · 2:05pm
#   ● dotcom-os ━━ ◉ src  ╍╍ ✕ service suspended: 500 server error
#   →

_dotcom_layout_metro() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' left right='' line=${c[branch]} stops='' ch
  local -a tail=()
  local -i i h=0
  if (( ${#git} )); then
    # main, master and trunk ride the theme's line; other branches get a
    # color of their own, the same one every time
    local b=${git[1]}
    if [[ $b != (main|master|trunk) ]]; then
      local -a hues=(${=fl[lines]})
      for (( i = 1; i <= ${#b}; i++ )); do
        ch=${b[i]}
        (( h += #ch ))
      done
      line=${hues[h % ${#hues} + 1]}
    fi
    typeset -g _dotcom_lay_initial=${${(U)${(V)b[1]}}//\%/%%}
  fi
  _dotcom_lay_badges ' · ' && tail+=("$REPLY")
  _dotcom_clock_part && tail+=("$REPLY")
  (( ${#tail} )) && right="%F{${c[dim]}}${(j: · :)tail}%f"
  # the full service notice, or the short one when the window is narrow
  local short
  for short in 0 1; do
    if (( ${#git} )); then
      left="%B%K{$line}%F{${c[bg]}} "'${_dotcom_lay_initial}'" %k%F{$line} "'${_dotcom_branch}'" line%f%b"
      (( git[2] )) && left+="  %F{${c[spark]}}✱${${short:#1}:+ minor delays}%f"
      (( git[3] )) && left+="  %F{${c[dim]}}↑${git[3]}${${short:#1}:+ waiting to depart}%f"
      (( git[4] )) && left+="  %F{${c[dim]}}↓${git[4]}${${short:#1}:+ arriving}%f"
    else
      left="%F{${c[dim]}}off the network%f"
    fi
    _dotcom_prompt_width "$left  $right"
    (( REPLY < ${COLUMNS:-80} )) && break
  done
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'

  # one station per folder; you are at the ringed one
  _dotcom_lay_dir
  typeset -ga _dotcom_lay_stops=("${(@s:/:)_dotcom_dir_parent}")
  _dotcom_lay_stops=(${_dotcom_lay_stops:#})
  for (( i = 1; i <= ${#_dotcom_lay_stops}; i++ )); do
    if [[ ${_dotcom_lay_stops[i]} == '~' ]]; then stops+="%F{${c[dim]}}○%f "
    else stops+="%F{$line}●%f "
    fi
    stops+='${_dotcom_lay_stops['$i']}'" %F{$line}━━%f "
  done
  stops+="%B%F{${c[text]}}◉ "'${_dotcom_dir_here}'"%f%b"
  if [[ -n $err ]]; then
    local cut="%F{${c[error]}}╍╍ ✕ service suspended: ${err}%f"
    _dotcom_prompt_width "$stops  $cut"
    if (( REPLY < ${COLUMNS:-80} )); then stops+="  $cut"
    else stops+=$'\n'"  $cut"
    fi
  fi
  p+=$stops$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_preview_metro() {
  REPLY="%B%K{$v[7]}%F{$v[1]} M %K{$v[1]}%F{$v[7]} main line%b %F{$v[7]}●%f ~ %F{$v[7]}━━ %B%F{$v[3]}◉ code%b%f"
}

# ── heist: ransom-note red, black and white ───────────────────────────────
#   ◣ TARGET [s][r][c] in dotcom-os   ✂ main ✱ ↑2   node 22          2:05pm
#    ALARM TRIPPED ◢ 500 server error
#   ◣

_dotcom_layout_heist() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' left right='' name
  local -i i
  _dotcom_lay_dir
  left="%F{${c[error]}}◣%f%B%K{${fl[chip]}}%F{#ffffff} TARGET %k%f%b "
  # the folder you're in, cut out of mismatched scraps of paper
  name=${_dotcom_dir_here//\%\%/%}
  if (( ${#name} <= 24 )); then
    local -a paper=('#ffffff' "${fl[chip]}" "${fl[scrap]}") ink=("${c[bg]}" '#ffffff' '#ffffff')
    typeset -ga _dotcom_lay_scraps=("${(@s::)name}")
    for (( i = 1; i <= ${#_dotcom_lay_scraps}; i++ )); do
      left+="%B%K{${paper[(i - 1) % 3 + 1]}}%F{${ink[(i - 1) % 3 + 1]}}"'${_dotcom_lay_scraps['$i']//\%/%%}'"%k%f%b"
    done
  else
    left+="%B%F{${c[dir]}}"'${_dotcom_dir_here}'"%f%b"
  fi
  [[ -n $_dotcom_lay_from ]] && left+="%F{${c[dim]}} in "'${_dotcom_lay_from}'"%f"
  _dotcom_lay_git && left+="   %B%F{${c[branch]}}✂ $REPLY%f%b"
  _dotcom_lay_badges ' · ' && left+="   %F{${c[dim]}}$REPLY%f"
  _dotcom_clock_part && right="%F{${c[dim]}}$REPLY%f"
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'
  [[ -n $err ]] && p+="%B%K{#ffffff}%F{${c[bg]}} ALARM TRIPPED %k%F{#ffffff}◢%f %F{${c[error]}}${err}%f%b"$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_preview_heist() {
  REPLY="%F{$v[10]}◣%B%K{#c8101b}%F{#ffffff} TARGET %K{#ffffff}%F{$v[1]}c%K{#c8101b}%F{#ffffff}o%K{#3a3a3a}d%K{#ffffff}%F{$v[1]}e%K{$v[1]}%b %F{$v[7]}✂ main%f"
}

# ── spreadsheet: every prompt is a row of cells ───────────────────────────
#       │ A              │ B          │ C       │ D      │ E
#    43 │ dotcom-os/src  │ main ✱ ↑2  │ node 22 │ 2:05pm │ #VALUE! 500 …
#   fx =

_dotcom_layout_spreadsheet() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local -a cells=() widths=() extra=()
  local head row no letters=ABCDEFGH bar="%F{${fl[grid]}}│%f" errcell='' errrow=''
  local -i i w total
  _dotcom_lay_dir
  cells+=("%B$REPLY%b")
  _dotcom_lay_git && cells+=("$REPLY")
  # the cells that may go when the window is narrow: the clock, then badges
  _dotcom_clock_part && extra+=("$REPLY")
  _dotcom_lay_badges ' · ' && extra=("$REPLY" "${extra[@]}")
  [[ -n $err ]] && errcell="%B%F{${c[error]}}#VALUE! ${err}%f%b"
  no=" $(( _dotcom_lay_no + 1 )) "
  while :; do
    total=$(( ${#no} + 1 ))
    widths=()
    for (( i = 1; i <= ${#cells} + ${#extra} + ${#errcell:+1}; i++ )); do
      if (( i <= ${#cells} )); then _dotcom_prompt_width "${cells[i]}"
      elif (( i <= ${#cells} + ${#extra} )); then _dotcom_prompt_width "${extra[i - ${#cells}]}"
      else _dotcom_prompt_width "$errcell"
      fi
      widths+=($REPLY)
      total+=$(( REPLY + 3 ))
    done
    (( total < ${COLUMNS:-80} )) && break
    if (( ${#extra} )); then extra[-1]=()
    elif [[ -n $errcell ]]; then
      # still too wide: the error gets a row of its own
      errrow=$errcell errcell=''
    else break
    fi
  done
  cells+=("${extra[@]}")
  [[ -n $errcell ]] && cells+=("$errcell")
  _dotcom_lay_repeat ${#no} ' '
  head="%K{${fl[head]}}%F{${c[dim]}}$REPLY%k$bar"
  row="%K{${fl[head]}}%F{${c[dim]}}${no}%k$bar"
  for (( i = 1; i <= ${#cells}; i++ )); do
    w=${widths[i]}
    _dotcom_lay_repeat $(( w - 1 )) ' '
    head+="%K{${fl[head]}}%F{${c[dim]}} ${letters[i]}$REPLY %k$bar"
    if (( i == 1 )); then
      row+="%K{${fl[sel]}}%F{${c[dir]}} ${cells[i]} %k%f$bar"
    elif [[ -n $err && i -eq ${#cells} ]]; then
      row+="%K{${fl[bad]}} ${cells[i]} %k$bar"
    else
      row+=" %F{${c[fg]}}${cells[i]}%f $bar"
    fi
  done
  if [[ -n $errrow ]]; then
    _dotcom_lay_repeat ${#no} ' '
    row+=$'\n'"%K{${fl[head]}}$REPLY%k$bar%K{${fl[bad]}} $errrow %k$bar"
  fi
  _dotcom_lay_input
  PROMPT="$head"$'\n'"$row"$'\n'"$REPLY"
}

_dotcom_preview_spreadsheet() {
  REPLY="%K{#f1f3f4}%F{$v[4]} 43 %K{$v[1]}%F{#80868b}│%K{#d9efe2}%B%F{$v[6]} ~/code %b%K{$v[1]}%F{#80868b}│%F{$v[2]} main %F{#80868b}│%f"
}

# ── vitals: a heart monitor for your machine ──────────────────────────────
#   ♥ ╌╱╲╌╱╲╌╳╌  src in dotcom-os  main ✱ ↑2  node 22                2:05pm
#   CPU 18%  MEM 61%  BAT 82%⚡   ⚠ ARRHYTHMIA 500 server error
#   ♥
#
# CPU, memory and battery are measured in the background at most every 20
# seconds and read from a small file, so they never slow the prompt down.

_dotcom_vitals_file() { REPLY=${_dotcom_config_file:h}/vitals }

# Prints "cpu mem battery charging" (- when unknown). Runs in the background.
_dotcom_vitals_measure() {
  emulate -L zsh
  setopt extended_glob
  local cpu=- mem=- bat=- chg=0 line
  if [[ $OSTYPE == darwin* ]]; then
    local -i n=$(sysctl -n hw.ncpu 2>/dev/null) total=$(sysctl -n hw.memsize 2>/dev/null) page=4096 used=0
    local -F sum=0
    for line in ${(f)"$(ps -A -o %cpu= 2>/dev/null)"}; do (( sum += ${line// /} )); done
    local -i whole
    (( n > 0 )) && { whole=$(( sum / n + 0.5 )); cpu=$whole }
    local vm=$(vm_stat 2>/dev/null)
    [[ $vm == (#b)*'page size of '([0-9]##)* ]] && page=$match[1]
    for line in ${(f)vm}; do
      case $line in
        ('Pages active:'*|'Pages wired down:'*|'Pages occupied by compressor:'*) (( used += ${${line##*:}//[^0-9]/} )) ;;
      esac
    done
    (( total > 0 && used > 0 )) && mem=$(( used * page * 100 / total ))
    local batt=$(pmset -g batt 2>/dev/null)
    [[ $batt == (#b)*[^0-9]([0-9]##)%* ]] && bat=$match[1]
    [[ $batt == *'AC Power'* ]] && chg=1
  else
    local -a load=($(</proc/loadavg)) info=(${(f)"$(</proc/meminfo)"})
    local -i n=$(nproc 2>/dev/null) mt=0 ma=0
    local -i whole
    (( n > 0 )) && { whole=$(( ${load[1]} * 100.0 / n + 0.5 )); cpu=$whole }
    for line in $info; do
      case $line in
        (MemTotal:*) mt=${${line##*:}//[^0-9]/} ;;
        (MemAvailable:*) ma=${${line##*:}//[^0-9]/} ;;
      esac
    done
    (( mt > 0 )) && mem=$(( (mt - ma) * 100 / mt ))
    local b
    for b in /sys/class/power_supply/BAT*(N); do
      bat=$(<$b/capacity)
      [[ $(<$b/status) == (Charging|Full) ]] && chg=1
      break
    done
  fi
  [[ $cpu == <-> ]] && (( cpu > 100 )) && cpu=100
  print -r -- "$cpu $mem $bat $chg"
}

_dotcom_vitals_refresh() {
  (( EPOCHSECONDS - ${_dotcom_vitals_at:-0} < 20 )) && return 0
  typeset -gi _dotcom_vitals_at=$EPOCHSECONDS
  _dotcom_vitals_file
  local file=$REPLY
  command mkdir -p ${file:h} 2>/dev/null
  { _dotcom_vitals_measure >| $file.$$ && command mv -f $file.$$ $file } &>/dev/null &!
}

_dotcom_layout_vitals() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' left right='' trace="%F{${c[arrow]}}╌" beat read=''
  _dotcom_vitals_refresh
  for beat in $_dotcom_lay_beats; do
    if (( beat )); then trace+="%F{${c[error]}}╳%F{${c[arrow]}}╌"
    else trace+="╱╲╌"
    fi
  done
  left="%B%F{${c[arrow]}}♥%b $trace%f  "
  _dotcom_lay_dir
  left+="%B%F{${c[dir]}}"'${_dotcom_dir_here}'"%f%b"
  [[ -n $_dotcom_lay_from ]] && left+="%F{${c[dim]}} in "'${_dotcom_lay_from}'"%f"
  _dotcom_lay_git && left+="  %F{${c[branch]}}$REPLY%f"
  _dotcom_lay_badges ' · ' && left+="  %F{${c[dim]}}$REPLY%f"
  _dotcom_clock_part && right="%F{${c[dim]}}$REPLY%f"
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'
  # the readings, as last measured
  _dotcom_vitals_file
  local -a m=()
  [[ -r $REPLY ]] && m=(${=$(<$REPLY)})
  if (( ${#m} == 4 )); then
    [[ ${m[1]} != - ]] && read+="CPU ${m[1]}%%  "
    [[ ${m[2]} != - ]] && read+="MEM ${m[2]}%%  "
    [[ ${m[3]} != - ]] && read+="BAT ${m[3]}%%${${(M)m[4]:#1}:+⚡}  "
  fi
  [[ -n $read ]] && read="%F{${fl[meters]}}${read%  }%f"
  if [[ -n $err ]]; then
    [[ -n $read ]] && read+='   '
    read+="%B%F{${c[error]}}⚠ ARRHYTHMIA%b ${err}%f"
  fi
  [[ -n $read ]] && p+=$read$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_preview_vitals() {
  REPLY="%B%F{$v[9]}♥%b ╌╱╲╌╱╲╌  %B%F{$v[6]}code%b  %F{$v[7]}main  %F{#ffc857}CPU 18%%%f"
}

# ── mission control: every command is a launch ────────────────────────────
#   MISSION dotcom-os │ STAGE src │ VEHICLE main ✱ ↑2 │ node 22       14:05
#    ABORT   exit 500 · server error
#   ▸

_dotcom_layout_mission() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local sep="%F{${fl[rule]}} │ %f" p='' left right='' full mission stage
  _dotcom_lay_dir
  full="${_dotcom_dir_parent}${_dotcom_dir_here}"
  if [[ -n $_dotcom_repo_root && $_dotcom_repo_root != $HOME ]]; then
    # the repo is the mission; where you are inside it is the stage
    mission=${${(V)_dotcom_repo_root:t}//\%/%%}
    stage=${full#"$mission"}
    stage=${stage#/}
    [[ -n $stage ]] || stage=base
  else
    # no repo, no mission: just where you are
    mission='' stage=$full
  fi
  typeset -g _dotcom_lay_mission=$mission _dotcom_lay_stage=$stage
  left=''
  [[ -n $mission ]] && left="%F{${c[dim]}}MISSION%f %B%F{${c[text]}}"'${_dotcom_lay_mission}'"%f%b$sep"
  left+="%F{${c[dim]}}STAGE%f %B%F{${c[dir]}}"'${_dotcom_lay_stage}'"%f%b"
  _dotcom_lay_git && left+="$sep%F{${c[dim]}}VEHICLE%f %F{${c[branch]}}$REPLY%f"
  _dotcom_lay_badges ' · ' && left+="$sep%F{${c[fg]}}$REPLY%f"
  _dotcom_lay_clock24 && right="%F{${c[dim]}}$REPLY%f"
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'
  [[ -n $err ]] && p+="%B%K{${fl[abort]}}%F{#ffffff} ABORT %k%f%b  %F{${c[error]}}${err}%f"$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_preview_mission() {
  REPLY="%F{$v[4]}MISSION %B%F{$v[3]}code%b%F{#56658a} │ %F{$v[4]}VEHICLE %F{$v[7]}main%f"
}

# ── script: your session is a screenplay ──────────────────────────────────
#   INT. DOTCOM-OS/SRC — MAIN ✱ ↑2 — DAY                  node 22 · 2:05pm
#   The command fails: 500 server error. Silence.
#   YOU:

_dotcom_layout_script() {
  local -A c=("${(@kv)_dotcom_color}")
  local p='' left right='' when=DAY
  local -a tail=()
  local -i hour
  strftime -s hour '%H' $EPOCHSECONDS
  hour=$(( 10#$hour ))
  (( hour < 6 || hour >= 19 )) && when=NIGHT
  _dotcom_lay_dir
  local full="${_dotcom_dir_parent}${_dotcom_dir_here}"
  typeset -g _dotcom_lay_scene=${(U)full}
  left="%B%F{${c[text]}}INT. "'${_dotcom_lay_scene}'
  if (( ${#git} )); then
    typeset -g _dotcom_lay_reel=${(U)_dotcom_branch}
    left+=' — ${_dotcom_lay_reel}'
    (( git[2] )) && left+=' ✱'
    (( git[3] )) && left+=" ↑${git[3]}"
    (( git[4] )) && left+=" ↓${git[4]}"
  fi
  left+=" — $when%f%b"
  _dotcom_lay_badges ' · ' && tail+=("$REPLY")
  _dotcom_clock_part && tail+=("$REPLY")
  (( ${#tail} )) && right="%F{${c[dim]}}${(j: · :)tail}%f"
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'
  [[ -n $err ]] && p+="%F{${c[error]}}${err}%f"$'\n'
  # you speak your lines; by name when the prompt shows one
  if _dotcom_show_name; then
    typeset -g _dotcom_lay_cast="${(U)_dotcom_name}:"
    p+="%B%F{${c[arrow]}}"'${_dotcom_lay_cast}'"%f%b "
    PROMPT=$p
  else
    _dotcom_lay_input
    PROMPT=$p$REPLY
  fi
}

_dotcom_preview_script() {
  REPLY="%B%F{$v[3]}INT. ~/CODE — MAIN — DAY%b %F{$v[9]}YOU:%f"
}

# ── weather: a forecast for your repo ─────────────────────────────────────
#   ϟ src in dotcom-os   ☁ main ✱ cloudy   ↑2 front moving out   2:05pm
#   ⚠ storm warning: 500 server error
#   ›

_dotcom_layout_weather() {
  local -A c=("${(@kv)_dotcom_color}")
  local p='' left right='' sky
  local -a tail=()
  if [[ -n $err ]]; then sky="%B%F{${c[error]}}ϟ%b"
  elif (( ${#git} && git[2] )); then sky="%F{${c[fg]}}☁"
  else sky="%F{${c[spark]}}☼"
  fi
  _dotcom_lay_dir
  _dotcom_lay_badges ' · ' && tail+=("$REPLY")
  _dotcom_clock_part && tail+=("$REPLY")
  (( ${#tail} )) && right="%F{${c[dim]}}${(j: · :)tail}%f"
  # the full forecast, or the short one when the window is narrow
  local short
  for short in 0 1; do
    left="$sky%f %B%F{${c[dir]}}"'${_dotcom_dir_here}'"%f%b"
    [[ -n $_dotcom_lay_from ]] && left+="%F{${c[dim]}} in "'${_dotcom_lay_from}'"%f"
    if (( ${#git} )); then
      if (( git[2] )); then left+="   %F{${c[branch]}}"'${_dotcom_branch}'" ✱%F{${c[dim]}}${${short:#1}:+ cloudy}%f"
      else left+="   %F{${c[branch]}}"'${_dotcom_branch}'"%F{${c[dim]}}${${short:#1}:+ clear}%f"
      fi
      (( git[3] )) && left+="   %F{${c[arrow]}}↑${git[3]}${${short:#1}:+ front moving out}%f"
      (( git[4] )) && left+="   %F{${c[arrow]}}↓${git[4]}${${short:#1}:+ rain coming in}%f"
    fi
    _dotcom_prompt_width "$left  $right"
    (( REPLY < ${COLUMNS:-80} )) && break
  done
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'
  [[ -n $err ]] && p+="%B%F{${c[error]}}⚠ storm warning%b: ${err}%f"$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_preview_weather() {
  REPLY="%F{$v[8]}☼%f %B%F{$v[6]}code%b   %F{$v[7]}☼ main%F{$v[4]} clear%f"
}

# ── pill: one soft tag per fact ───────────────────────────────────────────
#    src   dotcom-os   main ✱ ↑2   node 22   ✕ 500 server error     2:05pm
#   ❯

_dotcom_layout_pill() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' left right=''
  local -i i
  _dotcom_lay_dir
  left="%B%K{${c[dir]}}%F{${c[bg]}} "'${_dotcom_dir_here}'" %k%f%b"
  [[ -n $_dotcom_lay_from ]] && left+=" %K{${fl[chip]}}%F{${c[fg]}} "'${_dotcom_lay_from}'" %k%f"
  _dotcom_lay_git && left+=" %K{${fl[gitchip]}}%F{${c[branch]}} $REPLY %k%f"
  typeset -ga _dotcom_badge_text=("${(@)${(@V)badges}//\%/%%}")
  (( ${COLUMNS:-80} < 72 )) || for (( i = 1; i <= ${#badges}; i++ )); do
    left+=" %K{${fl[badgechip]}}%F{${fl[badgefg]}} "'${_dotcom_badge_text['$i']}'" %k%f"
  done
  [[ -n $err ]] && left+=" %B%K{${fl[errchip]}}%F{${c[error]}} ✕ ${err} %k%f%b"
  _dotcom_clock_part && right="%F{${c[dim]}}$REPLY%f"
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_timer_pill() {
  print -P -- "%K{${_dotcom_fl[chip]}}%F{${_dotcom_color[text]}} ⏱ $1 %k%f"
}

_dotcom_preview_pill() {
  REPLY="%B%K{$v[6]}%F{$v[1]} code %K{$v[1]}%b %K{#1f2e26}%F{$v[7]} main %K{$v[1]} %K{#1d2638}%F{#93c5fd} node 22 %K{$v[1]}%f"
}

# ── swiss: labels, a rule and one red ─────────────────────────────────────
#   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
#   DIR dotcom-os/src   GIT main ✱ ↑2   RUN node 22   EXIT 500 server error  14:05
#   →

_dotcom_layout_swiss() {
  local -A c=("${(@kv)_dotcom_color}")
  local p='' left right='' dim=${c[dim]}
  _dotcom_lay_spread "%F{${c[fg]}}" '' '━'
  p+="$REPLY%f"$'\n'
  _dotcom_lay_clock24 && right="%F{$dim}$REPLY%f"
  # three spaces between facts, two when the window is narrow
  local gap
  for gap in '   ' '  '; do
    _dotcom_lay_dir
    left="%F{$dim}DIR%f %B%F{${c[dir]}}$REPLY%f%b"
    _dotcom_lay_git && left+="$gap%F{$dim}GIT%f %F{${c[branch]}}$REPLY%f"
    _dotcom_lay_badges ' · ' && left+="$gap%F{$dim}RUN%f %F{${c[fg]}}$REPLY%f"
    [[ -n $err ]] && left+="$gap%F{$dim}EXIT%f %B%F{${c[error]}}${err}%f%b"
    _dotcom_prompt_width "$left  $right"
    (( REPLY < ${COLUMNS:-80} )) && break
  done
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_preview_swiss() {
  REPLY="%F{$v[4]}DIR %B%F{$v[6]}~/code%b   %F{$v[4]}GIT %F{$v[7]}main%f"
}

# ── http: every prompt is a server response ───────────────────────────────
#   < HTTP/1.1 500 server error                               Date: 2:05pm
#   < Location: dotcom-os/src  < Branch: main ✱ ↑2  < X-Runtime: node 22
#   > GET

_dotcom_layout_http() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' left right='' dim=${c[dim]}
  if [[ -n $err ]]; then left="%F{$dim}< HTTP/1.1 %B%F{${c[error]}}${err}%b%f"
  else left="%F{$dim}< HTTP/1.1 %F{${fl[ok]}}200 OK%f"
  fi
  _dotcom_clock_part && right="%F{$dim}Date: $REPLY%f"
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'
  _dotcom_lay_dir
  left="%F{$dim}< Location:%f %B%F{${c[dir]}}$REPLY%f%b"
  _dotcom_lay_git && left+="  %F{$dim}< Branch:%f %F{${c[branch]}}$REPLY%f"
  _dotcom_lay_badges ' · ' && left+="  %F{$dim}< X-Runtime:%f %F{${c[fg]}}$REPLY%f"
  p+=$left$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

_dotcom_preview_http() {
  REPLY="%F{$v[4]}< HTTP/1.1 %F{#9ece6a}200 OK %F{$v[4]}< Location: %B%F{$v[6]}~/code%b%f"
}

# ── dialup: modem lights for git ──────────────────────────────────────────
#   ● SD  ○ RD  ○ CD   src in dotcom-os   main ✱ ↑2   node 22       2:05pm
#   NO CARRIER  500 server error
#   ATDT
#
# SD (send data) is lit while you have commits to push, RD (receive data)
# while there are commits to pull, CD (carrier detect) while all is well.

_dotcom_layout_dialup() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' left right=''
  local -i sd=0 rd=0 cd=1
  (( ${#git} )) && { (( git[3] )) && sd=1; (( git[4] )) && rd=1 }
  [[ -n $err ]] && cd=0
  _dotcom_lay_led $sd SD; left="$REPLY  "
  _dotcom_lay_led $rd RD; left+="$REPLY  "
  _dotcom_lay_led $cd CD; left+="$REPLY   "
  _dotcom_lay_dir
  left+="%B%F{${c[dir]}}"'${_dotcom_dir_here}'"%f%b"
  [[ -n $_dotcom_lay_from ]] && left+="%F{${c[dim]}} in "'${_dotcom_lay_from}'"%f"
  _dotcom_lay_git && left+="   %F{${c[branch]}}$REPLY%f"
  _dotcom_lay_badges ' · ' && left+="   %F{${c[dim]}}$REPLY%f"
  _dotcom_clock_part && right="%F{${c[dim]}}$REPLY%f"
  _dotcom_lay_spread "$left" "$right"
  p+=$REPLY$'\n'
  [[ -n $err ]] && p+="%B%F{${c[error]}}NO CARRIER%b  ${err}%f"$'\n'
  _dotcom_lay_input
  PROMPT=$p$REPLY
}

# one modem light: lit or not ($1), with its label ($2)
_dotcom_lay_led() {
  if (( $1 )); then REPLY="%B%F{${_dotcom_fl[lit]}}● $2%b%f"
  else REPLY="%F{${_dotcom_fl[unlit]}}○ $2%f"
  fi
}

_dotcom_preview_dialup() {
  REPLY="%B%F{#ffb000}● SD%b %F{#868ea2}○ RD %B%F{#ffb000}● CD%b  %B%F{$v[6]}code%b  %F{$v[7]}main%f"
}
