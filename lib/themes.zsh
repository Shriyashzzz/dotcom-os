# dotcom.os color themes
#
# Each theme is ten colors, in this order:
#   bg     window background (used for the Terminal.app profile)
#   fg     normal text       (used for the Terminal.app profile)
#   text   bright text in the banner
#   dim    separators like ──, folders above the one you're in
#   user   your name
#   dir    the current folder
#   branch the git branch
#   spark  the ✦
#   arrow  the ➜
#   error  ✖ 404
#
# Your own themes live in ~/.config/dotcom-os/themes/<name>.theme
# (`dotcom theme create <name>` makes one). DOTCOM_THEME=auto switches
# between DOTCOM_THEME_DAY and DOTCOM_THEME_NIGHT by the clock.

typeset -ga _dotcom_theme_keys=(bg fg text dim user dir branch spark arrow error)
typeset -ga _dotcom_builtin_themes=(
  soft-silver aqua-night ice sunset bondi
  geocities irc dos ticker matrix pager
  win98 winamp receipt arcade blueprint metro heist spreadsheet
  vitals mission script weather pill swiss http dialup
)

typeset -gA _dotcom_theme_desc=(
  soft-silver 'quiet pastels on late-night navy'
  aqua-night  'aqua, tangerine and lime on navy'
  ice         'icy cyan and lavender'
  sunset      'Y2K pink, peach and cyan on purple'
  bondi       'Bondi blue: teal and orange on the deep sea'
  geocities   'your 1997 homepage, UNDER CONSTRUCTION'
  irc         'a chat line; errors are server notices'
  dos         'an office PC: C:\>, General failure'
  ticker      'you are a stock: up when commands work'
  matrix      'failed commands are déjà vu'
  pager       'a 1997 beeper, backlit: ALL CAPS, PAGE FAILED'
  win98       'every prompt is a window title bar'
  winamp      'a music player: your folder is the track'
  receipt     'a till receipt, failures stamped VOID'
  arcade      'score points, lose lives, GAME OVER'
  blueprint   'a technical drawing with revision notes'
  metro       'your path is a subway line'
  heist       'ransom-note red, black and white'
  spreadsheet 'every prompt is a row of cells'
  vitals      'a heart monitor: CPU, memory, battery'
  mission     'mission control: failures are ABORTs'
  script      'your session is a screenplay'
  weather     'a forecast for your repo'
  pill        'modern: one soft tag per fact'
  swiss       'modern: labels, a rule and one red'
  http        'every prompt is a server response'
  dialup      'modem lights for git, NO CARRIER'
)

