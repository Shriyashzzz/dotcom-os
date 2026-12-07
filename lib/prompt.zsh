# The prompt: the parts it is built from (git, badges, timer), the five
# layouts themes choose from, tidy history, the web-server error codes and
# your stock. Loaded by dotcom-os.zsh.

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
    head=$(_dotcom_git symbolic-ref --quiet --short HEAD 2>/dev/null ||
           _dotcom_git rev-parse --short HEAD 2>/dev/null) || return 1
    reply=($head 0 0 0)
    return 0
  fi

  # no optional locks: the prompt never holds .git/index.lock while you commit
  out=$(_dotcom_git status --porcelain=v2 --branch 2>/dev/null) || return 1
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

# git for the prompt, safe in any repo you cd into: a repo's own config
# can't make it run programs (core.fsmonitor, hooks), and it never takes
# the index lock, so it can't get in the way of your own git commit.
_dotcom_git() {
  GIT_OPTIONAL_LOCKS=0 command git -c core.fsmonitor=false -c core.hooksPath=/dev/null \
    -c core.untrackedCache=false "$@"
}

# The repo you're in, found without running git: walks up from $PWD to the
# first folder with a .git. Its path in $REPLY.
_dotcom_find_repo() {
  local d=$PWD
  while [[ -n $d ]]; do
    [[ -e $d/.git ]] && { REPLY=$d; return 0; }
    [[ $d == / ]] && break
    d=${d:h}
  done
  REPLY=''
  return 1
}

