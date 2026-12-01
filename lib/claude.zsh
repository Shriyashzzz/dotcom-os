# Claude support:
#
#   dotcom claude   your Claude account statement: 5-hour and weekly limits
#                   (from the dotcom.os plugin for Claude Code) and every token
#                   Claude Code has used on this computer
#   dotcom claude on|off   your limits in the prompt ("claude 34%·12%") and
#                          in the banner's stats line
#
# The limits come from ~/.config/dotcom-os/claude-limits, which the mod
# writes after every reply. Token totals come from tools/claude-usage.py,
# which reads Claude Code's own session logs. Nothing leaves your computer.

typeset -g _dotcom_claude_limits_file=${_dotcom_config_file:h}/claude-limits

# Reads the limits file into _dotcom_claude (empty when missing or stale).
_dotcom_claude_read_limits() {
  typeset -gA _dotcom_claude=()
  [[ -r $_dotcom_claude_limits_file ]] || return 1
  local line
  for line in ${(f)"$(<$_dotcom_claude_limits_file)"}; do
    [[ $line == *=* ]] && _dotcom_claude[${line%%=*}]=${line#*=}
  done
  # older than 12 hours means Claude Code hasn't run in a while
  local -i updated=$(( ${_dotcom_claude[updated]:-0} / 1000 ))
  (( EPOCHSECONDS - updated < 43200 ))
}

# a UTC time (2026-12-01T17:00:00) → seconds since 1970, in $REPLY
_dotcom_utc_epoch() {
  local TZ=UTC   # only while this function runs
  strftime -r -s REPLY '%Y-%m-%dT%H:%M:%S' $1 2>/dev/null
}

# 2026-12-01T17:00:00Z → "9:00am" today, "Thu 6:23am" later on
_dotcom_claude_when() {
  REPLY=''
  local stamp=${1%%[.Z+]*}
  [[ $stamp == <->-<->-<->T<->:<->:<-> ]] || return 1
  _dotcom_utc_epoch $stamp || return 1
  local -i at=$REPLY
  local clock day
  strftime -s clock '%l:%M%p' $at
  clock=${(L)${clock## }}
  if (( at - EPOCHSECONDS < 20 * 3600 )); then
    REPLY=$clock
  else
    strftime -s day '%a' $at
    REPLY="$day $clock"
  fi
}

# 16517059351 → 16.5B
_dotcom_human() {
  local -F n=$1
  if (( n >= 1e9 )); then printf -v REPLY '%.1fB' $(( n / 1e9 ))
  elif (( n >= 1e6 )); then printf -v REPLY '%.1fM' $(( n / 1e6 ))
  elif (( n >= 1e3 )); then printf -v REPLY '%.1fK' $(( n / 1e3 ))
  else REPLY=${1%%.*}
  fi
}

# The prompt badge (switch: claude, off by default).
_dotcom_claude_badge() {
  REPLY=''
  [[ ${DOTCOM_CLAUDE:-off} == on ]] || return 1
  _dotcom_claude_read_limits || return 1
  local five=${_dotcom_claude[five_hour]} week=${_dotcom_claude[seven_day]}
  [[ -n $five || -n $week ]] || return 1
  REPLY="claude ${five%%.*}%·${week%%.*}%"
}

_dotcom_cmd_claude() {
  emulate -L zsh
  setopt no_prompt_subst
  local -A c=("${(@kv)_dotcom_color}")

  case $1 in
    on|off)
      _dotcom_cmd_toggle claude $1
      return
      ;;
  esac

  local helper=$_dotcom_dir/tools/claude-usage.py
  local -A u=()
  local line
  # Token counts need python3 (it reads Claude Code's logs); the limits
  # don't, so without it the statement shows just those.
  local -i tokens=0
  if (( $+commands[python3] )) && [[ -r $helper ]]; then
    local cache=${XDG_CACHE_HOME:-$HOME/.cache}/dotcom-os/claude-usage.json
    [[ -r $cache ]] || _dotcom_note "dialing up your usage… (the first time reads every log, a few seconds)"
    for line in ${(f)"$(python3 -I $helper 2>/dev/null)"}; do
      [[ $line == *=* ]] && u[${line%%=*}]=${line#*=}
    done
    (( ${u[total_tokens]:-0} > 0 )) && tokens=1
  fi
  if (( ! tokens )) && _dotcom_claude_read_limits; then
    local kind
    for kind in five_hour seven_day; do
      [[ -n ${_dotcom_claude[$kind]} ]] && u[$kind]=${_dotcom_claude[$kind]}
      _dotcom_claude_when ${_dotcom_claude[${kind}_resets]}
      u[${kind}_resets]=$REPLY
    done
    u[limits_age_min]=$(( (EPOCHSECONDS - ${_dotcom_claude[updated]:-0} / 1000) / 60 ))
  fi

  _dotcom_claude_bar() {   # $1 = percent → a 16-cell bar in its level's color
    local -i pct=${1%%.*}
    local -i filled=$(( pct * 16 / 100 ))
    (( filled > 16 )) && filled=16
    local tint=${c[branch]}
    (( pct >= 50 )) && tint=${c[spark]}
    (( pct >= 80 )) && tint=${c[error]}
    REPLY="%F{$tint}${(l:filled::█:)}%f%F{${c[dim]}}${(l:16-filled::░:)}%f"
  }
  _dotcom_claude_row() {   # label, tokens, note
    _dotcom_human $2
    print -P -- "    %F{${c[dim]}}${(r:16:)1}%f %B%F{${c[text]}}${(l:8:)REPLY}%f%b  %F{${c[dim]}}${3//\%/%%}%f"
  }

  print
  print -P -- "  %B%F{${c[user]}}CLAUDE ACCOUNT STATEMENT%f%b   %F{${c[dim]}}dotcom.os, Inc. · unaudited%f"
  print

  print -P -- "  %B%F{${c[dir]}}LIMITS%f%b"
  if [[ -n ${u[five_hour]}${u[seven_day]} ]]; then
    local -a rows=(five_hour '5-hour' seven_day 'weekly')
    local kind label
    for kind label in $rows; do
      [[ -n ${u[$kind]} ]] || continue
      _dotcom_claude_bar ${u[$kind]}
      print -P -- "    %F{${c[dim]}}${(r:16:)label}%f $REPLY  %B%F{${c[text]}}${(l:4:)${u[$kind]%%.*}}%%%f%b   %F{${c[dim]}}resets ${u[${kind}_resets]}%f"
    done
    local -i worst=${${u[five_hour]:-0}%%.*}
    (( ${${u[seven_day]:-0}%%.*} > worst )) && worst=${${u[seven_day]}%%.*}
    local status_word="MARKET OPEN" status_color=${c[branch]}
    (( worst >= 80 )) && { status_word="MARGIN CALL"; status_color=${c[error]}; }
    (( worst >= 100 )) && { status_word="TRADING HALTED"; status_color=${c[error]}; }
    print -P -- "    %F{${c[dim]}}${(r:16:)${:-market}}%f %B%F{$status_color}$status_word%f%b   %F{${c[dim]}}as of ${u[limits_age_min]:-?} min ago, from Claude Code%f"
  else
    print -P -- "    %F{${c[fg]}}The 5-hour and weekly limits come from the dotcom.os plugin for Claude Code.%f"
    print -P -- "    %F{${c[fg]}}Install it once, from your shell:%f"
    print -P -- "    %F{${c[text]}}claude plugin install dotcom-os --marketplace shriyashzzz/dotcom-os%f"
  fi
  print

  if (( ! tokens )); then
    if (( ! $+commands[python3] )); then
      _dotcom_note "token counts need python3 (on a Mac: xcode-select --install)"
    else
      _dotcom_note "no Claude Code logs to count in ${CLAUDE_CONFIG_DIR:-~/.claude} yet"
    fi
    print
    unfunction _dotcom_claude_bar _dotcom_claude_row
    return 0
  fi

  print -P -- "  %B%F{${c[dir]}}TOKENS ON THIS COMPUTER%f%b"
  _dotcom_claude_row "last 5 hours" ${u[h5_tokens]} ""
  _dotcom_claude_row "today" ${u[today_tokens]} ""
  _dotcom_claude_row "last 7 days" ${u[d7_tokens]} ""
  _dotcom_claude_row "all time" ${u[total_tokens]} "${u[replies]} replies in ${u[sessions]} session${${${u[sessions]}:#1}:+s} since ${u[first_day]}"
  print
  _dotcom_claude_row "  written" ${u[total_output]} "what Claude actually typed"
  _dotcom_claude_row "  read fresh" $(( ${u[total_input]} + ${u[total_cache_write]} )) "new context sent in"
  _dotcom_claude_row "  re-read" ${u[total_cache_read]} "cached context, read again each turn (cheap)"
  print
  [[ -n ${u[peak_day]} ]] && _dotcom_claude_row "busiest day" ${u[peak_day_tokens]} "${u[peak_day]}"
  [[ -n ${u[top_model]} ]] && print -P -- "    %F{${c[dim]}}${(r:16:)${:-favorite model}}%f %F{${c[text]}}${u[top_model]}%f"
  _dotcom_human ${u[burn_per_hour]}
  print -P -- "    %F{${c[dim]}}${(r:16:)${:-burn rate}}%f %F{${c[error]}}████▌%f %F{${c[text]}}$REPLY tokens an hour%f %F{${c[dim]}}this week. Tokens are the new eyeballs.%f"
  print

  unfunction _dotcom_claude_bar _dotcom_claude_row
}