typeset -gA _dotcom_theme_data=(
  #            bg      fg      text    dim     user    dir     branch  spark   arrow   error
  soft-silver '#101624 #a9b3c6 #e7ecf5 #6b7792 #c5b8ef #8fb3ff #9fd3a8 #e8b4d8 #8fb3ff #f08a8a'
  aqua-night  '#0b1630 #b9c2cf #eef3fb #5d6c88 #3fa9ff #ff9a2e #a6e22e #ff6ac1 #3fa9ff #ff5f57'
  ice         '#0c1822 #b8cad6 #f0f7ff #557080 #7fe7ff #e6f1ff #9be38a #c9a7ff #7fe7ff #ff6b81'
  sunset      '#1a1030 #cfc6e6 #ffffff #7d72a0 #ff7bd5 #ffb86b #7fe7ff #ffe66d #ff7bd5 #ff5f87'
  bondi       '#0b2227 #c6dfe3 #eefafb #7d9fa5 #3fd0d9 #ffb070 #9be37a #c8a2ff #3fd0d9 #ff7a6b'
  geocities   '#000000 #c0c0c0 #ffffff #808080 #ff00ff #00ffff #00ff00 #ffff00 #ff00ff #ff3333'
  irc         '#000000 #c0c0c0 #ffffff #6a6a6a #55ffff #ffff55 #55ff55 #ff55ff #c0c0c0 #ff5555'
  dos         '#000000 #c0c0c0 #c0c0c0 #8a8a8a #ffffff #c0c0c0 #ffff55 #55ffff #c0c0c0 #ff5555'
  ticker      '#000000 #c8c8c8 #ffffff #6a6a6a #ffb000 #4fc3ff #3ddc84 #ffb000 #ffb000 #ff4040'
  matrix      '#020a02 #8fd18f #d8ffd8 #3d7a3d #b6ff9e #5cff5c #2fd12f #b6ff9e #5cff5c #ff6b6b'
  pager       '#0e1410 #a8c98f #d4f0bf #7c9a6d #d4f0bf #a8c98f #c2e0a8 #d4f0bf #d4f0bf #ff8a70'
  win98       '#008080 #ffffff #ffffff #ffffff #ffff7f #ffffff #ffffff #ffff7f #ffff7f #ffff7f'
  winamp      '#0b0b10 #b9c2b9 #ffffff #7fb87f #3cff3c #3cff3c #7fd6ff #d6ff3c #3cff3c #ff9f3c'
  receipt     '#1a1814 #e2d9c6 #f5efe2 #a39a86 #f5efe2 #f5efe2 #e2d9c6 #f0b45a #f5efe2 #ff8a7a'
  arcade      '#07060f #c9c6e0 #ffffff #9f9ab8 #ffffff #ffffff #00e5ff #ff8fe0 #ffd400 #ff4d4d'
  blueprint   '#0f3b6e #d6e6f7 #ffffff #8fb8e3 #ffffff #ffffff #ffe08a #ffe08a #ffffff #ffc2b3'
  metro       '#121417 #c3c8d0 #ffffff #8b939f #ffffff #ffffff #2fbf71 #f2b84b #2fbf71 #ff6b6b'
  heist       '#0d0d0d #e9e9e9 #ffffff #b8b8b8 #ffffff #ffffff #ffffff #ff4d56 #ff4d56 #ff4d56'
  spreadsheet '#1b1d21 #d7dbe0 #f3f5f7 #9aa1ab #d7dbe0 #f3f5f7 #d7dbe0 #f0b45a #6fd39a #ff8a80'
  vitals      '#050807 #b5c7bd #ffffff #7f968a #ffffff #ffffff #6ad7ff #ffc857 #4fe3d8 #ff5a5a'
  mission     '#0a1020 #c8d0e0 #ffffff #8a96b0 #ffffff #ffb000 #7fd0ff #ffb000 #ffb000 #ff8a80'
  script      '#1c1b19 #e8e4da #ffffff #a39d90 #c9b27c #ffffff #ffffff #ffffff #c9b27c #ff9a8c'
  weather     '#0e1a2b #cdd8e6 #ffffff #8fa3bb #ffffff #ffffff #cdd8e6 #ffcc4d #7fc4ff #ffcc4d'
  pill        '#17171c #c9c9d4 #e4e4ec #8b8b99 #c4b5fd #a78bfa #86efac #fcd34d #a78bfa #fca5a5'
  swiss       '#111111 #f2f2ee #ffffff #9a9a94 #f2f2ee #ffffff #f2f2ee #f2f2ee #f2f2ee #ff4b3e'
  http        '#0f1117 #c4c9d4 #ffffff #858d9c #ffffff #ffffff #9ece6a #e0af68 #7aa2f7 #ff6b6b'
  dialup      '#11131a #c3c8d4 #ffffff #8a93a6 #ffffff #ffffff #7fd1ff #7fd1ff #7fd1ff #ff6b6b'
)

