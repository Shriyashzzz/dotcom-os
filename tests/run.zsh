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
print -r -- "source ${(q)ROOT}/dotcom-os.zsh" > $TMP/zdot/.zshrc

integer passed=0 failed=0

# Runs zsh code in a fresh shell with the theme loaded; prints its output
# without colors.
in_shell() {
  local out
  out=$(cd $TMP/home && env HOME=$TMP/home ZDOTDIR=$TMP/zdot XDG_CONFIG_HOME=$TMP/config \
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
check "unknown themes are refused" 'no theme called "nope"' 'dotcom theme nope'
check "auto picks the day theme by day" "day -> ice" 'DOTCOM_THEME=auto DOTCOM_THEME_DAY=ice DOTCOM_DAY_STARTS=0 DOTCOM_NIGHT_STARTS=24; _dotcom_resolve_theme; print "day -> $REPLY"'
check "auto picks the night theme by night" "night -> lime" 'DOTCOM_THEME=auto DOTCOM_THEME_NIGHT=lime DOTCOM_DAY_STARTS=24; _dotcom_resolve_theme; print "night -> $REPLY"'
check "theme create saves a theme from answers" "switched to my-theme" 'print -l "#202020" "" "ff0000" "" "" "" "" | dotcom theme create my-theme'
check "a theme file holds all ten colors" "arrow=" 'print -r -- "$(<$XDG_CONFIG_HOME/dotcom-os/themes/my-theme.theme)"'
check "bad theme names are refused" "lowercase letters" 'dotcom theme create Bad_Name'
check "built-in themes can't be deleted" "built in" 'dotcom theme delete bondi'
check "your own themes can be deleted" "deleted my-theme" 'dotcom theme delete my-theme'
mkdir -p $TMP/config/dotcom-os/themes
print -r -- 'bg=#000000' > $TMP/config/dotcom-os/themes/half.theme
check "incomplete theme files are skipped" "no half" '(( ${_dotcom_theme_names[(Ie)half]} )) || print "no half"'
check "thirteen built-in themes" "13" 'print ${#_dotcom_builtin_themes}'
check "theme dos: a DOS prompt" 'C:\USERS' 'DOTCOM_THEME=dos; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme dos: bad command" "Bad command or file name" 'DOTCOM_THEME=dos; _dotcom_apply_colors; command_not_found_handler gti'
check "theme irc: a chat line" "@" 'DOTCOM_THEME=irc; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme ticker: you are a stock" "▲ +0.00%" 'DOTCOM_THEME=ticker; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme ticker: failures drop the price" "▼" 'DOTCOM_THEME=ticker; _dotcom_apply_colors; _dotcom_stock_tick 1; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme pager: all caps" "▣" 'DOTCOM_THEME=pager; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme geocities: under construction" "UNDER CONSTRUCTION" 'DOTCOM_THEME=geocities; _dotcom_apply_colors; _dotcom_preexec make; false; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
check "theme matrix: wake up" "wake up," 'DOTCOM_THEME=matrix; _dotcom_apply_colors; _dotcom_precmd >/dev/null; print -r -- ${(%)${(e)PROMPT}}'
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
check "the prompt shows the error code" "✖ 500 server error" '_dotcom_preexec make; false; _dotcom_precmd >/dev/null; print -rP -- "$PROMPT"'
check "durations under a minute" "4.2s" '_dotcom_format_duration 4.2; print $REPLY'
check "durations in minutes" "1m 15s" '_dotcom_format_duration 75; print $REPLY'
check "durations in hours" "1h 06m" '_dotcom_format_duration 4000; print $REPLY'
check "slow commands get a timer line" "downloaded in" '_dotcom_cmd_start=$(( EPOCHREALTIME - 5 )); _dotcom_precmd'
refute "fast commands don't" "downloaded in" '_dotcom_cmd_start=$(( EPOCHREALTIME - 0.5 )); _dotcom_precmd'
check "the clock is on the right" "m" '_dotcom_precmd >/dev/null; print -rP -- "$RPROMPT"'
check "dotcom clock off empties it" "[]" 'dotcom clock off >/dev/null; _dotcom_precmd >/dev/null; print -r -- "[$RPROMPT]"'
dotcom_reset

print "\ngit"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
git init -q -b main $TMP/home/repo && git -C $TMP/home/repo commit -q --allow-empty -m one
check "the branch shows" "⎇ main" 'cd repo; _dotcom_precmd >/dev/null; print -rP -- "$PROMPT"'
touch $TMP/home/repo/new.txt
check "changes show as ✱" "✱" 'cd repo; _dotcom_precmd >/dev/null; print -rP -- "$PROMPT"'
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
check "completion offers banner years" "auto 1995" 'compadd() { print -r -- "$*"; }; words=(dotcom banner year ""); CURRENT=4; _dotcom_complete'
rm -f $TMP/config/dotcom-os/founded
check "the screensaver can be switched off" "screensaver off" 'dotcom screensaver off'
check "there are eight screensavers" "8" 'print ${#_dotcom_screensavers}'
check "screensaver list shows them" "watch the money burn" 'dotcom screensaver list'
for saver in stars bounce burn rain tank popups y2k modem; do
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
check "dotcom stock charts the session" "since the opening bell" "$step; step ls 0; step x 1; dotcom stock"
check "april fools: a teapot" "418" 'DOTCOM_TODAY=04-01; _dotcom_http_status 1 make; print $reply'
check "peak day headline" "Peak Day" 'DOTCOM_TODAY=03-10; _dotcom_headline; print -r -- $REPLY'
mkdir -p $TMP/home/ring/one $TMP/home/ring/two
git init -q $TMP/home/ring/one && git init -q $TMP/home/ring/two
check "webring lists your projects" "2 members" "DOTCOM_WEBRING_DIRS=$TMP/home/ring dotcom webring list"
check "webring hops to the next one" "member 1 of 2" "DOTCOM_WEBRING_DIRS=$TMP/home/ring dotcom webring refresh >/dev/null; DOTCOM_WEBRING_DIRS=$TMP/home/ring dotcom webring next"
check "completion offers webring actions" "next prev random" 'compadd() { print -r -- "$*"; }; words=(dotcom webring ""); CURRENT=3; _dotcom_complete'
check "completion offers screensaver styles" "try" 'compadd() { print -r -- "$*"; }; words=(dotcom screensaver ""); CURRENT=3; _dotcom_complete'
check "completion still offers on/off for switches" "on off" 'compadd() { print -r -- "$*"; }; words=(dotcom timer ""); CURRENT=3; _dotcom_complete'
mkdir -p $TMP/home/ring2/three && git init -q $TMP/home/ring2/three
check "webring follows a change of folders" "1 members" "DOTCOM_WEBRING_DIRS=$TMP/home/ring dotcom webring list >/dev/null; DOTCOM_WEBRING_DIRS=$TMP/home/ring2 dotcom webring list"
check "webring moves on from a trailing-slash folder" "member 2 of 2" "cd $TMP/home/ring/one; DOTCOM_WEBRING_DIRS=$TMP/home/ring/ dotcom webring next"
check "achievements save with noclobber on" "first-404" "setopt noclobber; $step; step gti 127 >/dev/null; print -r -- \"\$(<\$XDG_CONFIG_HOME/dotcom-os/achievements)\""
print -r -- "updated=$(( $(date +%s) * 1000 ))" > $TMP/config/dotcom-os/claude-limits
print -r -- "five_hour=85" >> $TMP/config/dotcom-os/claude-limits
refute "no margin call while claude is off" "Margin Call" "$step; step ls 0"
refute "Ctrl+C doesn't summon Dial" "helpful modem" "$step; step a 130; step b 130; step c 130"
check "bottom day counts the years" "$(( $(date +%Y) - 2002 )) years late" 'DOTCOM_TODAY=10-09; _dotcom_holiday; print -r -- $REPLY'
dotcom_reset

print "\ninstall"
mkdir -p $TMP/windows-bin
print -r -- $'#!/bin/sh\necho MINGW64_NT-10.0' > $TMP/windows-bin/uname && chmod +x $TMP/windows-bin/uname
check "install refuses Windows" "not Windows" "PATH=$TMP/windows-bin:\$PATH bash $ROOT/install.sh </dev/null"
check "the theme doesn't load on Windows" "not Windows" "OSTYPE=msys; source $ROOT/dotcom-os.zsh"
local fake=$TMP/fakehome
mkdir -p $fake && print -r -- 'alias ll="ls -la"' > $fake/.zshrc
HOME=$fake bash $ROOT/install.sh </dev/null >/dev/null
check "install adds one line to .zshrc" "1" "print \$(grep -c 'dotcom-os.zsh' $fake/.zshrc)"
HOME=$fake bash $ROOT/install.sh </dev/null >/dev/null
check "installing twice doesn't add another" "1" "print \$(grep -c 'dotcom-os.zsh' $fake/.zshrc)"
check "install copies the files" "sounds" "print -l $fake/.dotcom-os/*(:t)"
HOME=$fake bash $ROOT/uninstall.sh >/dev/null
check "uninstall puts .zshrc back" 'alias ll="ls -la"' "print -r -- \"\$(<$fake/.zshrc)\""
refute "uninstall removes the line" "dotcom-os.zsh" "print -r -- \"\$(<$fake/.zshrc)\""
check "uninstall removes the folder" "gone" "[[ -e $fake/.dotcom-os ]] || print gone"

print
if (( failed )); then
  print -r -- "$passed passed, $failed failed"
  exit 1
fi
print -r -- "all $passed tests passed ✦"
