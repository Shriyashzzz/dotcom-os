#!/usr/bin/env zsh
#
# dotcom.os tests. Run them with:
#
#   zsh tests/run.zsh
#
# Every test starts a fresh interactive zsh with the theme loaded, inside a
# throwaway home folder, so nothing on your machine is touched.

emulate -L zsh
setopt extendedglob

ROOT=${0:A:h:h}
TMP=$(mktemp -d)
trap 'rm -rf $TMP' EXIT

mkdir -p $TMP/home $TMP/zdot $TMP/config
# a history file, as most setups have (recap only logs when history is kept)
print -r -- "HISTFILE=$TMP/home/.zsh_history; SAVEHIST=100"$'\n'"source ${(q)ROOT}/dotcom-os.zsh" > $TMP/zdot/.zshrc

integer passed=0 failed=0

# Runs zsh code in a fresh shell with the theme loaded; prints its output
# without colors.
in_shell() {
  local out
  # nothing from your own setup gets in: settings, SSH, virtualenvs
  out=$(cd $TMP/home && env -u SSH_CONNECTION -u SSH_CLIENT -u SSH_TTY -u VIRTUAL_ENV -u CONDA_DEFAULT_ENV \
        -u XDG_CACHE_HOME -u XDG_DATA_HOME ${(@)${(k)parameters[(I)DOTCOM_*]}/#/-u} \
        HOME=$TMP/home ZDOTDIR=$TMP/zdot XDG_CONFIG_HOME=$TMP/config \
        TERM_PROGRAM=dotcom-tests COLORTERM=truecolor DOTCOM_BANNER=off COLUMNS=80 \
        zsh -i -c "$1" 2>&1 </dev/null)
  print -r -- "${out//$'\e'\[[0-9;?]#[a-zA-Z]/}"
}

# check <name> <expected text> <zsh code>
check() {
  local name=$1 expect=$2 out
  out=$(in_shell "$3")
  if [[ $out == *"$expect"* ]]; then
    passed+=1
    print -r -- "  ✔ $name"
  else
    failed+=1
    print -r -- "  ✖ $name"
    print -r -- "      expected to see: $expect"
    print -r -- "      got:"
    print -rl -- "        "${^${(f)out}}
  fi
}

# refute <name> <text that must NOT appear> <zsh code>
refute() {
  local name=$1 unwanted=$2 out
  out=$(in_shell "$3")
  if [[ $out != *"$unwanted"* ]]; then
    passed+=1
    print -r -- "  ✔ $name"
  else
    failed+=1
    print -r -- "  ✖ $name"
    print -r -- "      should not contain: $unwanted"
    print -r -- "      got:"
    print -rl -- "        "${^${(f)out}}
  fi
}

print "\nloading"
check "the theme loads" "version" 'print -r -- "version $DOTCOM_VERSION"'
check "the dotcom command exists" "yes" '(( $+functions[dotcom] )) && print yes'
check "/help works" "PICK YOUR LOOK" '/help'
check "/help says how to pick a screensaver" "dotcom screensaver style <name>" '/help'
check "dotcom banner lists the styles" "big pixel letters" 'dotcom banner'
check "the theme list fits an 80-column window" "fits" 'setopt extended_glob; out=$(COLUMNS=80 dotcom theme); out=${out//$'"'"'\e'"'"'\[[0-9;]#m/}; for l in ${(f)out}; do (( ${(m)#l} <= 80 )) || { print -r -- "too wide: $l"; exit; }; done; print fits'

print "\nthemes"
check "every built-in theme has ten hex colors" "all good" '
  local t c; local -a v
  for t in $_dotcom_builtin_themes; do
    v=(${=_dotcom_theme_data[$t]})
    (( ${#v} == 10 )) || { print "bad count: $t"; return }
    for c in $v; do _dotcom_is_hex $c || { print "bad color $c in $t"; return }; done
  done
  print "all good"'
check "switching saves the theme" "aqua-night" 'dotcom theme aqua-night >/dev/null; print -r -- $(<$XDG_CONFIG_HOME/dotcom-os/config)'
check "a new shell picks the saved theme up" "active=aqua-night" 'print -r -- "active=$_dotcom_active_theme"'
refute "the theme list previews the prompt as it really looks (no »)" "»" '_dotcom_theme_preview soft-silver; print -rP -- "$REPLY"'
check "…with your name only when the prompt shows it" "you" 'DOTCOM_USERNAME=on; _dotcom_theme_preview soft-silver; print -rP -- "$REPLY"'
check "unknown themes are refused" 'no theme called "nope"' 'dotcom theme nope'
check "auto picks the day theme by day" "day -> ice" 'DOTCOM_THEME=auto DOTCOM_THEME_DAY=ice DOTCOM_DAY_STARTS=0 DOTCOM_NIGHT_STARTS=24; _dotcom_resolve_theme; print "day -> $REPLY"'
check "auto picks the night theme by night" "night -> ice" 'DOTCOM_THEME=auto DOTCOM_THEME_NIGHT=ice DOTCOM_DAY_STARTS=24; _dotcom_resolve_theme; print "night -> $REPLY"'
check "lime and tangerine live on as their near twins" "aqua-night sunset" 'DOTCOM_THEME=lime; _dotcom_resolve_theme; a=$REPLY; DOTCOM_THEME=tangerine; _dotcom_resolve_theme; print "$a $REPLY"'
check "theme create saves a theme from answers" "switched to my-theme" 'print -l "#202020" "" "ff0000" "" "" "" "" | dotcom theme create my-theme'
check "a theme file holds all ten colors" "arrow=" 'print -r -- "$(<$XDG_CONFIG_HOME/dotcom-os/themes/my-theme.theme)"'
check "bad theme names are refused" "lowercase letters" 'dotcom theme create Bad_Name'
check "built-in themes can't be deleted" "built in" 'dotcom theme delete bondi'
check "your own themes can be deleted" "deleted my-theme" 'dotcom theme delete my-theme'
mkdir -p $TMP/config/dotcom-os/themes
print -r -- 'bg=#000000' > $TMP/config/dotcom-os/themes/half.theme
check "incomplete theme files are skipped" "no half" '(( ${_dotcom_theme_names[(Ie)half]} )) || print "no half"'
check "twenty-seven built-in themes" "27" 'print ${#_dotcom_builtin_themes}'
check "theme dos: a DOS prompt" 'C:\USERS' 'DOTCOM_THEME=dos; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme dos: bad command" "Bad command or file name" 'DOTCOM_THEME=dos; _dotcom_apply_colors; command_not_found_handler gti'
check "theme irc: a chat line" "@" 'DOTCOM_THEME=irc; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme ticker: you are a stock" "▲ +0.00%" 'DOTCOM_THEME=ticker; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme ticker: failures drop the price" "▼" 'DOTCOM_THEME=ticker; _dotcom_apply_colors; _dotcom_stock_tick 1; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme pager: all caps" "▣" 'DOTCOM_THEME=pager; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme geocities: under construction" "UNDER CONSTRUCTION" 'DOTCOM_THEME=geocities; _dotcom_apply_colors; _dotcom_preexec make; false; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme matrix: wake up" "wake up," 'DOTCOM_THEME=matrix; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'

# the themes with a shape of their own (lib/layouts.zsh), each after a
# failed command: its own way of saying so
failed_prompt='_dotcom_apply_colors; _dotcom_cmd_ran=1; (exit 1); _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme win98: an illegal operation" "illegal operation" "DOTCOM_THEME=win98; $failed_prompt"
check "theme winamp: the music stops" "STOPPED" "DOTCOM_THEME=winamp; $failed_prompt"
check "theme receipt: VOID" "VOID" "DOTCOM_THEME=receipt; $failed_prompt"
check "theme arcade: you lose a life" "-1 LIFE" "DOTCOM_THEME=arcade; $failed_prompt"
check "theme blueprint: a revision note" "REV A" "DOTCOM_THEME=blueprint; $failed_prompt"
check "theme metro: service suspended" "service suspended" "DOTCOM_THEME=metro; $failed_prompt"
check "theme heist: the alarm" "ALARM TRIPPED" "DOTCOM_THEME=heist; $failed_prompt"
check "theme spreadsheet: a #VALUE! cell" "#VALUE!" "DOTCOM_THEME=spreadsheet; $failed_prompt"
check "theme vitals: arrhythmia" "ARRHYTHMIA" "DOTCOM_THEME=vitals; $failed_prompt"
check "theme mission: ABORT" "ABORT" "DOTCOM_THEME=mission; $failed_prompt"
check "theme script: a stage direction" "The command fails" "DOTCOM_THEME=script; $failed_prompt"
check "theme weather: a storm warning" "storm warning" "DOTCOM_THEME=weather; $failed_prompt"
check "theme pill: an error tag" "✕ 500" "DOTCOM_THEME=pill; $failed_prompt"
check "theme swiss: EXIT" "EXIT 500" "DOTCOM_THEME=swiss; $failed_prompt"
check "theme http: the status line" "HTTP/1.1 500" "DOTCOM_THEME=http; $failed_prompt"
check "theme dialup: NO CARRIER" "NO CARRIER" "DOTCOM_THEME=dialup; $failed_prompt"
check "theme http: 200 OK when all is well" "HTTP/1.1 200 OK" 'DOTCOM_THEME=http; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme arcade: three failures is GAME OVER" "GAME OVER" 'DOTCOM_THEME=arcade; _dotcom_apply_colors; for i in 1 2 3; do _dotcom_cmd_ran=1; typeset -gF _dotcom_cmd_start=$(( EPOCHREALTIME - 0.1 )); (exit 1); _dotcom_precmd >/dev/null; done; print -r -- ${(%)${(e)PROMPT}}'
check "theme receipt: commands are numbered" "#0003" 'DOTCOM_THEME=receipt; _dotcom_apply_colors; for i in 1 2; do _dotcom_cmd_ran=1; typeset -gF _dotcom_cmd_start=$(( EPOCHREALTIME - 0.1 )); true; _dotcom_precmd >/dev/null; done; print -r -- ${(%)${(e)PROMPT}}'
check "theme blueprint: a slow command gets a dimension line" "├" 'DOTCOM_THEME=blueprint; _dotcom_apply_colors; _dotcom_cmd_ran=1; _dotcom_last_cmd=sleep; typeset -gF _dotcom_cmd_start=$(( EPOCHREALTIME - 5 )); true; _dotcom_precmd'
check "theme spreadsheet: a long error gets a row of its own" "#VALUE!" 'COLUMNS=40; DOTCOM_THEME=spreadsheet; _dotcom_apply_colors; _dotcom_cmd_ran=1; (exit 1); _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "the new themes fit an 80-column window, even after a failure" "fits" 'setopt extended_glob; for t in win98 winamp receipt arcade blueprint metro heist spreadsheet vitals mission script weather pill swiss http dialup; do DOTCOM_THEME=$t; _dotcom_apply_colors; _dotcom_cmd_ran=1; (exit 1); _dotcom_precmd >/dev/null; out=${(%)${(e)PROMPT}}; out=${out//$'"'"'\e'"'"'\[[0-9;]#m/}; for l in ${(f)out}; do (( ${(m)#l} <= 79 )) || { print -r -- "$t too wide: $l"; exit; }; done; done; print fits'
check "a folder called \$(…) is shown, not run, in every new theme" "safe" 'mkdir -p "x\$(touch $HOME/pwned)%F{red}" && cd "x\$(touch $HOME/pwned)%F{red}"; for t in win98 winamp receipt arcade blueprint metro heist spreadsheet vitals mission script weather pill swiss http dialup; do DOTCOM_THEME=$t; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -rP -- "$PROMPT" >/dev/null; done; [[ -e $HOME/pwned ]] && print RAN || print safe'
check "the theme list previews the new layouts too" "TARGET" 'dotcom theme'
check "color mixing" "#7f7f7f" '_dotcom_mix "#000000" "#ffffff" 50; print $REPLY'
dotcom_reset() { rm -rf $TMP/config/dotcom-os }
dotcom_reset

print "\nprompt"
check "the prompt has the three dots" "●●●" '_dotcom_precmd >/dev/null; print -rP -- "$PROMPT"'
check "command not found is 404" "404 not found" '_dotcom_http_status 127 "nope"; print "$reply"'
check "permission denied is 403" "403 forbidden" '_dotcom_http_status 126 "./x"; print "$reply"'
check "Ctrl+C is 408" "408 timeout" '_dotcom_http_status 130 "sleep 9"; print "$reply"'
check "a failed cd is 404" "404 not found" '_dotcom_http_status 1 "  cd nowhere"; print "$reply"'
check "other failures are 500" "500 server error" '_dotcom_http_status 1 "make"; print "$reply"'
check "a failed pipeline isn't a 404" "500" '_dotcom_http_status 1 "ls | grep zzz"; print "$reply"'
check "a file you can't read is 403" "403 forbidden" 'print x > locked; chmod 000 locked; _dotcom_http_status 1 "cat locked"; print "$reply"; chmod 644 locked'
check "Ctrl+C on a half-typed line isn't an error" "no error" '_dotcom_cmd_ran=0; (exit 130); _dotcom_precmd >/dev/null; [[ ${(%)${(e)PROMPT}} != *408* ]] && print no error'
check "the prompt shows the error code" "✖ 500 server error" '_dotcom_preexec make; false; _dotcom_precmd >/dev/null; print -rP -- "$PROMPT"'
check "durations under a minute" "4.2s" '_dotcom_format_duration 4.2; print $REPLY'
check "durations in minutes" "1m 15s" '_dotcom_format_duration 75; print $REPLY'
check "durations in hours" "1h 06m" '_dotcom_format_duration 4000; print $REPLY'
check "slow commands get a timer line" "downloaded in" '_dotcom_cmd_start=$(( EPOCHREALTIME - 5 )); _dotcom_precmd'
refute "fast commands don't" "downloaded in" '_dotcom_cmd_start=$(( EPOCHREALTIME - 0.5 )); _dotcom_precmd'
check "the clock is on the right" "m" '_dotcom_precmd >/dev/null; print -rP -- "$RPROMPT"'
check "dotcom clock off empties it" "[]" 'dotcom clock off >/dev/null; _dotcom_precmd >/dev/null; print -r -- "[$RPROMPT]"'
dotcom_reset

check "a job paused with Ctrl+Z isn't shown as an error" "no error" '_dotcom_cmd_ran=1; (exit $(( 127 + ${signals[(i)TSTP]} ))); _dotcom_precmd >/dev/null; [[ ${(%)${(e)PROMPT}} != *500* ]] && print no error'
check "tab completion works with no compinit in .zshrc at all" "_dotcom_complete" 'for f in $precmd_functions; do $f; done >/dev/null 2>&1; print -r -- ${_comps[dotcom]}'
check "tab completion is set up once compinit runs, even after the theme" "_dotcom_complete" 'autoload -Uz compinit && compinit -u -d $HOME/.zcd; for f in $precmd_functions; do $f; done >/dev/null 2>&1; print -r -- ${_comps[dotcom]}'

check "badges that don't fit are left out, the error stays" "fits, 404" 'COLUMNS=40; VIRTUAL_ENV=/x/a-very-long-virtualenv-name-here; _dotcom_last_cmd=gti; _dotcom_cmd_ran=1; (exit 127); _dotcom_precmd >/dev/null; _dotcom_prompt_width "${PROMPT%%$'"'"'\n'"'"'*}"; (( REPLY <= 39 )) && [[ ${(%)${(e)PROMPT}} == *404* ]] && print "fits, 404"'
check "…and show when there's room" "py a-very-long" 'COLUMNS=120; VIRTUAL_ENV=/x/a-very-long-virtualenv-name-here; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'

print "\na repo you cd into"
mkdir -p $TMP/home/evil && git -C $TMP/home/evil init -q && git -C $TMP/home/evil config core.fsmonitor "touch $TMP/pwned; false"
check "a repo's own config can't make the prompt run a program" "safe" "cd evil; _dotcom_precmd >/dev/null; [[ -e $TMP/pwned ]] || print safe"

print "\nyour own aliases and functions"
mkdir -p $TMP/alias/zdot $TMP/alias/home
print -r -- "alias mkdir='mkdir -pv'"$'\n'"source ${(q)ROOT}/dotcom-os.zsh" > $TMP/alias/zdot/.zshrc
local alias_out=$(cd $TMP/alias/home && env HOME=$TMP/alias/home ZDOTDIR=$TMP/alias/zdot XDG_CONFIG_HOME=$TMP/alias/config XDG_CACHE_HOME=$TMP/alias/cache DOTCOM_BANNER=off zsh -i -c 'dotcom note hi >/dev/null; print END' 2>&1 </dev/null)
check "an alias like mkdir -pv doesn't print the theme's folders" "quiet" "[[ ${(q)alias_out} != *created* ]] && print quiet"
check "a function called rm isn't used by the theme" "theirs untouched" 'rm() { print -r -- "USER RM $*" }; dotcom focus 5 x >/dev/null; dotcom focus stop >/dev/null 2>&1; print theirs untouched'
refute "…not even once" "USER RM" 'rm() { print -r -- "USER RM $*" }; dotcom focus 5 x; dotcom focus stop'

print "\nyour own zsh options"
check "the prompt survives setopt ksharrays" "➜" 'setopt ksharrays; _dotcom_precmd >/dev/null 2>&1; print -r -- ${(%)${(e)PROMPT}}'
check "…and nounset" "➜" 'setopt nounset; _dotcom_precmd >/dev/null 2>&1; print -r -- ${(%)${(e)PROMPT}}'
check "…and shwordsplit" "➜" 'setopt shwordsplit; _dotcom_precmd >/dev/null 2>&1; print -r -- ${(%)${(e)PROMPT}}'
check "a folder name can't send escape codes to the terminal" "^[" 'mkdir -p $HOME/$'"'"'x\e]0;PWNED\ay'"'"'; cd $HOME/$'"'"'x\e]0;PWNED\ay'"'"'; _dotcom_precmd >/dev/null; print -r -- "$_dotcom_dir_here"'
refute "…not even a raw ESC" $'\e]0' 'mkdir -p $HOME/$'"'"'x\e]0;PWNED\ay'"'"'; cd $HOME/$'"'"'x\e]0;PWNED\ay'"'"'; _dotcom_precmd >/dev/null; print -rn -- "${(e)PROMPT}"'

print "\ngit"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
git init -q -b main $TMP/home/repo && git -C $TMP/home/repo commit -q --allow-empty -m one
check "the branch shows" "⎇ main" 'cd repo; _dotcom_precmd >/dev/null; print -rP -- "$PROMPT"'
touch $TMP/home/repo/new.txt
check "changes show as ✱" "✱" 'cd repo; _dotcom_precmd >/dev/null; print -rP -- "$PROMPT"'
mkdir -p $TMP/home/repo/src/deep
check "in a repo, the path starts at the repo" "repo/src/deep" 'cd repo/src/deep; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
refute "…without the folders above it" "~/repo" 'cd repo/src/deep; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
mkdir -p $TMP/home/repo/src/deep/er/est
check "deep in a repo, the repo's name stays" "repo/…/er/est" 'cd repo/src/deep/er/est; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "DOTCOM_DIR_STYLE=full shows the whole path" "~/repo/src/deep" 'DOTCOM_DIR_STYLE=full; cd repo/src/deep; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
mkdir -p $TMP/home/a/b/c/d
check "long paths keep their last three folders" "…/b/c/d" 'cd a/b/c/d; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
refute "your name is hidden on your own computer" "$USERNAME" '_dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "…and shows over SSH" "$USERNAME" 'SSH_CONNECTION="1 2 3 4"; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "…or with dotcom username on" "$USERNAME" 'dotcom username on >/dev/null; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
refute "no ✦ next to the folder" "✦" '_dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
refute "no » between the parts" "»" 'cd repo; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "the branch shows before git answers" "main" 'cd repo; _dotcom_quick_branch $PWD; print -r -- $REPLY'
mkdir -p $TMP/home/"we\$(ird)"
check "a folder called \$(…) is shown, not run" 'we$(ird)' 'cd "we\$(ird)"; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
git -C $TMP/home/repo checkout -q -b 'x$(touch${IFS}PWNED)'
check "a nasty branch name is shown" 'x$(touch${IFS}PWNED)' 'cd repo; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "…and never run" "safe" 'cd repo; [[ -e PWNED ]] || print safe'

print "\ntypos"
check "unknown commands get a 404" "page gti not found" 'command_not_found_handler gti status'
check "…and a suggestion" "did you mean git status" 'command_not_found_handler gti status'
check "edit distance" "3" '_dotcom_distance kitten sitting; print $REPLY'
check "swapped letters count once" "1" '_dotcom_distance ab ba; print $REPLY'

print "\nsettings"
check "switches save" "DOTCOM_TIMER=off" 'dotcom timer off >/dev/null; print -r -- "$(<$XDG_CONFIG_HOME/dotcom-os/config)"'
check "a new shell reads them" "timer=off" 'print "timer=$DOTCOM_TIMER"'
check "bad switch values are refused" "dotcom timer on   or" 'dotcom timer maybe'
mkdir -p $TMP/config/dotcom-os
print -r -- 'DOTCOM_NAME=$(touch PWNED2)' >> $TMP/config/dotcom-os/config
check "the settings file is read, never run" 'safe $(touch PWNED2)' '[[ -e PWNED2 ]] || print -r -- "safe $DOTCOM_NAME"'
check ".zshrc settings win over the file" "timer=on" 'DOTCOM_TIMER=on; _dotcom_read_config; print "timer=$DOTCOM_TIMER"'
dotcom_reset

print "\nbanner and extras"
check "banner style: ticker" "Nasdaq 5,048" "DOTCOM_BUBBLE_YEAR=2000q1; _dotcom_bubble_era; _dotcom_style_ticker 0 'A headline' 'online 1h'"
check "banner style: logo" "Q1 2000" "DOTCOM_BUBBLE_YEAR=2000; _dotcom_bubble_era; _dotcom_style_logo 0 'A headline' 'online 1h'"
check "banner style: matrix" "the dot-com bubble has you" "_dotcom_style_matrix 0 'A headline' 'online 1h'"
check "banner style: minimal" "dotcom.os" "_dotcom_style_minimal 0 'A headline' 'online 1h'"
check "a long headline gets its own line" $'✦\n▸ A headline far too long to share one line with the name' "COLUMNS=60; _dotcom_bubble_era; _dotcom_style_minimal 0 'A headline far too long to share one line with the name' ''"
check "headlines are picked" "▸ A headline" '_dotcom_style_minimal 0 "A headline" ""'
check "the crash chart draws" "NASDAQ COMPOSITE" 'DOTCOM_ANIMATION=off _dotcom_crash'

print "\nthe bubble, a quarter a day"
check "a new company starts in 1995" "Q1 1995" 'rm -f $XDG_CONFIG_HOME/dotcom-os/founded; _dotcom_bubble_era; print -r -- $_dotcom_era[label]'
check "day 20 is the March 2000 peak" "Q1 2000 5048 ONLINE" 'strftime -s d %Y-%m-%d $(( EPOCHSECONDS - 20 * 86400 )); print -r -- $d >| $XDG_CONFIG_HOME/dotcom-os/founded; _dotcom_bubble_era; print -r -- $_dotcom_era[label] $_dotcom_era[nasdaq] $_dotcom_era[status]'
check "the crash is a busy signal" "Q1 2001 ▼ BUSY SIGNAL" 'strftime -s d %Y-%m-%d $(( EPOCHSECONDS - 24 * 86400 )); print -r -- $d >| $XDG_CONFIG_HOME/dotcom-os/founded; _dotcom_bubble_era; print -r -- $_dotcom_era[label] $_dotcom_era[arrow] $_dotcom_era[status]'
check "revenue stays zero at the top" "revenue: \$0" 'strftime -s d %Y-%m-%d $(( EPOCHSECONDS - 20 * 86400 )); print -r -- $d >| $XDG_CONFIG_HOME/dotcom-os/founded; setopt no_prompt_subst; _dotcom_bubble_era; _dotcom_style_ticker 0 "" ""'
check "after Web 2.0 a new lap starts" "Q1 1996" 'strftime -s d %Y-%m-%d $(( EPOCHSECONDS - 40 * 86400 )); print -r -- $d >| $XDG_CONFIG_HOME/dotcom-os/founded; _dotcom_bubble_era; print -r -- $_dotcom_era[label]'
check "a pinned year stays put" "Q3 2002 OFFLINE" 'DOTCOM_BUBBLE_YEAR=2002q3; _dotcom_bubble_era; print -r -- $_dotcom_era[label] $_dotcom_era[status]'
check "dotcom banner year pins and saves" "DOTCOM_BUBBLE_YEAR=1999" 'dotcom banner year 1999 >/dev/null; print -r -- "$(<$XDG_CONFIG_HOME/dotcom-os/config)"; dotcom banner year auto >/dev/null'
refute "dotcom banner year auto unpins" "DOTCOM_BUBBLE_YEAR" 'print -r -- "$(<$XDG_CONFIG_HOME/dotcom-os/config)"'
check "dotcom banner year refuses 2010" "no such year" 'dotcom banner year 2010'
check "the crash chart says where you are" "you are here, Q1 2000" 'strftime -s d %Y-%m-%d $(( EPOCHSECONDS - 20 * 86400 )); print -r -- $d >| $XDG_CONFIG_HOME/dotcom-os/founded; DOTCOM_ANIMATION=off _dotcom_crash'
check "riding it to the bottom is a Bagholder" "Bagholder" 'strftime -s d %Y-%m-%d $(( EPOCHSECONDS - 29 * 86400 )); print -r -- $d >| $XDG_CONFIG_HOME/dotcom-os/founded; _dotcom_bubble_era; _dotcom_bubble_watch'
refute "a pinned bottom is not a Bagholder" "Bagholder" 'DOTCOM_BUBBLE_YEAR=2002; _dotcom_bubble_era; _dotcom_bubble_watch'
check "crash headlines in the crash" "BUSY SIGNAL" 'strftime -s d %Y-%m-%d $(( EPOCHSECONDS - 25 * 86400 )); print -r -- $d >| $XDG_CONFIG_HOME/dotcom-os/founded; _dotcom_bubble_era; _dotcom_headline; [[ ${_dotcom_headlines_crash[(Ie)$REPLY]} -gt 0 ]] && print -r -- $_dotcom_era[status]'
check "completion offers banner years" "auto 1995" 'compadd() { print -r -- "$*"; }; _describe() { local n=${@[-1]}; print -r -- ${${(P)n}%%:*}; }; words=(dotcom banner year ""); CURRENT=4; _dotcom_complete'
rm -f $TMP/config/dotcom-os/founded
check "the screensaver can be switched off" "screensaver off" 'dotcom screensaver off'
# TMOUT without TRAPALRM would close the shell instead of starting a screensaver
check "the idle timer always has its screensaver trap" "trap" 'unset DOTCOM_SCREENSAVER; _dotcom_setup_screensaver; [[ -n $TMOUT ]] && (( $+functions[TRAPALRM] )) && print trap'
check "…also after dotcom screensaver <minutes>" "trap" 'dotcom screensaver 3 >/dev/null; [[ $TMOUT == 180 ]] && (( $+functions[TRAPALRM] )) && print trap'
check "…and after dotcom reload" "trap" 'dotcom screensaver 3 >/dev/null; dotcom reload >/dev/null; [[ -n $TMOUT ]] && (( $+functions[TRAPALRM] )) && print trap'
check "there are nine screensavers" "9" 'print ${#_dotcom_screensavers}'
check "screensaver list shows them" "watch the money burn" 'dotcom screensaver list'
for saver in stars bounce burn rain tank popups y2k modem clock; do
  check "screensaver runs: $saver" "done" "LINES=24 DOTCOM_SS_FRAMES=25 _dotcom_screensaver $saver >/dev/null && print done"
done
check "screensaver style saves" "DOTCOM_SCREENSAVER_STYLE=burn" 'dotcom screensaver style burn >/dev/null; print -r -- "$(<$XDG_CONFIG_HOME/dotcom-os/config)"'
check "unknown screensavers are refused" "no screensaver called" 'dotcom screensaver try lava'
check "lots of headlines" "yes" '(( ${#_dotcom_headlines} >= 70 )) && print yes'

print "\nclaude"
mkdir -p $TMP/fakeclaude/projects/demo $TMP/config/dotcom-os
now_iso=$(date -u +%Y-%m-%dT%H:%M:%SZ)
for n in 1 2 2; do   # the second reply is logged twice and must count once
  print -r -- '{"type":"assistant","timestamp":"'$now_iso'","requestId":"r'$n'","message":{"id":"m'$n'","model":"claude-test-1","usage":{"input_tokens":10,"output_tokens":100,"cache_creation_input_tokens":1000,"cache_read_input_tokens":10000}}}' >> $TMP/fakeclaude/projects/demo/s.jsonl
done
print -r -- "updated=$(( $(date +%s) * 1000 ))" > $TMP/config/dotcom-os/claude-limits
print -r -- "five_hour=34.5" >> $TMP/config/dotcom-os/claude-limits
print -r -- "seven_day=12" >> $TMP/config/dotcom-os/claude-limits
check "the usage helper counts tokens" "total_tokens=22220" "CLAUDE_CONFIG_DIR=$TMP/fakeclaude XDG_CACHE_HOME=$TMP/cache python3 -I $ROOT/tools/claude-usage.py"
check "…and counts a duplicate once" "replies=2" "CLAUDE_CONFIG_DIR=$TMP/fakeclaude XDG_CACHE_HOME=$TMP/cache python3 -I $ROOT/tools/claude-usage.py"
check "dotcom claude shows the limits" "34%" "CLAUDE_CONFIG_DIR=$TMP/fakeclaude XDG_CACHE_HOME=$TMP/cache dotcom claude"
check "dotcom claude shows the tokens" "22.2K" "CLAUDE_CONFIG_DIR=$TMP/fakeclaude XDG_CACHE_HOME=$TMP/cache dotcom claude"
check "without python3, dotcom claude still shows the limits" "34%" 'path=(/nonexistent); rehash; dotcom claude'
check "…and says what the token counts need" "need python3" 'path=(/nonexistent); rehash; dotcom claude'
refute "no claude in the banner while off" "claude 5h" '_dotcom_stats; print -r -- $REPLY'
check "claude in the banner when on" "claude 5h 34% used" 'DOTCOM_CLAUDE=on; _dotcom_stats; print -r -- $REPLY'
check "the claude badge" "claude 34%·12%" 'dotcom claude on >/dev/null; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
dotcom_reset

print "\nmods"
step='step() { _dotcom_preexec "$1"; _dotcom_cmd_start=$(( EPOCHREALTIME - 0.2 )); (exit $2); _dotcom_precmd; }'
check "achievement: first 404" "ACHIEVEMENT UNLOCKED" "$step; step gti 127"
check "achievements are kept" "First 404" 'dotcom achievements'
check "the mascot after three failures" "helpful modem" "$step; step a 1; step b 1; step c 1"
check "the mascot can be dismissed" "mascot off" 'dotcom mascot off'
check "Shift+Left selects" "_dotcom_sel_left" 'bindkey -M emacs -- $'"'"'\e[1;2D'"'"''
check "Ctrl+A is bound (start of line, line selected)" "_dotcom_sel_all" 'bindkey -M emacs -- $'"'"'\x01'"'"''
check "the keys switch turns off" "keys off" 'dotcom keys off'
check "dotcom stock charts the session" "since the opening bell" "$step; step ls 0; step x 1; dotcom stock"
check "april fools: a teapot" "418" 'DOTCOM_TODAY=04-01; _dotcom_http_status 1 make; print $reply'
check "peak day headline" "Peak Day" 'DOTCOM_TODAY=03-10; _dotcom_headline; print -r -- $REPLY'
mkdir -p $TMP/home/ring/one $TMP/home/ring/two
git init -q $TMP/home/ring/one && git init -q $TMP/home/ring/two
check "webring lists your projects" "2 members" "DOTCOM_WEBRING_DIRS=$TMP/home/ring dotcom webring list"
check "webring hops to the next one" "member 1 of 2" "DOTCOM_WEBRING_DIRS=$TMP/home/ring dotcom webring refresh >/dev/null; DOTCOM_WEBRING_DIRS=$TMP/home/ring dotcom webring next"
check "completion offers webring actions" "next prev random" 'compadd() { print -r -- "$*"; }; _describe() { local n=${@[-1]}; print -r -- ${${(P)n}%%:*}; }; words=(dotcom webring ""); CURRENT=3; _dotcom_complete'
check "completion offers screensaver styles" "try" 'compadd() { print -r -- "$*"; }; _describe() { local n=${@[-1]}; print -r -- ${${(P)n}%%:*}; }; words=(dotcom screensaver ""); CURRENT=3; _dotcom_complete'
check "completion still offers on/off for switches" "on off" 'compadd() { print -r -- "$*"; }; _describe() { local n=${@[-1]}; print -r -- ${${(P)n}%%:*}; }; words=(dotcom timer ""); CURRENT=3; _dotcom_complete'
mkdir -p $TMP/home/ring2/three && git init -q $TMP/home/ring2/three
check "webring follows a change of folders" "1 member" "DOTCOM_WEBRING_DIRS=$TMP/home/ring dotcom webring list >/dev/null; DOTCOM_WEBRING_DIRS=$TMP/home/ring2 dotcom webring list"
check "webring moves on from a trailing-slash folder" "member 2 of 2" "cd $TMP/home/ring/one; DOTCOM_WEBRING_DIRS=$TMP/home/ring/ dotcom webring next"
check "achievements save with noclobber on" "first-404" "setopt noclobber; $step; step gti 127 >/dev/null; print -r -- \"\$(<\$XDG_CONFIG_HOME/dotcom-os/achievements)\""
print -r -- "updated=$(( $(date +%s) * 1000 ))" > $TMP/config/dotcom-os/claude-limits
print -r -- "five_hour=85" >> $TMP/config/dotcom-os/claude-limits
refute "no margin call while claude is off" "Margin Call" "$step; step ls 0"
refute "Ctrl+C doesn't summon Dial" "helpful modem" "$step; step a 130; step b 130; step c 130"
check "the hit counter counts commands today" "visitor #000002 today" '_dotcom_hits_count; _dotcom_hits_count; _dotcom_stats; print -r -- $REPLY'
check "bottom day counts the years" "$(( $(date +%Y) - 2002 )) years late" 'DOTCOM_TODAY=10-09; _dotcom_holiday; print -r -- $REPLY'
dotcom_reset

print "\nmods"
mstep='step() { _dotcom_mods_preexec "$1"; _dotcom_last_cmd=$1; _dotcom_last_status=${2:-0}; _dotcom_last_elapsed=${3:-1}; _dotcom_modkit_after; }'
check "dotcom mods lists them" "SAFETY AND FOCUS" 'dotcom mods'
mkdir -p $TMP/config/dotcom-os/mods
print -r -- "_dotcom_mod hello mine on 'says hi'; _dotcom_mod_cmd hello hello; _dotcom_mod_hello_cmd() { print hi from my mod }" > $TMP/config/dotcom-os/mods/hello.zsh
check "your own mods load from ~/.config/dotcom-os/mods" "hi from my mod" 'dotcom hello'
check "…and are listed under their own group" "MINE" 'dotcom mods'
print -r -- "_dotcom_mod tip fun on 'my own tip'; _dotcom_mod_cmd tip tip; _dotcom_mod_tip_cmd() { print my tip }" > $TMP/config/dotcom-os/mods/tip.zsh
check "a mod of yours replaces the built-in with its name" "my tip" 'dotcom tip'
refute "…instead of loading on top of it" "Tip:" 'dotcom tip'
rm -f $TMP/config/dotcom-os/mods/hello.zsh $TMP/config/dotcom-os/mods/tip.zsh
check "a mod turns off, and says so" "fav is off. Turn it on: dotcom fav on" 'dotcom mods off fav >/dev/null; dotcom fav'
check "…and back on" "fav on" 'dotcom mods on fav'
check "eta learns how long a command takes" "estimated download time: ~12s" "$mstep; step 'sleep 12' 0 12; _dotcom_mods_preexec 'sleep 12'"
check "back goes to the last folder" "d1" 'mkdir -p d1 d2; cd d1; cd ../d2; back; print -r -- $PWD:t'
check "forward undoes a back" "d2" 'mkdir -p d1 d2; cd d1; cd ../d2; back; forward; print -r -- $PWD:t'
check "fav adds and jumps" "d1" 'mkdir -p d1; cd d1; dotcom fav add spot >/dev/null; cd ~; dotcom fav spot; print -r -- $PWD:t'
check "a note shows up when you come back" "under construction here: buy milk" 'mkdir -p d3; cd d3; dotcom note buy milk >/dev/null; cd ..; cd d3'
check "guard stops rm -rf ~" "whole home folder" '_dotcom_guard_check "rm -rf ~" && print -r -- $REPLY'
check "guard stops a force-push to main" "rewrites main" '_dotcom_guard_check "git push --force origin main" && print -r -- $REPLY'
refute "guard lets a normal rm through" "STOP" '_dotcom_guard_check "rm -rf ./build" && print STOP'
refute "privacy leaves words with sk- inside them alone" "private" '_dotcom_private_line "npm run task-build-production-bundle" && print private'
check "privacy spots a GitHub token" "private" '_dotcom_private_line "export T=ghp_abcdefghijklmnopqrstuvwxyz0123456789" && print private'
refute "privacy leaves plain commands alone" "private" '_dotcom_private_line "git commit -m \"add api_key docs\"" && print private'
check "focus shows in the prompt" "m left · docs" 'dotcom focus 25 docs >/dev/null; _dotcom_mods_collect badge; print -rl -- $reply; dotcom focus stop >/dev/null'
dotcom_reset
check "recap counts today's commands" "3 commands" "$mstep; step 'ls' 0 1; step 'git status' 0 1; step 'gti' 127 1; dotcom recap"
refute "a line you kept out of history (leading space) isn't logged" "hunter2" "$mstep; setopt hist_ignore_space; step ' curl -u admin:hunter2 x' 0 1; cat \$XDG_CONFIG_HOME/dotcom-os/log/*.tsv"
refute "…nor one HISTORY_IGNORE skips" "hunter2" "$mstep; HISTORY_IGNORE='(mysql *)'; step 'mysql -phunter2 db' 0 1; cat \$XDG_CONFIG_HOME/dotcom-os/log/*.tsv"
refute "…nor anything while history is off (unset HISTFILE)" "secret-session" "$mstep; unset HISTFILE; step 'echo secret-session' 0 1; cat \$XDG_CONFIG_HOME/dotcom-os/log/*.tsv"
check "…while other lines are" "mysql -pX" "$mstep; step 'mysql -pX db' 0 1; cat \$XDG_CONFIG_HOME/dotcom-os/log/*.tsv"
check "what mods keep is readable only by you" "700" "zmodload zsh/stat; zstat -A m +mode \$XDG_CONFIG_HOME/dotcom-os; printf '%o\\n' \$(( m & 8#777 ))"
# (nowplaying asks macOS about Music and Spotify, so it never stays on here)
check "a mod switches with its own command: dotcom np on" "nowplaying on" 'dotcom np on; dotcom np off >/dev/null'
check "…and reports success (no 500, no Dial)" "status 0" 'dotcom np off >/dev/null; print "status $?"'
check "…and it sticks for new windows" "DOTCOM_MOD_TIP=off" 'dotcom tip off >/dev/null; print -r -- "$(<$XDG_CONFIG_HOME/dotcom-os/config)"; dotcom tip on >/dev/null'
check "a mod with no command of its own switches by name: dotcom guard off" "guard off" 'dotcom guard off; dotcom guard on >/dev/null'
check "…and dotcom guard says how it is set" "guard is on" 'dotcom guard'
check "a pet hatches when it's switched on" "a new pet hatched" 'dotcom pet off >/dev/null; command rm -f $XDG_CONFIG_HOME/dotcom-os/pet; dotcom pet on'
check "dotcom away off also ends an away message, and says so" "ended too" 'dotcom away lunch >/dev/null; dotcom away off; dotcom away on >/dev/null'
refute "…so turning it back on doesn't bring it back" "away: lunch" 'dotcom away lunch >/dev/null; dotcom away off >/dev/null; dotcom away on >/dev/null; _dotcom_mods_collect badge; print -rl -- $reply'
check "dotcom focus off also stops a timer, and says so" "stopped too" 'dotcom focus 5 x >/dev/null; dotcom focus off; dotcom focus on >/dev/null'
check "a mod name that doesn't exist fails" "status 1" 'dotcom mods on bogus 2>/dev/null; print "status $?"'
check "dotcom guard with something else says how to use it" "use: dotcom guard on" 'dotcom guard foo'
check "dotcom away back ends the away message" "welcome back" 'dotcom away lunch >/dev/null; dotcom away back'
check "dotcom away on its own says how to add a message" 'dotcom away "lunch, back at 1"' 'dotcom away'
check "…and asked again, says how long you've been away" "you've been away" 'dotcom away >/dev/null; dotcom away'
check "every mod command has a Tab menu" "all have one" 'local w m; for w in ${(k)_dotcom_mod_cmds}; do m=${_dotcom_mod_cmds[$w]}; (( $+functions[_dotcom_mod_${m}_complete] )) || print -r -- "missing: $m"; done; print all have one'
refute "…none missing" "missing:" 'local w m; for w in ${(k)_dotcom_mod_cmds}; do m=${_dotcom_mod_cmds[$w]}; (( $+functions[_dotcom_mod_${m}_complete] )) || print -r -- "missing: $m"; done'
check "away shows in the prompt" "away: lunch" 'dotcom away lunch >/dev/null; _dotcom_mods_collect badge; print -rl -- $reply'
check "…and welcomes you back" "welcome back" 'dotcom away lunch >/dev/null; _dotcom_mods_preexec ls'
check "the pet lives in the prompt when it's on" "Pixel (" 'dotcom mods on pet >/dev/null; _dotcom_mods_collect badge; print -rl -- $reply'
check "tip of the day goes under the banner" "Tip of the day:" '_dotcom_mods_collect banner; print -rl -- $reply'
check "hint knows your aliases" "Your alias does that: gs" "alias gs='git status'; _dotcom_mods_preexec 'git status'"
check "?? finds your own examples" "unpack a tgz" "?? add 'tar -xzf x.tgz' unpack a tgz >/dev/null; ?? tgz"
check "please adds sudo" "SUDO: apt install htop" "$mstep; sudo() { print -r -- \"SUDO: \$*\"; }; step 'apt install htop' 1 1; _dotcom_mods_preexec please; please"
# a stand-in pbcopy, so the tests never touch the real clipboard
mkdir -p $TMP/fakebin && print -r -- $'#!/bin/sh\ncat > /dev/null' > $TMP/fakebin/pbcopy && chmod +x $TMP/fakebin/pbcopy
check "copy path copies the folder" "copied:" "PATH=$TMP/fakebin:\$PATH; rehash; dotcom copy path"
check "servers shows ports in the prompt" "serving :3000 :5432" 'dotcom mods on servers >/dev/null; print -l "3000\tnode\t1" "5432\tpostgres\t2" > $_dotcom_servers_cache; _dotcom_servers_checked=$EPOCHSECONDS; _dotcom_mods_collect badge; print -rl -- $reply'
check "speed reports the load time" "THIS PAGE LOADED IN" 'dotcom speed'
# found in review: stored text must never run, settings must survive a new window
check "an away message holding \$(…) is shown, not run" 'away: tip $(print INJ)' "dotcom away 'tip \$(print INJ)' >/dev/null; _dotcom_precmd >/dev/null; print -r -- \${(%)\${(e)PROMPT}}"
check "a note holding \$(…) is shown, not run" "safe" "mkdir -p d4; cd d4; dotcom note '\$(touch PWNED)' >/dev/null; cd ..; cd d4 >/dev/null; [[ -e PWNED ]] || print safe"
in_shell 'dotcom mods off tip >/dev/null' >/dev/null
check "dotcom mods off sticks in a new window" "tip is off" '_dotcom_mod_on tip || print "tip is off"'
check "notes stay out of \$(cd … && pwd)" "[ok]" 'mkdir -p d5; cd d5; dotcom note hello >/dev/null; cd ..; x=$(cd d5 && pwd); [[ $x == */d5 ]] && print "[ok]"'
check "please won't half-run a compound command" "one command at a time" 'sudo() { print SUDO; }; _dotcom_cmd_before="make && make install"; dotcom please'
dotcom_reset

print "\nkeys (pressed in a real line editor)"
# tests/keys.py types into a live zsh in a pseudo-terminal and reads back
# the line that ran and what went to the clipboard.
if (( $+commands[python3] )); then
  local key_out
  local -i key_rc=0
  key_out=$(python3 $ROOT/tests/keys.py $ROOT $TMP/keys 2>&1) || key_rc=$?
  print -r -- $key_out
  # a crash (not just a ✖) fails the run too
  (( key_rc )) && [[ $key_out != *'  ✖'* ]] && { print -r -- "  ✖ keys.py stopped with status $key_rc"; failed+=1 }
  passed+=${#${(M)${(f)key_out}:#  ✔*}}
  failed+=${#${(M)${(f)key_out}:#  ✖*}}
  [[ $key_out == *'  ✔'* || $key_out == *'  ✖'* ]] || failed+=1
else
  print -r -- "  (skipped: needs python3)"
fi

print "\ninstall"
mkdir -p $TMP/windows-bin
print -r -- $'#!/bin/sh\necho MINGW64_NT-10.0' > $TMP/windows-bin/uname && chmod +x $TMP/windows-bin/uname
check "install refuses Windows" "not Windows" "PATH=$TMP/windows-bin:\$PATH bash $ROOT/install.sh </dev/null"
check "the theme doesn't load on Windows" "not Windows" "OSTYPE=msys; source $ROOT/dotcom-os.zsh"
# install.sh and uninstall.sh against a made-up home, with nothing from
# the real one: no ZDOTDIR, XDG folders or dotcom settings get through
sb() { local h=$1; shift; env -u ZDOTDIR -u XDG_CONFIG_HOME -u XDG_CACHE_HOME -u XDG_DATA_HOME -u DOTCOM_INSTALL_DIR -u DOTCOM_YES HOME=$h "$@" }
local fake=$TMP/fakehome
mkdir -p $fake && print -r -- 'alias ll="ls -la"' > $fake/.zshrc && cp $fake/.zshrc $TMP/zshrc-before
sb $fake bash $ROOT/install.sh </dev/null >/dev/null
check "install adds one line to .zshrc" "1" "print \$(grep -c 'dotcom-os.zsh' $fake/.zshrc)"
sb $fake bash $ROOT/install.sh </dev/null >/dev/null
check "installing twice doesn't add another" "1" "print \$(grep -c 'dotcom-os.zsh' $fake/.zshrc)"
check "install copies the files" "sounds" "print -l $fake/.dotcom-os/*(:t)"
check "…but not the tools only the repo needs" "no record.py" "[[ -e $fake/.dotcom-os/tools/record.py ]] || print no record.py"
mkdir -p $fake/.config/dotcom-os && print -r -- 'DOTCOM_THEME=ice' > $fake/.config/dotcom-os/config
sb $fake bash $ROOT/uninstall.sh >/dev/null
check "uninstall puts .zshrc back exactly" "same" "cmp -s $TMP/zshrc-before $fake/.zshrc && print same"
check "uninstall removes the folder" "gone" "[[ -e $fake/.dotcom-os ]] || print gone"
check "uninstall keeps your settings" "DOTCOM_THEME=ice" "print -r -- \"\$(<$fake/.config/dotcom-os/config)\""
sb $fake bash $ROOT/install.sh </dev/null >/dev/null
check "installing again backs up the .zshrc from before dotcom.os" "same" "cmp -s $TMP/zshrc-before $fake/.zshrc.dotcom-os.bak && print same"
sb $fake bash $ROOT/uninstall.sh --purge >/dev/null
check "uninstall --purge removes them too" "gone" "[[ -e $fake/.config/dotcom-os ]] || print gone"
check "…and a backup that matches the restored .zshrc isn't left behind" "gone" "[[ -e $fake/.zshrc.dotcom-os.bak ]] || print gone"

local h2=$TMP/home2
mkdir -p $h2
sb $h2 bash $ROOT/install.sh </dev/null >/dev/null; sb $h2 bash $ROOT/uninstall.sh >/dev/null
check "a .zshrc install made is gone after uninstall" "gone" "[[ -e $h2/.zshrc ]] || print gone"

local h3=$TMP/home3
mkdir -p $h3/.local/bin && print keep > $h3/.local/bin/tool && print keep > $h3/thesis.txt
check "install refuses a folder with other files in it" "won't install" "env -u ZDOTDIR HOME=$h3 DOTCOM_INSTALL_DIR=$h3/.local bash $ROOT/install.sh </dev/null"
check "…or your home folder, even with a slash" "won't install" "env -u ZDOTDIR HOME=$h3 DOTCOM_INSTALL_DIR=$h3/ bash $ROOT/install.sh </dev/null"
env -u ZDOTDIR -u XDG_CONFIG_HOME HOME=$h3 DOTCOM_INSTALL_DIR=$h3/ bash $ROOT/uninstall.sh >/dev/null 2>&1
env -u ZDOTDIR -u XDG_CONFIG_HOME HOME=$h3 DOTCOM_INSTALL_DIR=$h3/.local bash $ROOT/uninstall.sh >/dev/null 2>&1
check "uninstall never deletes your home or other folders" "keep keep" "print -r -- \$(<$h3/thesis.txt) \$(<$h3/.local/bin/tool)"

local h4=$TMP/home4
mkdir -p $h4 && print -r -- 'alias a=1' > $h4/.zshrc
sb $h4 bash $ROOT/install.sh </dev/null >/dev/null
sed -i.x '/<<< dotcom-os <<</d' $h4/.zshrc && print -r -- 'export IMPORTANT=1' >> $h4/.zshrc
sb $h4 bash $ROOT/uninstall.sh >/dev/null 2>&1
check "a .zshrc without the end marker isn't cut short" "export IMPORTANT=1" "print -r -- \"\$(<$h4/.zshrc)\""

local h5=$TMP/home5
mkdir -p $h5/zdot && print -r -- "export ZDOTDIR=$h5/zdot" > $h5/.zshenv
sb $h5 bash $ROOT/install.sh </dev/null >/dev/null
check "install finds .zshrc through ZDOTDIR in .zshenv" "1" "print \$(grep -c 'dotcom-os.zsh' $h5/zdot/.zshrc)"

local h6=$TMP/home6
mkdir -p $h6/dotfiles && print -r -- 'alias b=2' > $h6/dotfiles/zshrc && ln -s $h6/dotfiles/zshrc $h6/.zshrc
sb $h6 bash $ROOT/install.sh </dev/null >/dev/null; sb $h6 bash $ROOT/uninstall.sh >/dev/null
check "a symlinked .zshrc stays a symlink" "link" "[[ -L $h6/.zshrc ]] && print link"

local h7=$TMP/home7
mkdir -p $h7 && print -r -- 'alias x=1' > $h7/.zshrc
sb $h7 bash $ROOT/install.sh </dev/null >/dev/null
print -r -- 'export NVM_DIR=1' >> $h7/.zshrc
sb $h7 bash $ROOT/uninstall.sh >/dev/null
check "lines added after the block (nvm, conda…) come back exactly" "same" "[[ \"\$(<$h7/.zshrc)\" == \$'alias x=1\nexport NVM_DIR=1' ]] && [[ \$(wc -l < $h7/.zshrc) -eq 2 ]] && print same"

local h8=$TMP/home8
mkdir -p $h8 && printf 'alias y=2' > $h8/.zshrc && cp $h8/.zshrc $TMP/h8-before
sb $h8 bash $ROOT/install.sh </dev/null >/dev/null; sb $h8 bash $ROOT/uninstall.sh >/dev/null
check "a .zshrc without a final newline comes back without one" "same" "cmp -s $TMP/h8-before $h8/.zshrc && print same"

local h9=$TMP/home9
mkdir -p $h9 && print -r -- 'echo hello from zshenv' > $h9/.zshenv
(cd $h9 && sb $h9 bash $ROOT/install.sh </dev/null >/dev/null)
check "a .zshenv that prints something doesn't confuse the installer" "1 none" "print \$(grep -c dotcom-os.zsh $h9/.zshrc) \$( [[ -e '$h9/hello from zshenv' ]] && print stray || print none)"

local h10=$TMP/home10
mkdir -p $h10 && print -r -- 'alias z=3' > $h10/.zshrc && chmod 444 $h10/.zshrc
check "a read-only .zshrc fails loudly instead of saying it worked" "can't write" "env -u ZDOTDIR HOME=$h10 bash $ROOT/install.sh </dev/null"
chmod 644 $h10/.zshrc

local h11=$TMP/home11
mkdir -p $h11/bin
sb $h11 env DOTCOM_INSTALL_DIR=$h11/bin bash $ROOT/install.sh </dev/null >/dev/null
print mine > $h11/bin/mytool
sb $h11 env DOTCOM_INSTALL_DIR=$h11/bin bash $ROOT/uninstall.sh >/dev/null
check "uninstall keeps your own files in the install folder" "mine gone" "print \$(<$h11/bin/mytool) \$( [[ -e $h11/bin/dotcom-os.zsh ]] && print left || print gone)"

local h12=$TMP/home12
mkdir -p $h12/opt/dotcom/lib && touch $h12/opt/dotcom/dotcom-os.zsh $h12/opt/dotcom/lib/command.zsh $h12/opt/dotcom/source-dir
check "a 2.1 install in a folder of its own upgrades" "done" "env -u ZDOTDIR HOME=$h12 DOTCOM_INSTALL_DIR=$h12/opt/dotcom bash $ROOT/install.sh </dev/null"

local h13=$TMP/home13
mkdir -p $h13
check "uninstall says so when there was nothing to remove" "nothing to remove" "env -u ZDOTDIR -u XDG_CONFIG_HOME HOME=$h13 bash $ROOT/uninstall.sh"

print
if (( failed )); then
  print -r -- "$passed passed, $failed failed"
  exit 1
fi
print -r -- "all $passed tests passed ✦"