# Flavors: what a theme does besides its colors. Keys (all optional):
#   layout     twoline (default), chat, dos, quote or pager
#   dots       three characters before the name (twoline)
#   sep        a separator between parts (twoline); none means a gap
#   spark      the closing sparkle (twoline)
#   arrow      where you type (twoline)
#   greet      replaces the dots and name; {name} is your name (twoline)
#   rainbow    1 = your name in rainbow letters
#   err        failed-command text; {code} and {text}
#   timer      slow-command text; {t}
#   typo       unknown-command text; {cmd}
#   tidy       what old prompts shrink to
# The layouts in lib/layouts.zsh read a few more keys for colors that are
# not one of the ten (a title bar, a chip), named in each theme below.
typeset -gA _dotcom_theme_flavor=(
  geocities 'dots=~*~|sep=~|spark=☆|arrow=☞|rainbow=1|err=✖ {code} UNDER CONSTRUCTION|timer=☆ page loaded in {t}! please sign my guestbook ☆|typo=✖ {cmd}.html is UNDER CONSTRUCTION (404)|tidy=☞'
  irc       'layout=chat|err=-!- {code} {text}|timer=-!- netsplit over, that took {t}|typo=-!- {cmd}: No such nick/channel (404)|tidy=>'
  dos       'layout=dos|err=General failure ({code} {text})|timer={t} elapsed.        1 file(s) copied.|typo=Bad command or file name: {cmd}|tidy=C:\>'
  ticker    'layout=quote|err=▼ TRADING HALTED: {code} {text}|timer=trade settled in {t} (T+0)|typo=▼ UNKNOWN SYMBOL: {cmd}|tidy=»'
  matrix    'greet=wake up, {name}…|sep=▸|spark=|arrow=▸|err=déjà vu: {code} {text}|timer=that took {t}. it was always going to.|typo=there is no {cmd}.|tidy=▸'
  pager     'layout=pager|err=PAGE FAILED 911 ({code})|timer=MSG RCVD AFTER {t}|typo=PAGE FAILED: {cmd} NOT FOUND|tidy=>'
  win98     'layout=win98|arrow=►|tidy=►|bar=#000080|face=#c0c0c0|alert=#c00000|barfg=#9fe8ff|bardim=#c9d3f0|err=dotcom-os has performed an illegal operation: {code} {text}|typo=Cannot find "{cmd}". Check the name and try again. (404)'
  winamp    'layout=winamp|arrow=▸▸|tidy=▸▸|lcd=#142014|lcd2=#0f170f|unlit=#3f6f3f|err={code} {text}|typo=track not found: {cmd} (404)'
  receipt   'layout=receipt|arrow=$|tidy=$|leader=#6f6857|err={code} {text}|typo=item not found: {cmd} (404)'
  arcade    'layout=arcade|arrow=▶|tidy=▶|lost=#8a85a8|err={code} {text}|timer=TIME {t}|typo=unknown move: {cmd} (404)'
  blueprint 'layout=blueprint|arrow=└▶|tidy=└▶|err={code} {text}|typo=part not found: {cmd} (404)'
  metro     'layout=metro|arrow=→|tidy=→|lines=#ff9f1c #3fa9ff #e84fa0 #f2c230 #9b6bff|err={code} {text}|timer=⏲ {t} between stations|typo=no such station: {cmd} (404)'
  heist     'layout=heist|arrow=◣|tidy=◣|chip=#c8101b|scrap=#3a3a3a|err={code} {text}|timer=⌁ in and out in {t}|typo=no such target: {cmd} (404)'
  spreadsheet 'layout=spreadsheet|arrow=fx =|tidy=fx =|head=#2a2d33|grid=#6b7380|sel=#1f3b2c|bad=#3d1f22|err={code} {text}|timer==DURATION() → {t}|typo=#NAME? {cmd} (404)'
  vitals    'layout=vitals|arrow=♥|tidy=♥|meters=#ffc857|err={code} {text}|timer=⌁ {t}|typo=no pulse: {cmd} (404)'
  mission   'layout=mission|arrow=▸|tidy=▸|abort=#d93a2f|rule=#56658a|err=exit {code} · {text}|timer=T+{t} · NOMINAL|typo=unknown procedure: {cmd} (404)'
  script    'layout=script|arrow=YOU:|tidy=YOU:|err=The command fails: {code} {text}. Silence.|timer=                    ({t} LATER)|typo=Nobody here knows "{cmd}". (404)'
  weather   'layout=weather|arrow=›|tidy=›|err={code} {text}|timer=☁ that took {t}|typo=no forecast for {cmd} (404)'
  pill      'layout=pill|arrow=❯|tidy=❯|chip=#2a2a35|gitchip=#1f2e26|badgechip=#1d2638|badgefg=#93c5fd|errchip=#3a1f22|err={code} {text}|typo=✕ {cmd}: not found (404)'
  swiss     'layout=swiss|arrow=→|tidy=→|err={code} {text}|timer=TIME {t}|typo=EXIT 404  {cmd}: not found'
  http      'layout=http|arrow=> GET|tidy=> GET|ok=#9ece6a|err={code} {text}|timer=< X-Response-Time: {t}|typo=< HTTP/1.1 404 Not Found: {cmd}'
  dialup    'layout=dialup|arrow=ATDT|tidy=ATDT|lit=#ffb000|unlit=#868ea2|err={code} {text}|timer=handshake took {t}|typo=NO DIALTONE: {cmd} (404)'
)

