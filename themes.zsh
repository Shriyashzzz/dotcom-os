# dotcom.os color themes
#
# Each theme is ten colors, in this order:
#   bg     window background (used for the Terminal.app profile)
#   fg     normal text       (used for the Terminal.app profile)
#   text   bright text in the banner
#   dim    separators like » and ──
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
  soft-silver aqua-night tangerine ice lime sunset bondi
  geocities irc dos ticker matrix pager
)

typeset -gA _dotcom_theme_desc=(
  soft-silver 'quiet pastels on late-night navy'
  aqua-night  'bright aqua, tangerine and lime on deep navy'
  tangerine   'warm orange and gold on dark brown'
  ice         'icy cyan and lavender, cool and calm'
  lime        'lime green on neutral graphite'
  sunset      'Y2K hot pink, peach and cyan on purple'
  bondi       'light: frosty white and teal'
  geocities   'your 1997 homepage: rainbow name, UNDER CONSTRUCTION'
  irc         'the prompt is a chat line; errors are server notices'
  dos         'C:\USERS\YOU> on a beige office PC, Bad command or file name'
  ticker      'you are a stock: up when commands work, down when they fail'
  matrix      'wake up, you…  failed commands are déjà vu'
  pager       'a 1997 beeper LCD: ALL CAPS, PAGE FAILED 911'
)

typeset -gA _dotcom_theme_data=(
  #            bg      fg      text    dim     user    dir     branch  spark   arrow   error
  soft-silver '#101624 #a9b3c6 #e7ecf5 #56617a #b9c8e6 #8fb3ff #9fd3a8 #e8b4d8 #8fb3ff #f08a8a'
  aqua-night  '#0b1630 #b9c2cf #eef3fb #5d6c88 #3fa9ff #ff9a2e #a6e22e #ff6ac1 #3fa9ff #ff5f57'
  tangerine   '#17110c #d9c8b4 #fff3e2 #7a6450 #ff9a2e #ffd166 #7bdff2 #ff6ac1 #ff9a2e #ff5f57'
  ice         '#0c1822 #b8cad6 #f0f7ff #557080 #7fe7ff #e6f1ff #9be38a #c9a7ff #7fe7ff #ff6b81'
  lime        '#14171b #aeb6bf #eef2f5 #59626d #a6e22e #eef2f5 #3fa9ff #ff9a2e #a6e22e #ff5f57'
  sunset      '#1a1030 #cfc6e6 #ffffff #6e6390 #ff7bd5 #ffb86b #7fe7ff #ffe66d #ff7bd5 #ff5f87'
  bondi       '#eef6f8 #2e4a55 #10262e #8aa3ab #00788a #c45f0c #3b7f14 #8a4fd0 #0095a8 #c8322a'
  geocities   '#000000 #c0c0c0 #ffffff #808080 #ff00ff #00ffff #00ff00 #ffff00 #ff00ff #ff3333'
  irc         '#000000 #c0c0c0 #ffffff #6a6a6a #55ffff #ffff55 #55ff55 #ff55ff #c0c0c0 #ff5555'
  dos         '#c0c0c0 #000000 #000080 #5a5a5a #000080 #000000 #800000 #006e6e #000000 #a00000'
  ticker      '#000000 #c8c8c8 #ffffff #6a6a6a #ffb000 #4fc3ff #3ddc84 #ffb000 #ffb000 #ff4040'
  matrix      '#020a02 #8fd18f #d8ffd8 #3d7a3d #b6ff9e #5cff5c #2fd12f #b6ff9e #5cff5c #ff6b6b'
  pager       '#9aa77c #1d2614 #0c1208 #4f5b37 #0c1208 #1d2614 #26331a #0c1208 #0c1208 #4a1010'
)

# Flavors: what a theme does besides its colors. Keys (all optional):
#   layout     twoline (default), chat, dos, quote or pager
#   dots       three characters before the name (twoline)
#   sep        the separator between parts (twoline)
#   spark      the closing sparkle (twoline)
#   arrow      where you type (twoline)
#   greet      replaces the dots and name; {name} is your name (twoline)
#   rainbow    1 = your name in rainbow letters
#   err        failed-command text; {code} and {text}
#   timer      slow-command text; {t}
#   typo       unknown-command text; {cmd}
#   tidy       what old prompts shrink to
typeset -gA _dotcom_theme_flavor=(
  geocities 'dots=~*~|sep=~|spark=☆|arrow=☞|rainbow=1|err=✖ {code} UNDER CONSTRUCTION|timer=☆ page loaded in {t}! please sign my guestbook ☆|typo=✖ {cmd}.html is UNDER CONSTRUCTION (404)|tidy=☞'
  irc       'layout=chat|err=-!- {code} {text}|timer=-!- netsplit over, that took {t}|typo=-!- {cmd}: No such nick/channel (404)|tidy=>'
  dos       'layout=dos|err=Bad command or file name ({code})|timer={t} elapsed.        1 file(s) copied.|typo=Bad command or file name: {cmd}|tidy=C:\>'
  ticker    'layout=quote|err=▼ TRADING HALTED: {code} {text}|timer=trade settled in {t} (T+0)|typo=▼ UNKNOWN SYMBOL: {cmd}|tidy=»'
  matrix    'greet=wake up, {name}…|sep=▸|spark=|arrow=▸|err=déjà vu: {code} {text}|timer=that took {t}. it was always going to.|typo=there is no {cmd}.|tidy=▸'
  pager     'layout=pager|err=PAGE FAILED 911 ({code})|timer=MSG RCVD AFTER {t}|typo=PAGE FAILED: {cmd} NOT FOUND|tidy=>'
)

# The active flavor, defaults filled in, in _dotcom_fl.
_dotcom_apply_flavor() {
  typeset -gA _dotcom_fl=(
    layout twoline dots ●●● sep » spark ✦ arrow ➜ greet '' rainbow 0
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
  [[ -n ${_dotcom_theme_data[$theme]} ]] || theme=soft-silver
  REPLY=$theme
}

# Fills _dotcom_color from the theme to use right now, then applies any
# DOTCOM_COLOR_* overrides on top.
_dotcom_apply_colors() {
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
  [[ $TERM_PROGRAM == Apple_Terminal ]] || return 0
  local applied_file=${_dotcom_config_file:h}/applied-theme
  local applied=''
  [[ -r $applied_file ]] && applied=$(<$applied_file)
  [[ $applied == $_dotcom_active_theme ]] && return 0

  mkdir -p ${applied_file:h}
  print -r -- $_dotcom_active_theme > $applied_file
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
