# Mod: recap. Today's newsletter, for standups and end-of-day:
#
#   dotcom recap              today
#   dotcom recap yesterday    yesterday
#
#   THE DAILY DOTCOM · Tuesday, December 1
#   214 commands · 96% served without errors · 1h 12m spent waiting
#   projects   dotcom-os 120 · website 61 · ~ 33
#   top        git 88 · npm 31 · cd 22
#   longest    npm run build, 4m 12s
#   commits    7 (dotcom-os 5, website 2)
#
# It keeps a log of the commands you run (when, how long, where, and the
# command) in ~/.config/dotcom-os/log/, one file a day, for 14 days. Your
# shell history already keeps the commands; this adds the rest. Nothing
# leaves your computer. `dotcom mods off recap` stops the log.

_dotcom_mod recap safety on "today's newsletter: projects, commands, longest wait, commits"
_dotcom_mod_example recap 'dotcom recap · dotcom recap yesterday'
_dotcom_mod_cmd recap recap

typeset -g _dotcom_log_dir=$_dotcom_mod_dir/log
typeset -g _dotcom_log_pruned=''

# epoch<TAB>shell pid<TAB>seconds<TAB>status<TAB>folder<TAB>command
_dotcom_mod_recap_after() {
  local -i exit_status=$1
  local -F took=$2
  local cmd=${3//$'\t'/ }
  cmd=${cmd//$'\n'/ }
  [[ -n $cmd ]] || return 0
  # kept out of your history (leading space, HISTORY_IGNORE, a key or
  # password in it): kept out of the log too
  (( _dotcom_cmd_unlogged )) && return 0
  local today
  strftime -s today '%Y-%m-%d' $EPOCHSECONDS
  [[ -d $_dotcom_log_dir ]] || command mkdir -p $_dotcom_log_dir 2>/dev/null
  print -r -- "$EPOCHSECONDS"$'\t'"$$"$'\t'"$(( int(took + 0.5) ))"$'\t'"$exit_status"$'\t'"${${PWD//$'\t'/ }//$'\n'/ }"$'\t'"$cmd" >> $_dotcom_log_dir/$today.tsv 2>/dev/null
  if [[ -z $_dotcom_log_pruned ]]; then
    _dotcom_log_pruned=1
    # two weeks is plenty: older than 14 days goes
    command rm -f $_dotcom_log_dir/*.tsv(N.md+14) 2>/dev/null
  fi
}

# the project a folder belongs to: its git repo, or the folder itself
typeset -gA _dotcom_recap_project_of=()
_dotcom_recap_project() {
  local dir=$1
  if [[ -z ${_dotcom_recap_project_of[$dir]} ]]; then
    local d=$dir root=''
    while [[ -n $d && $d != / ]]; do
      [[ -e $d/.git ]] && { root=$d; break; }
      d=${d:h}
    done
    _dotcom_recap_project_of[$dir]=${root:-$dir}
  fi
  REPLY=${_dotcom_recap_project_of[$dir]}
}

# "a 120 · b 61 · c 33" from an assoc of counts, top $2, in $REPLY
_dotcom_recap_top() {
  local -A counts=("${(@Pkv)1}")
  local -i limit=$2
  local k
  local -a rows=()
  for k in ${(k)counts}; do
    rows+=("${(l:6::0:)counts[$k]} $k")
  done
  local -a parts=()
  for k in ${${(On)rows}[1,limit]}; do
    parts+=("${k#* } $(( 10#${k%% *} ))")
  done
  REPLY=${(j: · :)parts}
}

_dotcom_mod_recap_cmd() {
  local -A c=("${(@kv)_dotcom_color}")
  local -i day=$EPOCHSECONDS
  local which=today
  if [[ $1 == (yesterday|y) ]]; then
    day=$(( EPOCHSECONDS - 86400 ))
    which=yesterday
  elif [[ -n $1 ]]; then
    _dotcom_fail "use: dotcom recap, or dotcom recap yesterday"
    return 1
  fi
  local date title
  strftime -s date '%Y-%m-%d' $day
  strftime -s title '%A, %B %e' $day
  title=${title//  / }
  local file=$_dotcom_log_dir/$date.tsv

  print
  print -P -- "  %B%F{${c[dir]}}THE DAILY DOTCOM%f%b %F{${c[dim]}}·%f %F{${c[text]}}${title}%f"
  print
  if [[ ! -s $file ]]; then
    print -P -- "  %F{${c[dim]}}No news ${which}: nothing logged yet. Run some commands and check back.%f"
    print
    return
  fi

  local line when pid secs st dir cmd word name longest_cmd=''
  local -a words
  local -i total=0 ok=0 waited=0 longest=0
  local -A by_project=() by_word=() roots=()
  while IFS=$'\t' read -r when pid secs st dir cmd; do
    [[ $secs == <-> ]] || continue
    total+=1
    (( st == 0 )) && ok+=1
    waited+=secs
    if (( secs > longest )); then longest=$secs; longest_cmd=$cmd; fi
    words=(${(z)cmd})
    word=${words[1]}
    [[ $word == (sudo|command|time|noglob|nocorrect) ]] && word=${words[2]}
    [[ -n $word ]] && by_word[$word]=$(( ${by_word[$word]:-0} + 1 ))
    _dotcom_recap_project $dir
    roots[$REPLY]=1
    name=${REPLY:t}
    [[ $REPLY == $HOME ]] && name='~'
    by_project[$name]=$(( ${by_project[$name]:-0} + 1 ))
  done < $file

  local -i pct=$(( total ? ok * 100 / total : 0 ))
  _dotcom_format_duration $waited
  print -P -- "  %F{${c[text]}}${total}%f %F{${c[fg]}}commands · ${pct}%% served without errors · ${REPLY} spent waiting%f"
  _dotcom_recap_top by_project 4
  print -P -- "  %F{${c[dim]}}projects%f   %F{${c[fg]}}${REPLY//\%/%%}%f"
  _dotcom_recap_top by_word 5
  print -P -- "  %F{${c[dim]}}top%f        %F{${c[fg]}}${REPLY//\%/%%}%f"
  if (( longest >= 3 )); then
    _dotcom_format_duration $longest
    print -P -- "  %F{${c[dim]}}longest%f    %F{${c[fg]}}${${longest_cmd[1,50]}//\%/%%}, ${REPLY}%f"
  fi

  # commits in the projects you worked in
  local since until root email
  strftime -s since '%Y-%m-%d 00:00' $day
  strftime -s until '%Y-%m-%d 23:59:59' $day
  local -i commits=0 n
  local -a per=() hashes
  for root in ${(k)roots}; do
    [[ -e $root/.git ]] || continue
    email=$(_dotcom_git -C $root config user.email 2>/dev/null)
    hashes=(${(f)"$(_dotcom_git -C $root log --since="$since" --until="$until" ${email:+--author=$email} --format=%h 2>/dev/null)"})
    n=${#hashes}
    (( n )) || continue
    commits+=n
    per+=("${root:t} $n")
  done
  (( commits )) && print -P -- "  %F{${c[dim]}}commits%f    %F{${c[fg]}}${commits} (${(j:, :)per})%f"

  print
  local verdict
  if (( pct >= 95 && total >= 20 )); then
    verdict="Analysts upgrade you to STRONG BUY."
  elif (( pct >= 80 )); then
    verdict="Steady trading. The board is pleased."
  else
    verdict="Shares slip on a rough day of 404s. Tomorrow's another quarter."
  fi
  print -P -- "  %F{${c[spark]}}${verdict}%f"
  print
}

_dotcom_mod_recap_complete() {
  (( CURRENT == 3 )) || return
  local -a picks=('yesterday:yesterday'\''s edition')
  _describe -t recap 'recap' picks
  _dotcom_menu_only
  compadd -x 'or nothing: today'\''s newsletter'
}