# The branch, straight from .git/HEAD, so the prompt can show it before
# `git status` has answered. In $REPLY.
_dotcom_quick_branch() {
  local git=$1/.git head=''
  if [[ -f $git ]]; then              # a worktree or submodule: "gitdir: …"
    head=$(<$git)
    git=${head#gitdir: }
    [[ $git == /* ]] || git=$1/$git
  fi
  [[ -r $git/HEAD ]] || return 1
  head=$(<$git/HEAD)
  # git never allows control characters in a branch name; a HEAD file
  # with them wasn't written by git, so don't show it
  [[ $head == *[[:cntrl:]]* ]] && return 1
  if [[ $head == 'ref: refs/heads/'* ]]; then
    REPLY=${head#ref: refs/heads/}
  else
    REPLY=${head[1,7]}
  fi
  [[ -n $REPLY ]]
}

# ---------------------------------------------------------------------------
# Git in the background, the way Pure does it: the prompt shows up right
# away with the branch (and what git said last time in this repo), and the
# ✱ ↑ ↓ fill in when `git status` answers, so a big repo never makes you
# wait. DOTCOM_GIT_ASYNC=off waits for git every time instead.
# ---------------------------------------------------------------------------

typeset -gi _dotcom_git_fd=0
typeset -ga _dotcom_git_now=()
typeset -g _dotcom_git_cache_root='' _dotcom_git_pending_root=''
typeset -gi _dotcom_git_again=0

_dotcom_git_async_ok() {
  [[ ${DOTCOM_GIT_ASYNC:-on} != off && -o zle && -z $ZSH_EXECUTION_STRING ]]
}

_dotcom_git_stop() {
  (( _dotcom_git_fd )) || return 0
  zle -F $_dotcom_git_fd 2>/dev/null
  exec {_dotcom_git_fd}<&-
  _dotcom_git_fd=0
}

# Fills _dotcom_git_now for the repo at $1 (or empties it outside one).
_dotcom_git_update() {
  local root=$1
  if [[ -z $root ]]; then
    _dotcom_git_stop
    _dotcom_git_now=()
    return
  fi

  if ! _dotcom_git_async_ok; then
    _dotcom_git_stop
    _dotcom_git_info && _dotcom_git_now=("${reply[@]}") || _dotcom_git_now=()
    _dotcom_git_cache_root=$root
    return
  fi

  # show something right away: last answer for this repo, else the branch
  if [[ $root != $_dotcom_git_cache_root ]] || (( ! ${#_dotcom_git_now} )); then
    if _dotcom_quick_branch $root; then
      _dotcom_git_now=("$REPLY" 0 0 0)
    else
      _dotcom_git_now=()
    fi
  fi
  _dotcom_git_cache_root=$root

  # one git status at a time per repo: if the last one hasn't answered yet
  # (a big repo), ask again when it does, instead of piling up more
  if (( _dotcom_git_fd )) && [[ $_dotcom_git_pending_root == $root ]]; then
    _dotcom_git_again=1
    return
  fi
  _dotcom_git_start $root
}

_dotcom_git_start() {
  _dotcom_git_stop
  _dotcom_git_pending_root=$1
  _dotcom_git_again=0
  exec {_dotcom_git_fd}< <(cd -q -- $1 2>/dev/null; _dotcom_git_info && print -r -- "${(pj:\t:)reply}")
  zle -F $_dotcom_git_fd _dotcom_git_ready
}

# git status answered: redraw the prompt if anything changed.
_dotcom_git_ready() {
  emulate -L zsh
  local fd=$1 line=''
  read -r -u $fd line
  zle -F $fd 2>/dev/null
  exec {fd}<&-
  (( fd == _dotcom_git_fd )) && _dotcom_git_fd=0
  local -a now=("${(@ps:\t:)line}")
  [[ -n $line ]] || now=()
  # asked again while this one ran: the answer may be old, so ask once more
  if (( _dotcom_git_again )) && [[ $_dotcom_git_pending_root == $_dotcom_git_cache_root ]]; then
    _dotcom_git_start $_dotcom_git_cache_root
  fi
  [[ "${(pj:\t:)now}" == "${(pj:\t:)_dotcom_git_now}" ]] && return 0
  _dotcom_git_now=("${now[@]}")
  _dotcom_render
  zle && zle .reset-prompt
  return 0
}

# ---------------------------------------------------------------------------
# Language badges: the active Python environment, and the Node version in
# folders with a package.json. DOTCOM_BADGES=off hides them.
# ---------------------------------------------------------------------------

typeset -g VIRTUAL_ENV_DISABLE_PROMPT=1   # we show the venv ourselves (not exported: only this shell)

_dotcom_badges() {
  reply=()
  if [[ ${DOTCOM_BADGES:-on} != off ]]; then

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
  fi

  (( $+functions[_dotcom_claude_badge] )) && _dotcom_claude_badge && reply+=("$REPLY")
  # badges from mods (lib/modkit.zsh), even with DOTCOM_BADGES=off: you asked for them
  if (( $+functions[_dotcom_mods_collect] )); then
    local -a lang=("${reply[@]}")
    _dotcom_mods_collect badge
    reply=("${lang[@]}" "${reply[@]}")
  fi
}

# ---------------------------------------------------------------------------
# Download timer
#
#   ⏱ downloaded in 42.0s @ 56k
#
# Shown after any command that took DOTCOM_TIMER_MIN seconds or more (3).
# ---------------------------------------------------------------------------

# $1 = seconds; $2 = "whole" for whole seconds (an estimate shouldn't
# look more precise than it is)
_dotcom_format_duration() {
  local -F secs=$1
  local -i whole=$(( secs + 0.5 ))   # rounded (an integer drops the rest)
  if (( secs < 60 )); then
    if [[ $2 == whole ]]; then printf -v REPLY '%ds' $whole
    else printf -v REPLY '%.1fs' $secs
    fi
  elif (( whole < 3600 )); then
    printf -v REPLY '%dm %02ds' $(( whole / 60 )) $(( whole % 60 ))
  else
    printf -v REPLY '%dh %02dm' $(( whole / 3600 )) $(( whole % 3600 / 60 ))
  fi
}

# ---------------------------------------------------------------------------
# Prompt
#
#   ●●● app/src  ⎇ main ✱ ↑2  py app  ✖ 404 not found
#   ➜                                                        2:05pm
# ---------------------------------------------------------------------------

_dotcom_precmd() {
  local last_status=$?
  # no command ran (Ctrl+C on a half-typed line, or backing out of guard's
  # warning): zsh still reports 130, but nothing failed
  (( _dotcom_cmd_ran )) || last_status=0
  _dotcom_cmd_ran=0
  # your own options (ksharrays, nounset, shwordsplit…) stay out of the theme
  emulate -L zsh
  local -F draw_start=$EPOCHREALTIME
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

  # (not for dotcom's own commands: those wait on you, not a download)
  if [[ ${DOTCOM_TIMER:-on} != off && $_dotcom_last_cmd != (dotcom|/help)(| *) ]] && (( elapsed >= ${DOTCOM_TIMER_MIN:-3} )); then
    _dotcom_format_duration $elapsed
    # a layout may draw this line its own way (lib/layouts.zsh)
    if (( $+functions[_dotcom_timer_${_dotcom_fl[layout]}] )); then
      _dotcom_timer_${_dotcom_fl[layout]} $REPLY $elapsed
    else
      _dotcom_fill "${_dotcom_fl[timer]}" t "%F{${c[text]}}$REPLY%F{${c[dim]}}"
      print -P -- "%F{${c[dim]}}${REPLY}%f"
    fi
  fi

  # let the extras (notifications, your stock) react to the finished command
  (( $+functions[_dotcom_after_command] )) && _dotcom_after_command
  if (( elapsed > 0 )); then
    (( $+functions[_dotcom_modkit_after] )) && _dotcom_modkit_after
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
  typeset -g _dotcom_name=${${(V)${DOTCOM_NAME:-$USERNAME}}//\%/%%}
  _dotcom_find_repo
  typeset -g _dotcom_repo_root=$REPLY
  _dotcom_git_update $_dotcom_repo_root
  _dotcom_badges
  typeset -ga _dotcom_badges_now=("${reply[@]}")
  typeset -g _dotcom_err_now=''
  # a job you paused with Ctrl+Z isn't a failure (zsh already said
  # "suspended"; fg brings it back)
  local paused=''
  (( last_status > 128 )) && paused=${signals[last_status - 127]}
  if (( last_status != 0 )) && [[ $paused != (TSTP|TTIN|TTOU|STOP) ]]; then
    _dotcom_http_status $last_status "$_dotcom_last_cmd"
    _dotcom_fill "${_dotcom_fl[err]}" code "${reply[1]}" text "${reply[2]}"
    _dotcom_err_now=${REPLY//\%/%%}
    [[ -n $DOTCOM_SHOW_EXIT_CODE ]] && _dotcom_err_now+=" (exit ${last_status})"
  fi
  # the layouts that keep score (receipt numbers, arcade lives…) count it
  (( elapsed > 0 && $+functions[_dotcom_lay_tick] )) && _dotcom_lay_tick $(( ${#_dotcom_err_now} > 0 ))

  _dotcom_render
  typeset -gF _dotcom_prompt_ms=$(( (EPOCHREALTIME - draw_start) * 1000 ))
}

# Builds PROMPT from the parts precmd gathered. Runs again when git answers.
_dotcom_render() {
  local -a git=("${_dotcom_git_now[@]}") badges=("${_dotcom_badges_now[@]}")
  local err=$_dotcom_err_now
  # The branch name goes in through a variable, never pasted into PROMPT,
  # so a branch called `$(something)` is shown, not run. % is doubled so
  # it isn't read as a prompt code either.
  # a very long branch name is shortened, so the line still fits
  local branch=${git[1]:-}
  (( ${#branch} > 32 )) && branch="${branch[1,31]}…"
  (( ${#git} )) && typeset -g _dotcom_branch=${${(V)branch}//\%/%%}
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

# Where you are, the way Starship and Powerlevel10k show it: inside a git
# repo the path starts at the repo, long paths keep their last three
# folders, and the folder you're in is bold in the theme's folder color
# while the ones above it are plain text, so it's the first thing you read.
#   DOTCOM_DIR_STYLE=full   always the whole path (~/Desktop/code/app)
#   DOTCOM_DIR_DEPTH=3      how many folders a long path keeps
_dotcom_dir_part() {
  local -A c=("${(@kv)_dotcom_color}")
  local full=${PWD/#$HOME/\~}
  if [[ ${DOTCOM_DIR_STYLE:-short} != full ]]; then
    local root=$_dotcom_repo_root inrepo=''
    [[ -n $root && $root != $HOME && $PWD == $root* ]] && { full=${root:t}${PWD#$root}; inrepo=1 }
    local -a parts=(${(s:/:)full})
    local -i keep=${DOTCOM_DIR_DEPTH:-3}
    if (( keep > 0 && ${#parts} > keep )); then
      if [[ -n $inrepo ]] && (( keep > 1 )); then
        # deep in a repo, its name stays: app/…/deep/er
        full="${parts[1]}/…/${(j:/:)parts[-(keep-1),-1]}"
      else
        full="…/${(j:/:)parts[-keep,-1]}"
      fi
    fi
  fi
  local here=${full:t}
  [[ -z $here ]] && here=$full          # just /
  local parent=${full%$here}
  # through variables, so a folder called $(something) is shown, not run;
  # (V) shows control characters as ^[ instead of sending them to the terminal
  typeset -g _dotcom_dir_parent=${${(V)parent}//\%/%%} _dotcom_dir_here=${${(V)here}//\%/%%}
  REPLY=''
  # the folders above: plain text, readable but quieter than where you are
  [[ -n $parent ]] && REPLY+="%F{${c[fg]}}"'${_dotcom_dir_parent}'"%f"
  REPLY+="%B%F{${c[dir]}}"'${_dotcom_dir_here}'"%f%b"
}

# Your name shows when it tells you something: over SSH, as root, when
# you picked one with `dotcom name`, or with `dotcom username on`. On your
# own computer you know who you are, so Pure and Starship leave it out too.
_dotcom_show_name() {
  [[ ${DOTCOM_USERNAME:-off} == on || -n $DOTCOM_NAME || -n $SSH_CONNECTION ]] || (( EUID == 0 ))
}

# ── layout: twoline (the classic) ─────────────────────────────────────────
#   ●●● app/src  ⎇ main ✱ ↑2  py app  ✖ 404 not found
#   ➜                                                        2:05pm
#
# Parts are set apart by space, like Pure and Starship, unless the theme
# has a separator of its own (geocities' ~, matrix's ▸).

_dotcom_layout_twoline() {
  local -A c=("${(@kv)_dotcom_color}") fl=("${(@kv)_dotcom_fl}")
  local p='' sep='  ' badge
  [[ -n ${fl[sep]} ]] && sep=" %F{${c[dim]}}${fl[sep]}%f "

  if [[ -n ${fl[greet]} ]]; then
    _dotcom_name_part
    _dotcom_fill "${fl[greet]}" name "$REPLY%F{${c[branch]}}"
    p+="%F{${c[branch]}}${REPLY}%f"
  else
    local d=${fl[dots]}
    p+="%F{${c[error]}}${d[1]}%F{${c[dir]}}${d[2]}%F{${c[branch]}}${d[3]}%f "
    if _dotcom_show_name; then
      _dotcom_name_part
      p+="${REPLY}${sep}"
    fi
  fi
  _dotcom_dir_part
  [[ -n ${fl[greet]} ]] && p+=$sep
  p+=$REPLY
  _dotcom_git_part ⎇ && p+="${sep}${REPLY}"
  # through variables, so a badge holding $(…) is shown, not run
  typeset -ga _dotcom_badge_text=("${(@)${(@V)badges}//\%/%%}")
  local tail=''
  [[ -n ${fl[spark]} ]] && tail+=" %F{${c[spark]}}${fl[spark]}%f"
  [[ -n $err ]] && tail+="  %B%F{${c[error]}}${err}%f%b"
  # badges that would push the line past the window's edge are left out,
  # the last ones first (where you are and the error always show)
  local -i bi room=$(( ${COLUMNS:-80} - 1 ))
  local next
  for (( bi = 1; bi <= ${#badges}; bi++ )); do
    next="${sep}%F{${c[dim]}}"'${_dotcom_badge_text['$bi']}'"%f"
    _dotcom_prompt_width "$p$next$tail"
    (( REPLY > room )) && break
    p+=$next
  done
  p+=$tail
  p+=$'\n'"%B%F{${c[arrow]}}${fl[arrow]}%f%b "

  PROMPT=$p
  _dotcom_clock_part && RPROMPT="%F{${c[dim]}}${REPLY}%f"
}

# How many columns a line of PROMPT takes on screen, in $REPLY.
_dotcom_prompt_width() {
  setopt localoptions extended_glob
  local shown=${(%)${(e)1}}
  shown=${shown//$'\e'\[[0-9;]#m/}
  REPLY=${(m)#shown}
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
  typeset -g _dotcom_dospath=${(U)${${(V)${where//\//\\}}//\%/%%}}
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
  typeset -g _dotcom_pgpath=${(U)${${(V)${PWD/#$HOME/\~}}//\%/%%}}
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
  emulate -L zsh
  [[ ${DOTCOM_TRANSIENT:-on} == off ]] && return
  # through a variable, so a tidy mark like $ is shown as it is
  typeset -g _dotcom_tidy_text=${_dotcom_fl[tidy]}
  PROMPT="%B%F{${_dotcom_color[arrow]}}"'${_dotcom_tidy_text//\%/%%}'"%f%b "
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
  local -a words=(${(z)2})
  local cmd=${words[1]}        # the first word of the command line
  case $exit_status in
    127) reply=(404 'not found') ;;
    126) reply=(403 'forbidden') ;;
    130) reply=(408 'timeout') ;;
    *)
      # cd, ls, cat… on one path: 404 if it isn't there, 403 if it is but
      # you can't read it. A pipeline or list can fail for other reasons.
      reply=(500 'server error')
      if [[ $cmd == (cd|pushd|popd|ls|cat|less|open|source|.) && $2 != *[\|\;\&]* ]]; then
        local target=${(Q)${words[-1]}}
        target=${target/#\~/$HOME}
        if (( ${#words} > 1 )) && [[ $target != -* ]]; then
          if [[ ! -e $target ]]; then
            reply=(404 'not found')
          elif [[ ! -r $target ]]; then
            reply=(403 'forbidden')
          fi
        fi
      fi
      ;;
  esac
}

typeset -gi _dotcom_cmd_ran=0
_dotcom_preexec() {
  emulate -L zsh
  _dotcom_ss_rested=0     # you're back: the screensaver may run again
  typeset -g _dotcom_last_cmd=$1
  _dotcom_cmd_ran=1
  typeset -gF _dotcom_cmd_start=$EPOCHREALTIME
  # After `clear`, start at the very top again.
  [[ $1 == (clear|reset)* ]] && unset _dotcom_spaced
}

add-zsh-hook precmd _dotcom_precmd
add-zsh-hook preexec _dotcom_preexec
add-zle-hook-widget line-finish _dotcom_transient