# The active flavor, defaults filled in, in _dotcom_fl.
_dotcom_apply_flavor() {
  emulate -L zsh
  typeset -gA _dotcom_fl=(
    layout twoline dots ●●● sep '' spark '' arrow ➜ greet '' rainbow 0
    err '✖ {code} {text}' timer '⏱ downloaded in {t} @ 56k'
    typo '✖ 404 page {cmd} not found' tidy ➜
  )
  local pair
  for pair in "${(@s:|:)_dotcom_theme_flavor[$_dotcom_active_theme]}"; do
    [[ $pair == *=* ]] && _dotcom_fl[${pair%%=*}]=${pair#*=}
  done
}

# Fills a {placeholder} template: _dotcom_fill <template> key value ... → REPLY
_dotcom_fill() {
  local out=$1
  shift
  while (( $# >= 2 )); do
    out=${out//\{$1\}/$2}
    shift 2
  done
  REPLY=$out
}

typeset -g _dotcom_user_theme_dir=${XDG_CONFIG_HOME:-$HOME/.config}/dotcom-os/themes

# Lowercase letters, numbers and dashes, starting with a letter or number.
# (Plain patterns only: these must work without extendedglob.)
_dotcom_valid_theme_name() {
  [[ -n $1 && ${#1} -le 24 && $1 == [a-z0-9]* && $1 != *[^a-z0-9-]* ]]
}

_dotcom_is_hex() {
  [[ $1 == \#[[:xdigit:]][[:xdigit:]][[:xdigit:]][[:xdigit:]][[:xdigit:]][[:xdigit:]] ]]
}

# Reads ~/.config/dotcom-os/themes/*.theme. Each file holds lines like
#   bg=#101624
# for all ten colors. A file with a missing or broken color is skipped.
# The files are read, never run.
_dotcom_load_user_themes() {
  typeset -ga _dotcom_user_themes=()
  typeset -ga _dotcom_theme_names=($_dotcom_builtin_themes)
  [[ -d $_dotcom_user_theme_dir ]] || return 0

  local file name line key value
  local -A colors
  for file in $_dotcom_user_theme_dir/*.theme(N); do
    name=${file:t:r}
    _dotcom_valid_theme_name $name || continue
    (( ${_dotcom_builtin_themes[(Ie)$name]} )) && continue

    colors=()
    while IFS= read -r line; do
      [[ $line == [a-z]*=* ]] || continue
      key=${line%%=*}
      value=${${line#*=}//[[:space:]]/}
      (( ${_dotcom_theme_keys[(Ie)$key]} )) && _dotcom_is_hex $value && colors[$key]=${(L)value}
    done < $file
    (( ${#colors} == ${#_dotcom_theme_keys} )) || continue

    _dotcom_theme_data[$name]="${colors[bg]} ${colors[fg]} ${colors[text]} ${colors[dim]} ${colors[user]} ${colors[dir]} ${colors[branch]} ${colors[spark]} ${colors[arrow]} ${colors[error]}"
    _dotcom_theme_desc[$name]='your theme'
    _dotcom_user_themes+=($name)
    _dotcom_theme_names+=($name)
  done
}

# The theme to use right now, in $REPLY. Handles DOTCOM_THEME=auto.
_dotcom_resolve_theme() {
  emulate -L zsh
  local theme=${DOTCOM_THEME:-soft-silver}
  if [[ $theme == auto ]]; then
    local -i hour
    strftime -s hour '%H' $EPOCHSECONDS
    hour=$(( 10#$hour ))
    if (( hour >= ${DOTCOM_DAY_STARTS:-7} && hour < ${DOTCOM_NIGHT_STARTS:-18} )); then
      theme=${DOTCOM_THEME_DAY:-soft-silver}
    else
      theme=${DOTCOM_THEME_NIGHT:-sunset}
    fi
  fi
  # themes that were folded into a near twin keep working
  if [[ -z ${_dotcom_theme_data[$theme]} ]]; then
    case $theme in
      lime)      theme=aqua-night ;;
      tangerine) theme=sunset ;;
    esac
  fi
  [[ -n ${_dotcom_theme_data[$theme]} ]] || theme=soft-silver
  REPLY=$theme
}

# Fills _dotcom_color from the theme to use right now, then applies any
# DOTCOM_COLOR_* overrides on top.
_dotcom_apply_colors() {
  emulate -L zsh
  _dotcom_resolve_theme
  typeset -g _dotcom_active_theme=$REPLY

  local -a v=(${=_dotcom_theme_data[$_dotcom_active_theme]})
  typeset -gA _dotcom_color=(
    bg     $v[1]
    fg     $v[2]
    text   $v[3]
    dim    $v[4]
    user   $v[5]
    dir    $v[6]
    branch $v[7]
    spark  $v[8]
    arrow  $v[9]
    error  $v[10]
  )

  local role var
  for role in text dim user dir branch spark arrow error; do
    var="DOTCOM_COLOR_${(U)role}"
    [[ -n ${(P)var} ]] && _dotcom_color[$role]=${(P)var}
  done
  _dotcom_apply_flavor
}

# Called before every prompt: with DOTCOM_THEME=auto, switch over when the
# clock passes the day/night line.
_dotcom_auto_theme_tick() {
  [[ $DOTCOM_THEME == auto ]] || return 0
  _dotcom_resolve_theme
  [[ $REPLY == $_dotcom_active_theme ]] && return 0
  _dotcom_apply_colors
  _dotcom_sync_terminal_profile
}

# ---------------------------------------------------------------------------
# Terminal.app: the dotcom-os profile follows the theme
# ---------------------------------------------------------------------------

# Terminal.app wants colors as three numbers from 0 to 65535.
_dotcom_hex_to_applescript() {
  local h=${1#\#}
  REPLY="$(( 16#${h[1,2]} * 257 )), $(( 16#${h[3,4]} * 257 )), $(( 16#${h[5,6]} * 257 ))"
}

# Sets the background, text and cursor colors of the dotcom-os profile, so
# every window using it changes at once.
_dotcom_update_terminal_profile() {
  local -a v=(${=_dotcom_theme_data[$1]})
  (( ${#v} == 10 )) || return 1
  local bg fg bold cursor
  _dotcom_hex_to_applescript $v[1]; bg=$REPLY
  _dotcom_hex_to_applescript $v[2]; fg=$REPLY
  _dotcom_hex_to_applescript $v[3]; bold=$REPLY
  _dotcom_hex_to_applescript $v[9]; cursor=$REPLY

  osascript >/dev/null 2>&1 <<EOF
tell application "Terminal"
  if not (exists settings set "dotcom-os") then error "no dotcom-os profile"
  set s to settings set "dotcom-os"
  set background color of s to {$bg}
  set normal text color of s to {$fg}
  set bold text color of s to {$bold}
  set cursor color of s to {$cursor}
end tell
EOF
}

# Brings the Terminal profile in line with the active theme, in the
# background, and only when it actually changed. Remembers what it last set.
_dotcom_sync_terminal_profile() {
  emulate -L zsh
  [[ $TERM_PROGRAM == Apple_Terminal ]] || return 0
  local applied_file=${_dotcom_config_file:h}/applied-theme
  local applied=''
  [[ -r $applied_file ]] && applied=$(<$applied_file)
  [[ $applied == $_dotcom_active_theme ]] && return 0

  command mkdir -p ${applied_file:h}
  print -r -- $_dotcom_active_theme >| $applied_file
  _dotcom_update_terminal_profile $_dotcom_active_theme &!
}

# Mixes two hex colors: $3 percent of the second one, in $REPLY.
_dotcom_mix() {
  local a=${1#\#} b=${2#\#} out='#'
  local -i w=$3 i va vb
  for i in 1 3 5; do
    va=$(( 16#${a[i,i+1]} ))
    vb=$(( 16#${b[i,i+1]} ))
    out+=${(l:2::0:)$(( [##16] (va * (100 - w) + vb * w) / 100 ))}
  done
  REPLY=${(L)out}
}

# Is a hex color light (like a white background)? Uses perceived brightness.
_dotcom_is_light() {
  local h=${1#\#}
  (( 299 * 16#${h[1,2]} + 587 * 16#${h[3,4]} + 114 * 16#${h[5,6]} > 128000 ))
}

_dotcom_load_user_themes
