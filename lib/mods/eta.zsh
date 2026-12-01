# Mod: eta. Slow commands say how long they usually take, before they run:
#
#   ⏱ estimated download time: ~2m 10s @ 56k · done around 3:42pm
#
# Learned from how long the same command took before (the last few runs,
# weighted toward the latest). Kept in ~/.config/dotcom-os/eta.

_dotcom_mod eta useful on 'slow commands say how long they usually take, before they run'
_dotcom_mod_example eta 'dotcom eta (the slowest commands it knows)'
_dotcom_mod_cmd eta eta

typeset -g _dotcom_eta_file=$_dotcom_mod_dir/eta
typeset -gA _dotcom_eta_secs=() _dotcom_eta_runs=()
typeset -g _dotcom_eta_loaded=''

# the same command, however it was spaced
_dotcom_eta_key() { REPLY=${(j: :)${(z)1}} }

_dotcom_eta_load() {
  [[ -n $_dotcom_eta_loaded ]] && return
  _dotcom_eta_loaded=1
  [[ -r $_dotcom_eta_file ]] || return 0
  local line secs runs cmd
  while IFS=$'\t' read -r secs runs cmd; do
    [[ $secs == <-> && $runs == <-> && -n $cmd ]] || continue
    _dotcom_eta_secs[$cmd]=$secs
    _dotcom_eta_runs[$cmd]=$runs
  done < $_dotcom_eta_file
}

_dotcom_eta_save() {
  [[ -d ${_dotcom_eta_file:h} ]] || command mkdir -p ${_dotcom_eta_file:h} 2>/dev/null
  # other windows learn too: keep their newer numbers before rewriting
  if [[ -r $_dotcom_eta_file ]]; then
    local fsecs fruns fcmd
    while IFS=$'\t' read -r fsecs fruns fcmd; do
      [[ $fsecs == <-> && $fruns == <-> && -n $fcmd ]] || continue
      if (( fruns > ${_dotcom_eta_runs[$fcmd]:-0} )); then
        _dotcom_eta_secs[$fcmd]=$fsecs
        _dotcom_eta_runs[$fcmd]=$fruns
      fi
    done < $_dotcom_eta_file
  fi
  local cmd
  local -a lines=()
  for cmd in ${(k)_dotcom_eta_secs}; do
    lines+=("${_dotcom_eta_secs[$cmd]}"$'\t'"${_dotcom_eta_runs[$cmd]}"$'\t'"$cmd")
  done
  # the 400 slowest commands are plenty (fast ones never get an estimate)
  lines=(${${(On)lines}[1,400]})
  # write a copy, then swap it in, so a window never reads half a file
  print -rl -- $lines >| $_dotcom_eta_file.$$ 2>/dev/null && command mv -f $_dotcom_eta_file.$$ $_dotcom_eta_file 2>/dev/null
}

_dotcom_mod_eta_preexec() {
  _dotcom_eta_load
  _dotcom_eta_key "$1"
  local -i secs=${_dotcom_eta_secs[$REPLY]:-0}
  (( secs >= ${DOTCOM_ETA_MIN:-10} )) || return 0
  local -A c=("${(@kv)_dotcom_color}")
  local done_at
  _dotcom_format_duration $secs whole
  local took=$REPLY
  strftime -s done_at '%l:%M%p' $(( EPOCHSECONDS + secs ))
  done_at=${(L)${done_at## }}
  print -P -- "%F{${c[dim]}}⏱ estimated download time: ~%F{${c[text]}}${took}%F{${c[dim]}} @ 56k · done around ${done_at}%f"
}

# Learns from commands that worked and took a second or more.
_dotcom_mod_eta_after() {
  local -i exit_status=$1
  local -F took=$2
  (( exit_status == 0 && took >= 1 )) || return 0
  (( _dotcom_cmd_unlogged )) && return 0
  # dotcom's own commands wait on you (questions, the intro), not on work
  [[ $3 == (dotcom|/help)(| *) ]] && return 0
  _dotcom_eta_load
  _dotcom_eta_key "$3"
  local key=$REPLY
  [[ -n $key ]] || return 0
  local -i old=${_dotcom_eta_secs[$key]:-0} runs=${_dotcom_eta_runs[$key]:-0}
  if (( runs == 0 )); then
    _dotcom_eta_secs[$key]=$(( int(took + 0.5) ))
  else
    # mostly the past, a good part the latest run
    _dotcom_eta_secs[$key]=$(( int(old * 0.6 + took * 0.4 + 0.5) ))
  fi
  _dotcom_eta_runs[$key]=$(( runs + 1 ))
  _dotcom_eta_save
}

# dotcom eta: the slowest commands it knows
_dotcom_mod_eta_cmd() {
  _dotcom_eta_load
  local -A c=("${(@kv)_dotcom_color}")
  if [[ $1 == forget ]]; then
    _dotcom_eta_secs=() _dotcom_eta_runs=()
    command rm -f $_dotcom_eta_file
    _dotcom_ok "forgot every estimate"
    return
  fi
  if (( ! ${#_dotcom_eta_secs} )); then
    _dotcom_note "nothing learned yet: estimates appear once a command has taken ${DOTCOM_ETA_MIN:-10}s or more"
    return
  fi
  local cmd
  local -a rows=()
  for cmd in ${(k)_dotcom_eta_secs}; do
    [[ $cmd == (dotcom|/help)(| *) ]] && continue   # from before 2.2 skipped them
    rows+=("${(l:8::0:)_dotcom_eta_secs[$cmd]} $cmd")
  done
  print
  print -P -- "  %B%F{${c[dir]}}ESTIMATED DOWNLOAD TIMES%f%b   %F{${c[dim]}}the slowest commands you run%f"
  print
  local row
  for row in ${${(On)rows}[1,12]}; do
    cmd=${row#* }
    _dotcom_format_duration ${_dotcom_eta_secs[$cmd]} whole
    print -P -- "    %F{${c[text]}}${(l:8:)REPLY}%f  %F{${c[fg]}}${${cmd[1,60]}//\%/%%}%f %F{${c[dim]}}(${_dotcom_eta_runs[$cmd]}×)%f"
  done
  print
  _dotcom_note "forget them all: dotcom eta forget"
}

_dotcom_mod_eta_complete() {
  (( CURRENT == 3 )) || return
  local -a picks=('forget:forget every estimate and start over')
  _describe -t eta 'eta' picks
  compadd -x 'or nothing: your slowest commands, and how long they take'
  _dotcom_menu_only
}
