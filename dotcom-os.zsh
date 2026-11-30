# dotcom.os
# A zsh prompt straight out of the 2000 tech boom.
#
# Load it from your ~/.zshrc:
#   source /path/to/dotcom-os/dotcom-os.zsh

# Nothing to do for scripts and other non-interactive shells.
[[ -o interactive ]] || return 0

# macOS and Linux only; Windows shells like Git Bash and Cygwin aren't supported.
if [[ $OSTYPE == (cygwin|msys)* ]]; then
  print -u2 -- "dotcom.os runs on macOS and Linux, not Windows, so it isn't loading here."
  return 0
fi

autoload -Uz add-zsh-hook
zmodload zsh/datetime   # $EPOCHREALTIME and strftime: timer, clock, auto theme
setopt prompt_subst

# Where this file lives: ~/.dotcom-os once installed, or your clone.
typeset -g _dotcom_dir=${${(%):-%x}:A:h}

# ---------------------------------------------------------------------------
# Settings
#
# `dotcom theme`, `dotcom banner` and friends save your choices here.
# Anything you set in ~/.zshrc before sourcing this file wins over it.
# ---------------------------------------------------------------------------

typeset -g _dotcom_config_file=${XDG_CONFIG_HOME:-$HOME/.config}/dotcom-os/config
typeset -ga _dotcom_config_keys=(
  DOTCOM_THEME DOTCOM_BANNER DOTCOM_ANIMATION DOTCOM_NAME DOTCOM_NOT_FOUND
  DOTCOM_TIMER DOTCOM_CLOCK DOTCOM_TRANSIENT DOTCOM_GIT_STATUS DOTCOM_BADGES
  DOTCOM_BANNER_STYLE DOTCOM_HEADLINES DOTCOM_STATS
  DOTCOM_SOUND DOTCOM_NOTIFY DOTCOM_SCREENSAVER DOTCOM_THEME_DAY DOTCOM_THEME_NIGHT
  DOTCOM_SCREENSAVER_STYLE DOTCOM_CLAUDE DOTCOM_ACHIEVEMENTS DOTCOM_MASCOT
)

_dotcom_read_config() {
  # remember which settings ~/.zshrc already chose
  typeset -ga _dotcom_preset=()
  local key
  for key in $_dotcom_config_keys; do
    [[ -n ${(P)key} ]] && _dotcom_preset+=($key)
  done

  [[ -r $_dotcom_config_file ]] || return 0

  # read KEY=value lines; the file is never run as code
  local line value
  while IFS= read -r line; do
    [[ $line == DOTCOM_*=* ]] || continue
    key=${line%%=*}
    value=${line#*=}
    (( ${_dotcom_config_keys[(Ie)$key]} )) || continue
    (( ${_dotcom_preset[(Ie)$key]} )) && continue
    typeset -g "$key=$value"
  done < $_dotcom_config_file
}

# Saves KEY=value to the settings file; an empty value removes the key.
_dotcom_config_set() {
  local key=$1 value=${2//$'\n'/}
  local -a lines=()
  mkdir -p ${_dotcom_config_file:h}
  [[ -r $_dotcom_config_file ]] && lines=("${(@f)$(<$_dotcom_config_file)}")
  lines=(${lines:#$key=*})
  [[ -n $value ]] && lines+=("$key=$value")
  print -rl -- $lines > $_dotcom_config_file
}

_dotcom_read_config

# ---------------------------------------------------------------------------
# Colors
#
# The colors come from a theme (see themes.zsh, or run `dotcom theme`).
# Terminals with 24-bit color get them exactly. Anywhere else zsh picks the
# closest of the 256 standard colors. Single colors can be overridden in
# ~/.zshrc before this file is sourced, e.g.
#   DOTCOM_COLOR_DIR='#ffb86b'
# ---------------------------------------------------------------------------

_dotcom_has_truecolor() {
  if [[ -n $DOTCOM_TRUECOLOR ]]; then
    [[ $DOTCOM_TRUECOLOR == (1|on|yes|true) ]]
    return
  fi
  [[ $COLORTERM == (truecolor|24bit) ]] && return 0
  # Terminal.app supports 24-bit color from macOS 26 on (version 460+),
  # but doesn't set COLORTERM.
  [[ $TERM_PROGRAM == Apple_Terminal && ${TERM_PROGRAM_VERSION%%.*} -ge 460 ]] && return 0
  return 1
}

if _dotcom_has_truecolor; then
  typeset -g _dotcom_color_mode=truecolor
else
  typeset -g _dotcom_color_mode=256
  zmodload zsh/nearcolor 2>/dev/null
fi

source "$_dotcom_dir/themes.zsh"
_dotcom_apply_colors
_dotcom_sync_terminal_profile

autoload -Uz add-zle-hook-widget

# ---------------------------------------------------------------------------
# Git: branch, unsaved changes and "uploads"
#
#   ⎇ main ✱ ↑2 ↓1   = changes not committed, 2 commits to push, 1 to pull
#
# One `git status` call gives all of it, in $reply: branch dirty ahead behind.
# DOTCOM_GIT_STATUS=off shows only the branch (faster in huge repos).
# ---------------------------------------------------------------------------

_dotcom_git_info() {
  reply=()
  local out line head='' oid='' ab
  local -i dirty=0 ahead=0 behind=0

  if [[ ${DOTCOM_GIT_STATUS:-on} == off ]]; then
    head=$(git symbolic-ref --quiet --short HEAD 2>/dev/null ||
           git rev-parse --short HEAD 2>/dev/null) || return 1
    reply=($head 0 0 0)
    return 0
  fi

  out=$(git status --porcelain=v2 --branch 2>/dev/null) || return 1
  for line in ${(f)out}; do
    case $line in
      '# branch.head '*) head=${line#\# branch.head } ;;
      '# branch.oid '*)  oid=${line#\# branch.oid } ;;
      '# branch.ab '*)
        ab=${line#\# branch.ab }
        ahead=${${ab%% *}#+}
        behind=${${ab##* }#-}
        ;;
      '#'*) ;;
      *) dirty=1 ;;
    esac
  done
  [[ $head == '(detached)' ]] && head=${oid[1,7]}
  [[ -n $head ]] || return 1
  reply=($head $dirty $ahead $behind)
}

# ---------------------------------------------------------------------------
# Language badges: the active Python environment, and the Node version in
# folders with a package.json. DOTCOM_BADGES=off hides them.
# ---------------------------------------------------------------------------

export VIRTUAL_ENV_DISABLE_PROMPT=1   # we show the venv ourselves

_dotcom_badges() {
  reply=()
  [[ ${DOTCOM_BADGES:-on} == off ]] && return

  if [[ -n $VIRTUAL_ENV ]]; then
    local venv=${VIRTUAL_ENV:t}
    # a venv called .venv or venv is named after its project folder
    [[ $venv == (.venv|venv|env|.env) ]] && venv=${VIRTUAL_ENV:h:t}
    reply+=("py $venv")
  elif [[ -n $CONDA_DEFAULT_ENV && $CONDA_DEFAULT_ENV != base ]]; then
    reply+=("py $CONDA_DEFAULT_ENV")
  fi

  if [[ -f package.json && -n ${commands[node]} ]]; then
    # `node -v` only runs again when a different node is on the PATH
    if [[ $_dotcom_node_bin != ${commands[node]} ]]; then
      typeset -g _dotcom_node_bin=${commands[node]}
      local v=$(node -v 2>/dev/null)
      v=${v#v}
      typeset -g _dotcom_node_version=${v%.*}
    fi
    [[ -n $_dotcom_node_version ]] && reply+=("node $_dotcom_node_version")
  fi

  (( $+functions[_dotcom_claude_badge] )) && _dotcom_claude_badge && reply+=("$REPLY")
}

# ---------------------------------------------------------------------------
# Download timer
#
#   ⏱ downloaded in 42.0s @ 56k
#
# Shown after any command that took DOTCOM_TIMER_MIN seconds or more (3).
# ---------------------------------------------------------------------------

_dotcom_format_duration() {
  local -F secs=$1
  local -i whole=$secs
  if (( secs < 60 )); then
    REPLY=$(printf '%.1fs' $secs)
  elif (( whole < 3600 )); then
    REPLY=$(printf '%dm %02ds' $(( whole / 60 )) $(( whole % 60 )))
  else
    REPLY=$(printf '%dh %02dm' $(( whole / 3600 )) $(( whole % 3600 / 60 )))
  fi
}

# ---------------------------------------------------------------------------
# Prompt
#
#   ●●● you » ~/Desktop » ⎇ main ✱ ↑2 » py app ✦  ✖ 404 not found
#   ➜                                                        2:05pm
# ---------------------------------------------------------------------------

_dotcom_precmd() {
  local last_status=$?
  _dotcom_auto_theme_tick
  local -A c=("${(@kv)_dotcom_color}")

  # How long the last command took. Pressing Enter on an empty line
  # doesn't run preexec, so nothing is timed then.
  local -F elapsed=0
  if (( ${_dotcom_cmd_start:-0} )); then
    elapsed=$(( EPOCHREALTIME - _dotcom_cmd_start ))
    typeset -gF _dotcom_cmd_start=0
  fi
  typeset -gF _dotcom_last_elapsed=$elapsed
  typeset -gi _dotcom_last_status=$last_status

  if [[ ${DOTCOM_TIMER:-on} != off ]] && (( elapsed >= ${DOTCOM_TIMER_MIN:-3} )); then
    _dotcom_format_duration $elapsed
    _dotcom_fill "${_dotcom_fl[timer]}" t "%F{${c[text]}}$REPLY%F{${c[dim]}}"
    print -P -- "%F{${c[dim]}}${REPLY}%f"
  fi

  # let the extras (notifications, your stock) react to the finished command
  (( $+functions[_dotcom_after_command] )) && _dotcom_after_command
  if (( elapsed > 0 )); then
    _dotcom_stock_tick $last_status
    (( $+functions[_dotcom_mods_after] )) && _dotcom_mods_after $last_status
  fi

  # A blank line between commands, but not above the very first prompt.
  if [[ -n $_dotcom_spaced ]]; then
    print
  else
    typeset -g _dotcom_spaced=1
  fi

  # the parts every layout picks from
  typeset -g _dotcom_name=${${DOTCOM_NAME:-$USERNAME}//\%/%%}
  local -a git=()
  if _dotcom_git_info; then
    git=("${reply[@]}")
    # The branch name goes in through a variable, never pasted into PROMPT,
    # so a branch called `$(something)` is shown, not run. % is doubled so
    # it isn't read as a prompt code either.
    typeset -g _dotcom_branch=${git[1]//\%/%%}
  fi
  _dotcom_badges
  local -a badges=("${reply[@]}")
  local err=''
  if (( last_status != 0 )); then
    _dotcom_http_status $last_status "$_dotcom_last_cmd"
    _dotcom_fill "${_dotcom_fl[err]}" code "${reply[1]}" text "${reply[2]}"
    err=${REPLY//\%/%%}
    [[ -n $DOTCOM_SHOW_EXIT_CODE ]] && err+=" (exit ${last_status})"
  fi

  RPROMPT=''
  _dotcom_layout_${_dotcom_fl[layout]}
}

# Your name, in rainbow letters when the theme asks for it.
_dotcom_name_part() {
  local -A c=("${(@kv)_dotcom_color}")
  if (( _dotcom_fl[rainbow] )); then
    local name=${${DOTCOM_NAME:-$USERNAME}//[^A-Za-z0-9._ -]/} out=''
    local -a hues=(${c[user]} ${c[dir]} ${c[branch]} ${c[spark]} ${c[error]} ${c[arrow]})
    local -i i
    for (( i = 1; i <= ${#name}; i++ )); do
      out+="%F{${hues[$(( (i - 1) % ${#hues} + 1 ))]}}${name[i]}"
    done
    REPLY="%B${out}%f%b"
  else
    REPLY="%B%F{${c[user]}}"'${_dotcom_name}'"%f%b"
  fi
}

# Git: "⎇ main ✱ ↑2 ↓1" in the theme's colors ($1 = icon).
_dotcom_git_part() {
  local -A c=("${(@kv)_dotcom_color}")
  REPLY=''
  (( ${#git} )) || return 1
  REPLY="%F{${c[branch]}}${1:+$1 }"'${_dotcom_branch}'"%f"
  (( git[2] )) && REPLY+=" %F{${c[spark]}}✱%f"
  (( git[3] )) && REPLY+=" %F{${c[branch]}}↑${git[3]}%f"
  (( git[4] )) && REPLY+=" %F{${c[error]}}↓${git[4]}%f"
  return 0
}

_dotcom_clock_part() {
  [[ ${DOTCOM_CLOCK:-on} == off ]] && { REPLY=''; return 1; }
  local now
  strftime -s now '%l:%M%p' $EPOCHSECONDS
  REPLY=${(L)${now## }}
}

# ── layout: twoline (the classic) ─────────────────────────────────────────
#   ●●● you » ~/Desktop » ⎇ main ✱ ↑2 » py app ✦  ✖ 404 not found
#   ➜                                                        2:05pm

_dotcom_layout_twoline() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' sep=" %F{${c[dim]}}${fl[sep]}%f " badge

  if [[ -n ${fl[greet]} ]]; then
    _dotcom_name_part
    _dotcom_fill "${fl[greet]}" name "$REPLY%F{${c[branch]}}"
    p+="%F{${c[branch]}}${REPLY}%f"
  else
    local d=${fl[dots]}
    p+="%F{${c[error]}}${d[1]}%F{${c[dir]}}${d[2]}%F{${c[branch]}}${d[3]}%f "
    _dotcom_name_part
    p+=$REPLY
  fi
  p+="${sep}%F{${c[dir]}}%~%f"
  _dotcom_git_part ⎇ && p+="${sep}${REPLY}"
  for badge in $badges; do
    p+="${sep}%F{${c[text]}}${badge//\%/%%}%f"
  done
  [[ -n ${fl[spark]} ]] && p+=" %F{${c[spark]}}${fl[spark]}%f"
  [[ -n $err ]] && p+="  %B%F{${c[error]}}${err}%f%b"
  p+=$'\n'"%B%F{${c[arrow]}}${fl[arrow]}%f%b "

  PROMPT=$p
  _dotcom_clock_part && RPROMPT="%F{${c[dim]}}${REPLY}%f"
}

# ── layout: chat (irc) ────────────────────────────────────────────────────
#   -!- 404 not found
#   [14:05] <shriyash@Desktop(main)>

_dotcom_layout_chat() {
  local -A c=("${(@kv)_dotcom_color}")
  local p=''
  [[ -n $err ]] && p+="%F{${c[error]}}${err}%f"$'\n'
  p+="%F{${c[dim]}}[%D{%H:%M}]%f %F{${c[dim]}}<%f"
  _dotcom_name_part
  p+="${REPLY}%F{${c[dim]}}@%f%F{${c[dir]}}%1~%f"
  _dotcom_git_part '' && p+="%F{${c[dim]}}(%f${REPLY}%F{${c[dim]}})%f"
  p+="%F{${c[dim]}}>%f "
  PROMPT=$p
}

# ── layout: dos (the beige office PC) ─────────────────────────────────────
#   Bad command or file name (404)
#   C:\USERS\SHRIYASH\DESKTOP [MAIN]>

_dotcom_layout_dos() {
  local -A c=("${(@kv)_dotcom_color}")
  local where=$PWD
  if [[ $where == $HOME* ]]; then
    where="/USERS/${${DOTCOM_NAME:-$USERNAME}//[^A-Za-z0-9._-]/}${where#$HOME}"
  fi
  typeset -g _dotcom_dospath=${(U)${${where//\//\\}//\%/%%}}
  local p=''
  [[ -n $err ]] && p+="%F{${c[error]}}${err}%f"$'\n'
  p+="%F{${c[text]}}C:"'${_dotcom_dospath}'"%f"
  if (( ${#git} )); then
    typeset -g _dotcom_dosbranch=${(U)_dotcom_branch}
    p+=" %F{${c[branch]}}["'${_dotcom_dosbranch}'"]%f"
  fi
  p+="%F{${c[text]}}>%f"
  PROMPT=$p
}

# ── layout: quote (you are a stock) ───────────────────────────────────────
#   $SHRI 104.20 ▲ +4.20% │ ~/Desktop │ main ✱ │ 2:05pm
#   »

_dotcom_layout_quote() {
  local -A c=("${(@kv)_dotcom_color}")
  local sym=${(U)${${DOTCOM_NAME:-$USERNAME}//[^A-Za-z]/}[1,4]}
  [[ -n $sym ]] || sym=DCOS
  local -F price=${_dotcom_stock:-100} open=${_dotcom_stock_open:-100}
  local -F change=$(( (price - open) / open * 100 ))
  local arrow='▲' tint=${c[branch]} price_text change_text
  (( change < 0 )) && { arrow='▼'; tint=${c[error]}; }
  printf -v price_text '%.2f' $price
  printf -v change_text '%+.2f' $change
  local bar=" %F{${c[dim]}}│%f "
  # through a variable, so prompt_subst never reads $SHRI as a variable
  typeset -g _dotcom_sym="\$${sym}"
  local p="%B%F{${c[user]}}"'${_dotcom_sym}'"%f%b %F{${c[text]}}${price_text}%f %F{$tint}${arrow} ${change_text}%%%f"
  p+="${bar}%F{${c[dir]}}%~%f"
  _dotcom_git_part '' && p+="${bar}${REPLY}"
  _dotcom_clock_part && p+="${bar}%F{${c[dim]}}${REPLY}%f"
  [[ -n $err ]] && p+="  %B%F{${c[error]}}${err}%f%b"
  p+=$'\n'"%F{${c[arrow]}}»%f "
  PROMPT=$p
}

# ── layout: pager (1997 beeper LCD) ───────────────────────────────────────
#   ▣ 2:05P SHRIYASH ~/DESKTOP [MAIN]  PAGE FAILED 911 (404)
#   >

_dotcom_layout_pager() {
  local -A c=("${(@kv)_dotcom_color}")
  local now
  strftime -s now '%l:%M%p' $EPOCHSECONDS
  now=${${now## }%M}
  typeset -g _dotcom_pgpath=${(U)${${PWD/#$HOME/\~}//\%/%%}}
  typeset -g _dotcom_pgname=${(U)_dotcom_name}
  local p="%F{${c[dim]}}▣%f %F{${c[text]}}${now}%f %B%F{${c[user]}}"'${_dotcom_pgname}'"%f%b %F{${c[dir]}}"'${_dotcom_pgpath}'"%f"
  if (( ${#git} )); then
    typeset -g _dotcom_pgbranch=${(U)_dotcom_branch}
    p+=" %F{${c[branch]}}["'${_dotcom_pgbranch}'"]%f"
  fi
  [[ -n $err ]] && p+="  %B%F{${c[error]}}${(U)err}%f%b"
  p+=$'\n'"%F{${c[arrow]}}>%f "
  PROMPT=$p
}

# ---------------------------------------------------------------------------
# Your stock: every command that works nudges it up, every failure knocks it
# down. The ticker theme shows it; `dotcom stock` charts this session.
# ---------------------------------------------------------------------------

typeset -gF _dotcom_stock=100 _dotcom_stock_open=100
typeset -ga _dotcom_stock_history=(100.00)

_dotcom_stock_tick() {
  local -F move
  if (( $1 == 0 )); then
    move=$(( (RANDOM % 300) / 10000.0 ))
  else
    move=$(( -(300 + RANDOM % 700) / 10000.0 ))
  fi
  _dotcom_stock=$(( _dotcom_stock * (1 + move) ))
  local point
  printf -v point '%.2f' $_dotcom_stock
  _dotcom_stock_history+=($point)
  (( ${#_dotcom_stock_history} > 60 )) && _dotcom_stock_history=("${(@)_dotcom_stock_history[-60,-1]}")
}

# ---------------------------------------------------------------------------
# Tidy history: once you press Enter, the two-line prompt you typed on
# shrinks to just "➜ command", so scrolling back stays clean.
# DOTCOM_TRANSIENT=off keeps every full prompt.
# ---------------------------------------------------------------------------

_dotcom_transient() {
  [[ ${DOTCOM_TRANSIENT:-on} == off ]] && return
  PROMPT="%B%F{${_dotcom_color[arrow]}}${_dotcom_fl[tidy]//\%/%%}%f%b "
  RPROMPT=''
  zle .reset-prompt
}

# Turns an exit status into a web-server style code, in $reply:
#   127 command not found  → 404 not found
#   126 not allowed to run → 403 forbidden
#   130 stopped with Ctrl+C → 408 timeout
#   a failed cd, ls, cat…  → 404 not found
#   anything else          → 500 server error
_dotcom_http_status() {
  # April Fools: every error is a teapot
  if (( $+functions[_dotcom_is_april_fools] )) && _dotcom_is_april_fools; then
    reply=(418 "I'm a teapot")
    return
  fi
  local exit_status=$1
  local cmd=${${(z)2}[1]}      # the first word of the command line
  case $exit_status in
    127) reply=(404 'not found') ;;
    126) reply=(403 'forbidden') ;;
    130) reply=(408 'timeout') ;;
    *)
      if [[ $cmd == (cd|pushd|popd|ls|cat|less|open|source|.) ]]; then
        reply=(404 'not found')
      else
        reply=(500 'server error')
      fi
      ;;
  esac
}

_dotcom_preexec() {
  typeset -g _dotcom_last_cmd=$1
  typeset -gF _dotcom_cmd_start=$EPOCHREALTIME
  # After `clear`, start at the very top again.
  [[ $1 == (clear|reset)* ]] && unset _dotcom_spaced
}

add-zsh-hook precmd _dotcom_precmd
add-zsh-hook preexec _dotcom_preexec
add-zle-hook-widget line-finish _dotcom_transient

# ---------------------------------------------------------------------------
# Startup banner and the `dotcom` command (they live next to this file)
# ---------------------------------------------------------------------------

source "$_dotcom_dir/banner.zsh"
source "$_dotcom_dir/command.zsh"
source "$_dotcom_dir/claude.zsh"
source "$_dotcom_dir/mods.zsh"
source "$_dotcom_dir/notfound.zsh"
source "$_dotcom_dir/extras.zsh"
source "$_dotcom_dir/alerts.zsh"
source "$_dotcom_dir/screensaver.zsh"

# Only once per shell, so `dotcom reload` doesn't replay the intro.
if [[ -z $_dotcom_loaded ]]; then
  typeset -g _dotcom_loaded=1
  _dotcom_banner
fi
