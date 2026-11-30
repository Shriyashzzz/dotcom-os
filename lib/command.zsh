# The `dotcom` command, plus /help as a shortcut for `dotcom help`.
#
#   dotcom help               what you can do
#   dotcom theme [name]       list or switch color themes
#   dotcom banner on|off      startup banner
#   dotcom animation on|off   dial-up intro
#   dotcom name <name>        name shown in the prompt
#   dotcom preview            replay the intro
#   dotcom reload             reload the theme files
#   dotcom uninstall          remove dotcom.os

typeset -g DOTCOM_VERSION=2.1.0

# On/off switches: `dotcom <switch> on|off`. Each maps to a setting.
typeset -ga _dotcom_switch_order=(banner animation headlines stats timer clock tidy gitstatus badges claude typos achievements mascot sound notify)
typeset -gA _dotcom_switches=(
  banner    DOTCOM_BANNER
  animation DOTCOM_ANIMATION
  headlines DOTCOM_HEADLINES
  stats     DOTCOM_STATS
  timer     DOTCOM_TIMER
  clock     DOTCOM_CLOCK
  tidy      DOTCOM_TRANSIENT
  gitstatus DOTCOM_GIT_STATUS
  badges    DOTCOM_BADGES
  claude    DOTCOM_CLAUDE
  achievements DOTCOM_ACHIEVEMENTS
  mascot    DOTCOM_MASCOT
  typos     DOTCOM_NOT_FOUND
  sound     DOTCOM_SOUND
  notify    DOTCOM_NOTIFY
)
typeset -gA _dotcom_switch_desc=(
  banner    'the startup banner'
  animation 'the dial-up intro and ticker'
  headlines 'a random dot-com headline in the banner'
  stats     'uptime and commits today in the banner'
  timer     '"downloaded in 42s" after slow commands'
  clock     'the time on the right'
  tidy      'shrink old prompts to "➜ command"'
  gitstatus '✱ changes, ↑ to push, ↓ to pull'
  badges    'Python env and Node version'
  claude    'Claude limits in the prompt and the banner'
  achievements '★ ACHIEVEMENT UNLOCKED ★ banners'
  mascot    'Dial, the helpful modem, after three errors'
  typos     '404 + "did you mean" for typos'
  sound     'dial-up sound and a "done" chime'
  notify    'notification when a long command finishes'
)
# switches that start out off
typeset -gA _dotcom_switch_default=(sound off claude off)
# switches that only matter when a window opens
typeset -ga _dotcom_switch_on_start=(banner animation headlines stats)

dotcom() {
  # plain zsh options while we run, so print -P never expands $ in our text
  emulate -L zsh
  setopt no_prompt_subst

  local cmd=${1:-help}
  (( $# )) && shift

  case $cmd in
    help|-h|--help)      _dotcom_cmd_help ;;
    theme|themes)        _dotcom_cmd_theme "$@" ;;
    name)                _dotcom_cmd_name "$@" ;;
    preview|replay)      DOTCOM_BANNER=on _dotcom_banner ;;
    reload)              _dotcom_cmd_reload ;;
    ipo)                 _dotcom_quietly _dotcom_ipo ;;
    y2k)                 _dotcom_quietly _dotcom_y2k ;;
    crash)               _dotcom_quietly _dotcom_crash ;;
    screensaver)         _dotcom_cmd_screensaver "$@" ;;
    claude)              _dotcom_cmd_claude "$@" ;;
    stock)               _dotcom_cmd_stock ;;
    achievements|trophies) _dotcom_cmd_achievements "$@" ;;
    webring)             _dotcom_cmd_webring "$@" ;;
    uninstall)           _dotcom_cmd_uninstall ;;
    update|upgrade)      _dotcom_cmd_update ;;
    version|-v|--version) print -r -- "dotcom.os $DOTCOM_VERSION" ;;
    intro)               _dotcom_cmd_toggle animation "$@" ;;
    banner)
      if [[ $1 == style ]]; then
        _dotcom_cmd_banner_style $2
      elif [[ $1 == year ]]; then
        _dotcom_cmd_banner_year $2
      elif [[ -z $1 ]]; then
        _dotcom_cmd_toggle banner
        _dotcom_cmd_banner_style
        _dotcom_cmd_banner_year
      else
        _dotcom_cmd_toggle banner "$@"
      fi
      ;;
    *)
      if [[ -n ${_dotcom_switches[$cmd]} ]]; then
        _dotcom_cmd_toggle $cmd "$@"
        return
      fi
      _dotcom_fail "unknown command: $cmd"
      print -P -- "  try %B/help%b to see what dotcom can do"
      return 1
      ;;
  esac
}

function /help {
  dotcom help
}

# ---------------------------------------------------------------------------
# little helpers
# ---------------------------------------------------------------------------

_dotcom_ok() {
  print -P -- "  %F{${_dotcom_color[branch]}}✔%f ${1//\%/%%}"
}

_dotcom_fail() {
  print -P -- "  %F{${_dotcom_color[error]}}✖%f ${1//\%/%%}" >&2
}

_dotcom_note() {
  print -P -- "  %F{${_dotcom_color[dim]}}${1//\%/%%}%f"
}

# ~/path instead of /Users/you/path
_dotcom_short_path() {
  print -r -- "${1/#$HOME/~}"
}

_dotcom_was_preset() {
  (( ${_dotcom_preset[(Ie)$1]} ))
}

_dotcom_warn_if_preset() {
  if _dotcom_was_preset $1; then
    _dotcom_note "heads up: your ~/.zshrc sets $1, and that wins in new windows."
    _dotcom_note "remove that line from ~/.zshrc to let this setting stick."
  fi
}

# ---------------------------------------------------------------------------
# dotcom help
# ---------------------------------------------------------------------------

_dotcom_cmd_help() {
  local -A c=("${(@kv)_dotcom_color}")

  _dotcom_help_row() {
    print -P -- "    %F{${c[user]}}${(r:34:)1}%f%F{${c[fg]}}${2//\%/%%}%f"
  }
  _dotcom_help_heading() {
    print -P -- "  %B%F{${c[dir]}}$1%f%b"
  }
  # one thing you can pick: what it is, what it is now, the command, the choices
  _dotcom_help_pick() {
    [[ -n $1 ]] && print -P -- "    %B%F{${c[text]}}${(r:13:)1}%f%b %F{${c[dim]}}now:%f %F{${c[branch]}}${2//\%/%%}%f"
    print -P -- "    ${(r:13:): } %F{${c[user]}}${3//\%/%%}%f"
    print -P -- "    ${(r:13:): } %F{${c[dim]}}${4//\%/%%}%f"
  }

  local theme_now=$_dotcom_active_theme
  [[ $DOTCOM_THEME == auto ]] && theme_now="auto (right now $_dotcom_active_theme)"
  local saver_now=${DOTCOM_SCREENSAVER_STYLE:-random}
  if [[ ${DOTCOM_SCREENSAVER:-10} == (off|0) ]]; then
    saver_now+=", but switched off"
  else
    saver_now+=", after ${DOTCOM_SCREENSAVER:-10} idle minutes"
  fi
  local banner_now=${DOTCOM_BANNER_STYLE:-ticker}
  [[ ${DOTCOM_BANNER:-on} == off ]] && banner_now+=", but the banner is off"

  print
  print -P -- "  %F{${c[error]}}●%F{${c[dir]}}●%F{${c[branch]}}●%f %B%F{${c[user]}}dotcom.os%f%b %F{${c[spark]}}✦%f  %F{${c[dim]}}v$DOTCOM_VERSION · everything you can do%f"
  print

  _dotcom_help_heading "PICK YOUR LOOK"
  _dotcom_help_pick "theme" "$theme_now" "dotcom theme <name>" \
    "${#_dotcom_theme_names} themes. See them all, with previews: dotcom theme"
  _dotcom_help_pick "banner" "$banner_now" "dotcom banner style <name>" \
    "${(j: · :)_dotcom_banner_styles}   (replay it any time: dotcom preview)"
  _dotcom_help_pick "" "" "dotcom banner year <year>" \
    "the bubble moves a quarter a day; pin 1995–2003 (or 2000q1), or auto"
  _dotcom_help_pick "screensaver" "$saver_now" "dotcom screensaver style <name>" \
    "random · ${(j: · :)_dotcom_screensavers}"
  _dotcom_help_pick "" "" "dotcom screensaver try <name>" \
    "watch one right now, without picking it   (all of them: dotcom screensaver list)"
  print

  _dotcom_help_heading "MORE ABOUT THEMES"
  _dotcom_help_row "dotcom theme auto [day] [night]" "one theme by day, another by night"
  _dotcom_help_row "dotcom theme create <name>"      "make your own theme"
  _dotcom_help_row "dotcom theme delete <name>"      "delete one you made"
  _dotcom_help_row "dotcom screensaver <minutes>"    "how long before the screensaver starts (or off)"
  _dotcom_help_row "dotcom name <name>"              "the name in the prompt (--reset for your username)"
  print

  _dotcom_help_heading "YOUR STUFF"
  _dotcom_help_row "dotcom claude"           "your Claude limits and token usage"
  _dotcom_help_row "dotcom stock"            "your session as a stock chart"
  _dotcom_help_row "dotcom achievements"     "your trophy case"
  _dotcom_help_row "dotcom webring"          "hop to your next git project (next, prev, random, list)"
  print

  _dotcom_help_heading "JUST FOR FUN"
  _dotcom_help_row "dotcom ipo"              "take your terminal public"
  _dotcom_help_row "dotcom y2k"              "relive midnight, December 31 1999"
  _dotcom_help_row "dotcom crash"            "the Nasdaq 1995–2002, as a chart"
  _dotcom_help_row "dotcom screensaver"      "start the screensaver now"
  print

  _dotcom_help_heading "SWITCHES    dotcom <switch> on|off"
  local sw state
  for sw in $_dotcom_switch_order; do
    state=${(P)_dotcom_switches[$sw]:-${_dotcom_switch_default[$sw]:-on}}
    if [[ $state == off ]]; then
      state="%F{${c[dim]}}off%f"
    else
      state="%F{${c[branch]}}on %f"
    fi
    print -P -- "    %F{${c[user]}}${(r:13:)sw}%f $state  %F{${c[fg]}}${_dotcom_switch_desc[$sw]//\%/%%}%f"
  done
  print

  _dotcom_help_heading "UPKEEP"
  _dotcom_help_row "dotcom update"           "get the newest version"
  _dotcom_help_row "dotcom reload"           "reload after editing the theme files"
  _dotcom_help_row "dotcom uninstall"        "remove dotcom.os"
  _dotcom_help_row "dotcom help  ·  /help"   "this screen"
  print

  local colors_now="256 (closest match)"
  [[ $_dotcom_color_mode == truecolor ]] && colors_now="24-bit (exact)"
  print -P -- "  %F{${c[dim]}}name: ${${DOTCOM_NAME:-$USERNAME}//\%/%%} · colors: $colors_now · settings: ${$(_dotcom_short_path $_dotcom_config_file)//\%/%%}%f"
  _dotcom_note "Settings in ~/.zshrc (like DOTCOM_THEME=ice) win over these commands."
  print

  unfunction _dotcom_help_row _dotcom_help_heading _dotcom_help_pick
}

# ---------------------------------------------------------------------------
# dotcom theme [name]
# ---------------------------------------------------------------------------

_dotcom_cmd_theme() {
  case $1 in
    '')               _dotcom_list_themes ;;
    create|new)       _dotcom_theme_create $2 ;;
    delete|remove|rm) _dotcom_theme_delete $2 ;;
    auto)             _dotcom_theme_auto $2 $3 ;;
    *)                _dotcom_theme_switch $1 ;;
  esac
}

_dotcom_check_theme_name() {
  if [[ -z ${_dotcom_theme_data[$1]} ]]; then
    _dotcom_fail "no theme called \"$1\""
    _dotcom_note "themes: ${(j:, :)_dotcom_theme_names}"
    return 1
  fi
}

# Tells Terminal.app about the new colors, or explains why the
# background didn't change.
_dotcom_report_window_colors() {
  if [[ $TERM_PROGRAM == Apple_Terminal ]]; then
    if _dotcom_update_terminal_profile $_dotcom_active_theme; then
      mkdir -p ${_dotcom_config_file:h}
      print -r -- $_dotcom_active_theme > ${_dotcom_config_file:h}/applied-theme
      _dotcom_ok "updated the window colors in Terminal's dotcom-os profile"
    else
      _dotcom_note "couldn't update Terminal's dotcom-os profile, so only the prompt changed."
      _dotcom_note "run ./install.sh from the repo to add the profile."
    fi
  else
    _dotcom_note "the prompt changed; your terminal app's own settings decide the background."
  fi
}

_dotcom_theme_switch() {
  local theme=$1
  _dotcom_check_theme_name $theme || return 1

  typeset -g DOTCOM_THEME=$theme
  _dotcom_config_set DOTCOM_THEME $theme
  _dotcom_apply_colors
  _dotcom_ok "switched to $theme"
  _dotcom_report_window_colors
  _dotcom_warn_if_preset DOTCOM_THEME
}

# dotcom theme auto [day] [night]
_dotcom_theme_auto() {
  local day=${1:-${DOTCOM_THEME_DAY:-soft-silver}}
  local night=${2:-${DOTCOM_THEME_NIGHT:-sunset}}
  _dotcom_check_theme_name $day || return 1
  _dotcom_check_theme_name $night || return 1

  typeset -g DOTCOM_THEME=auto DOTCOM_THEME_DAY=$day DOTCOM_THEME_NIGHT=$night
  _dotcom_config_set DOTCOM_THEME auto
  _dotcom_config_set DOTCOM_THEME_DAY $day
  _dotcom_config_set DOTCOM_THEME_NIGHT $night
  _dotcom_apply_colors
  _dotcom_ok "auto: $day from ${DOTCOM_DAY_STARTS:-7}:00, $night from ${DOTCOM_NIGHT_STARTS:-18}:00 (right now: $_dotcom_active_theme)"
  _dotcom_report_window_colors
  _dotcom_warn_if_preset DOTCOM_THEME
}

# A one-line sample of a theme's prompt, in its own colors and layout → REPLY
# (colors: bg fg text dim user dir branch spark arrow error)
_dotcom_theme_preview() {
  local theme=$1 pair
  local -a v=(${=_dotcom_theme_data[$theme]})
  local -A f=(layout twoline dots ●●● sep » spark ✦ greet '' rainbow 0)
  for pair in "${(@s:|:)_dotcom_theme_flavor[$theme]}"; do
    [[ $pair == *=* ]] && f[${pair%%=*}]=${pair#*=}
  done
  case ${f[layout]} in
    chat)  REPLY="%F{$v[4]}[14:05] <%f%B%F{$v[5]}you%f%b%F{$v[4]}@%f%F{$v[6]}code%f%F{$v[4]}(%f%F{$v[7]}main%f%F{$v[4]})>%f" ;;
    dos)   REPLY="%F{$v[3]}C:\\\\USERS\\\\YOU\\\\CODE%f %F{$v[7]}[MAIN]%f%F{$v[3]}>%f" ;;
    quote) REPLY="%B%F{$v[5]}\$YOU%f%b %F{$v[3]}104.20%f %F{$v[7]}▲ +4.20%%%f %F{$v[4]}│%f %F{$v[6]}~/code%f" ;;
    pager) REPLY="%F{$v[4]}▣%f %F{$v[3]}2:05P%f %B%F{$v[5]}YOU%f%b %F{$v[6]}~/CODE%f %F{$v[7]}[MAIN]%f" ;;
    *)
      local d=${f[dots]} who="%B%F{$v[5]}you%f%b"
      (( f[rainbow] )) && who="%B%F{$v[5]}y%F{$v[6]}o%F{$v[7]}u%f%b"
      if [[ -n ${f[greet]} ]]; then
        REPLY="%F{$v[7]}${f[greet]//\{name\}/$who%F{$v[7]}}%f"
      else
        REPLY="%F{$v[10]}${d[1]}%F{$v[6]}${d[2]}%F{$v[7]}${d[3]}%f $who"
      fi
      REPLY+=" %F{$v[4]}${f[sep]}%f %F{$v[6]}~/code%f %F{$v[4]}${f[sep]}%f %F{$v[7]}⎇ main%f"
      [[ -n ${f[spark]} ]] && REPLY+=" %F{$v[8]}${f[spark]}%f"
      ;;
  esac
}

_dotcom_list_themes() {
  setopt localoptions extended_glob
  local theme marker desc shown
  local -i room widest=0
  local -a v
  local -A width

  # how wide each preview is, so the descriptions can line up after them
  for theme in $_dotcom_theme_names; do
    _dotcom_theme_preview $theme
    print -v shown -P -- "$REPLY"
    shown=${shown//$'\e'\[[0-9;]#m/}
    width[$theme]=${(m)#shown}
    (( width[$theme] > widest )) && widest=${width[$theme]}
  done

  print
  print -P -- "  %B%F{${_dotcom_color[dir]}}THEMES%f%b"
  print

  for theme in $_dotcom_theme_names; do
    v=(${=_dotcom_theme_data[$theme]})
    # bg fg text dim user dir branch spark arrow error
    if [[ $theme == $_dotcom_active_theme ]]; then
      marker="%F{${_dotcom_color[branch]}}▸%f"
    else
      marker=" "
    fi
    _dotcom_theme_preview $theme
    # the description gets what's left of the line, never wrapping
    desc=${_dotcom_theme_desc[$theme]}
    room=$(( ${COLUMNS:-80} - 22 - widest ))
    if (( room < 12 )); then
      desc=''
    elif (( ${(m)#desc} > room )); then
      desc="${desc[1,room-1]}…"
    fi
    desc=${${desc//\%/%%}//\\/\\\\}
    print -P -- "  $marker %B${(r:12:)theme}%b %K{$v[1]} ${REPLY} %k${(l:widest - width[$theme]:: :)}  %F{${_dotcom_color[dim]}}$desc%f"
  done

  print
  if [[ $DOTCOM_THEME == auto ]]; then
    _dotcom_note "auto is on: ${DOTCOM_THEME_DAY:-soft-silver} by day, ${DOTCOM_THEME_NIGHT:-sunset} by night"
  fi
  _dotcom_note "switch:        dotcom theme <name>"
  _dotcom_note "by the clock:  dotcom theme auto [day] [night]"
  _dotcom_note "make one:      dotcom theme create <name>"
  print
}

# dotcom theme create <name>: asks for seven colors, works out the rest.
_dotcom_theme_create() {
  local name=$1
  if [[ -z $name ]]; then
    _dotcom_fail "give it a name: dotcom theme create <name>"
    return 1
  fi
  if ! _dotcom_valid_theme_name $name; then
    _dotcom_fail "use lowercase letters, numbers and dashes, up to 24"
    return 1
  fi
  if (( ${_dotcom_builtin_themes[(Ie)$name]} )) || [[ $name == auto ]]; then
    _dotcom_fail "\"$name\" is taken by a built-in theme"
    return 1
  fi

  local -a v=(${=_dotcom_theme_data[$_dotcom_active_theme]})
  local -A pick=(bg $v[1] fg $v[2] user $v[5] dir $v[6] branch $v[7] spark $v[8] error $v[10])
  local -a order=(bg fg user dir branch spark error)
  local -A label=(
    bg     'background'
    fg     'normal text'
    user   'your name'
    dir    'the folder'
    branch 'git branch'
    spark  'the ✦ accent'
    error  'errors'
  )

  print
  print -P -- "  %B%F{${_dotcom_color[dir]}}NEW THEME: $name%f%b"
  _dotcom_note "type hex colors like #ff9a2e, or press Enter to keep the one in [brackets]"
  print

  local key answer
  for key in $order; do
    while true; do
      read -r "answer?    ${(r:14:)label[$key]} [${pick[$key]}]: " || return 1
      [[ -z $answer ]] && break
      [[ $answer != \#* ]] && answer="#$answer"
      if _dotcom_is_hex $answer; then
        pick[$key]=${(L)answer}
        break
      fi
      _dotcom_fail "that's not a hex color, try something like #3fa9ff"
    done
    print -P -- "    ${(r:14:): }  %K{${pick[$key]}}      %k"
  done

  # the rest follow from those: brighter text, faded separators
  local text dim
  if _dotcom_is_light ${pick[bg]}; then
    _dotcom_mix ${pick[fg]} '#000000' 50
  else
    _dotcom_mix ${pick[fg]} '#ffffff' 50
  fi
  text=$REPLY
  _dotcom_mix ${pick[bg]} ${pick[fg]} 45
  dim=$REPLY

  mkdir -p $_dotcom_user_theme_dir
  {
    print -r -- "# dotcom.os theme: $name (made with dotcom theme create)"
    print -r -- "bg=${pick[bg]}"
    print -r -- "fg=${pick[fg]}"
    print -r -- "text=$text"
    print -r -- "dim=$dim"
    print -r -- "user=${pick[user]}"
    print -r -- "dir=${pick[dir]}"
    print -r -- "branch=${pick[branch]}"
    print -r -- "spark=${pick[spark]}"
    print -r -- "arrow=${pick[dir]}"
    print -r -- "error=${pick[error]}"
  } > $_dotcom_user_theme_dir/$name.theme

  _dotcom_load_user_themes
  print
  _dotcom_ok "saved $(_dotcom_short_path $_dotcom_user_theme_dir/$name.theme)"
  _dotcom_theme_switch $name
}

# dotcom theme delete <name>: only your own themes.
_dotcom_theme_delete() {
  local name=$1
  if (( ! ${_dotcom_user_themes[(Ie)$name]} )); then
    if (( ${_dotcom_builtin_themes[(Ie)$name]} )); then
      _dotcom_fail "$name is built in, so it can't be deleted"
    else
      _dotcom_fail "you don't have a theme called \"$name\""
    fi
    return 1
  fi

  rm -f $_dotcom_user_theme_dir/$name.theme
  unset "_dotcom_theme_data[$name]" "_dotcom_theme_desc[$name]"
  _dotcom_load_user_themes
  _dotcom_ok "deleted $name"

  if [[ $DOTCOM_THEME == $name ]]; then
    _dotcom_theme_switch soft-silver
  elif [[ $DOTCOM_THEME == auto ]] && [[ $DOTCOM_THEME_DAY == $name || $DOTCOM_THEME_NIGHT == $name ]]; then
    [[ $DOTCOM_THEME_DAY == $name ]] && DOTCOM_THEME_DAY=soft-silver
    [[ $DOTCOM_THEME_NIGHT == $name ]] && DOTCOM_THEME_NIGHT=sunset
    _dotcom_theme_auto $DOTCOM_THEME_DAY $DOTCOM_THEME_NIGHT
  fi
}

# ---------------------------------------------------------------------------
# dotcom <switch> on|off
# ---------------------------------------------------------------------------

_dotcom_cmd_toggle() {
  local label=$1 value=$2
  local var=${_dotcom_switches[$label]}

  if [[ -z $value ]]; then
    print -r -- "$label is ${(P)var:-${_dotcom_switch_default[$label]:-on}}: ${_dotcom_switch_desc[$label]}"
    return
  fi

  case $value in
    on|yes|true|1)   value=on ;;
    off|no|false|0)  value=off ;;
    *)
      _dotcom_fail "use: dotcom $label on   or   dotcom $label off"
      return 1
      ;;
  esac

  typeset -g "$var=$value"
  _dotcom_config_set $var $value
  if (( ${_dotcom_switch_on_start[(Ie)$label]} )); then
    _dotcom_ok "$label $value, starting with your next window"
  else
    _dotcom_ok "$label $value"
  fi
  _dotcom_warn_if_preset $var
}

# ---------------------------------------------------------------------------
# dotcom banner style [name]
# ---------------------------------------------------------------------------

_dotcom_cmd_banner_style() {
  local style=$1
  local current=${DOTCOM_BANNER_STYLE:-ticker}

  if [[ -z $style ]]; then
    local s
    local -A what=(
      ticker  'the box with the Nasdaq ticker, valuation and burn rate'
      logo    'dotcom.os in big pixel letters'
      matrix  'a second of falling binary rain, then one line'
      minimal 'one quiet line'
    )
    for s in $_dotcom_banner_styles; do
      if [[ $s == $current ]]; then
        print -P -- "  %F{${_dotcom_color[branch]}}▸%f %B${(r:8:)s}%b %F{${_dotcom_color[dim]}}${what[$s]}%f"
      else
        print -P -- "    ${(r:8:)s} %F{${_dotcom_color[dim]}}${what[$s]}%f"
      fi
    done
    _dotcom_note "pick one: dotcom banner style <name>   (it plays a preview right away)"
    return
  fi

  if (( ! ${_dotcom_banner_styles[(Ie)$style]} )); then
    _dotcom_fail "no banner style called \"$style\""
    _dotcom_note "styles: ${(j:, :)_dotcom_banner_styles}"
    return 1
  fi

  typeset -g DOTCOM_BANNER_STYLE=$style
  _dotcom_config_set DOTCOM_BANNER_STYLE $style
  _dotcom_ok "banner style is now $style. Here it is:"
  DOTCOM_BANNER=on _dotcom_banner
  [[ ${DOTCOM_BANNER:-on} == off ]] && _dotcom_note "the banner is switched off, so new windows won't show it: dotcom banner on"
  _dotcom_warn_if_preset DOTCOM_BANNER_STYLE
}

# ---------------------------------------------------------------------------
# dotcom banner year [<year> | <year>q<n> | auto]: where the bubble is
# ---------------------------------------------------------------------------

_dotcom_cmd_banner_year() {
  emulate -L zsh
  setopt extended_glob no_prompt_subst
  local pick=${(L)1}

  if [[ -z $pick ]]; then
    _dotcom_bubble_era
    local how="a quarter a day: tomorrow is the next one"
    [[ ${(L)DOTCOM_BUBBLE_YEAR:-auto} != auto ]] && how="pinned (dotcom banner year auto moves it again)"
    print -P -- "  %F{${_dotcom_color[dim]}}the bubble is at%f %B${_dotcom_era[label]//\%/%%}%b %F{${_dotcom_color[dim]}}· $how%f"
    _dotcom_note "pin a year: dotcom banner year 1999   (or 2000q1 for the peak)"
    return
  fi

  if [[ $pick != (auto|<1995-2003>(q<1-4>|)) ]]; then
    _dotcom_fail "no such year in the bubble: $1"
    _dotcom_note "pick 1995 to 2003, a quarter like 2000q1, or auto"
    return 1
  fi

  typeset -g DOTCOM_BUBBLE_YEAR=$pick
  _dotcom_config_set DOTCOM_BUBBLE_YEAR ${pick:#auto}
  if [[ $pick == auto ]]; then
    _dotcom_ok "the bubble moves a quarter a day again. Here's today:"
  else
    _dotcom_ok "the banner stays in $pick. Here it is:"
  fi
  DOTCOM_BANNER=on DOTCOM_ANIMATION=off _dotcom_banner
  _dotcom_warn_if_preset DOTCOM_BUBBLE_YEAR
}

# ---------------------------------------------------------------------------
# dotcom screensaver [now | <minutes> | on | off]
# ---------------------------------------------------------------------------

_dotcom_cmd_screensaver() {
  local value=${1:-now}
  case $value in
    now|preview) _dotcom_screensaver; return ;;
    list)        _dotcom_list_screensavers; return ;;
    try)
      if (( ! ${_dotcom_screensavers[(Ie)$2]} )); then
        _dotcom_fail "no screensaver called \"$2\""
        _dotcom_note "screensavers: ${(j:, :)_dotcom_screensavers}"
        return 1
      fi
      _dotcom_screensaver $2
      return
      ;;
    style)
      local style=$2
      if [[ $style != random ]] && (( ! ${_dotcom_screensavers[(Ie)$style]} )); then
        _dotcom_fail "use: dotcom screensaver style <name>, or random"
        _dotcom_note "screensavers: ${(j:, :)_dotcom_screensavers}"
        return 1
      fi
      typeset -g DOTCOM_SCREENSAVER_STYLE=$style
      _dotcom_config_set DOTCOM_SCREENSAVER_STYLE $style
      _dotcom_ok "screensaver: $style"
      [[ $style != random ]] && _dotcom_note "watch it now: dotcom screensaver try $style"
      _dotcom_warn_if_preset DOTCOM_SCREENSAVER_STYLE
      return
      ;;
    on)          value=10 ;;
    off|0)       value=off ;;
    <->)         ;;
    *)
      _dotcom_fail "use: dotcom screensaver [list | try <name> | style <name> | <minutes> | off]"
      return 1
      ;;
  esac

  typeset -g DOTCOM_SCREENSAVER=$value
  _dotcom_config_set DOTCOM_SCREENSAVER $value
  _dotcom_setup_screensaver
  if [[ $value == off ]]; then
    _dotcom_ok "screensaver off"
  elif [[ -z $_dotcom_owns_tmout ]]; then
    _dotcom_note "you already use TMOUT or TRAPALRM, so the screensaver stays out of the way."
  else
    _dotcom_ok "screensaver starts after $value idle minutes"
  fi
  _dotcom_warn_if_preset DOTCOM_SCREENSAVER
}

_dotcom_list_screensavers() {
  local current=${DOTCOM_SCREENSAVER_STYLE:-random} s marker
  print
  print -P -- "  %B%F{${_dotcom_color[dir]}}SCREENSAVERS%f%b"
  print
  for s in random $_dotcom_screensavers; do
    if [[ $s == $current ]]; then marker="%F{${_dotcom_color[branch]}}▸%f"; else marker=" "; fi
    local desc=${_dotcom_screensaver_desc[$s]:-a different one every time}
    print -P -- "  $marker %B${(r:8:)s}%b %F{${_dotcom_color[fg]}}${desc//\%/%%}%f"
  done
  print
  _dotcom_note "preview:   dotcom screensaver try <name>"
  _dotcom_note "pick one:  dotcom screensaver style <name>"
  print
}

# ---------------------------------------------------------------------------
# dotcom name <name> | --reset
# ---------------------------------------------------------------------------

_dotcom_cmd_name() {
  if (( ! $# )); then
    print -r -- "the prompt shows: ${DOTCOM_NAME:-$USERNAME}"
    return
  fi

  if [[ $1 == (--reset|reset) ]]; then
    unset DOTCOM_NAME
    _dotcom_config_set DOTCOM_NAME ""
    _dotcom_ok "back to your username ($USERNAME)"
  else
    typeset -g DOTCOM_NAME="$*"
    _dotcom_config_set DOTCOM_NAME "$*"
    _dotcom_ok "the prompt now says $*"
  fi
  _dotcom_warn_if_preset DOTCOM_NAME
}

# ---------------------------------------------------------------------------
# dotcom reload
# ---------------------------------------------------------------------------

_dotcom_cmd_reload() {
  # forget what came from the settings file so it's read fresh
  local key
  for key in $_dotcom_config_keys; do
    _dotcom_was_preset $key || unset $key
  done
  source "$_dotcom_dir/dotcom-os.zsh"
  _dotcom_ok "reloaded"
}

# ---------------------------------------------------------------------------
# dotcom update
#
# Pulls the newest version into the git copy dotcom.os was installed from,
# reinstalls from it if needed, and reloads.
# ---------------------------------------------------------------------------

_dotcom_cmd_update() {
  local src=$_dotcom_dir
  [[ -r $_dotcom_dir/source-dir ]] && src=$(<$_dotcom_dir/source-dir)

  if [[ ! -d $src/.git ]]; then
    _dotcom_fail "can't find the git copy dotcom.os was installed from ($(_dotcom_short_path $src))"
    _dotcom_note "reinstall with the one-line installer in the README, then dotcom update works."
    return 1
  fi

  local before=$DOTCOM_VERSION old_head new_head
  old_head=$(git -C $src rev-parse HEAD 2>/dev/null)
  _dotcom_note "dialing up GitHub…"
  if ! git -C $src pull --ff-only --quiet; then
    _dotcom_fail "couldn't update $(_dotcom_short_path $src). Changed files in there? Try: git -C $src status"
    return 1
  fi
  new_head=$(git -C $src rev-parse HEAD 2>/dev/null)

  if [[ $old_head == $new_head ]]; then
    _dotcom_ok "you already have the newest version ($before)"
    return 0
  fi

  if [[ $src != $_dotcom_dir ]]; then
    bash $src/install.sh </dev/null >/dev/null || {
      _dotcom_fail "the new version downloaded but didn't install; run $src/install.sh"
      return 1
    }
  fi
  _dotcom_cmd_reload >/dev/null
  _dotcom_ok "updated: $before → $DOTCOM_VERSION"
  _dotcom_note "what changed: $(_dotcom_short_path $src)/CHANGELOG.md"
}

# ---------------------------------------------------------------------------
# dotcom uninstall
# ---------------------------------------------------------------------------

_dotcom_cmd_uninstall() {
  local script=$_dotcom_dir/uninstall.sh
  if [[ ! -f $script ]]; then
    _dotcom_fail "can't find uninstall.sh next to the theme ($(_dotcom_short_path $_dotcom_dir))"
    return 1
  fi

  if ! read -q "?  Remove dotcom.os? This puts your old prompt back. [y/N] "; then
    print
    _dotcom_note "nothing changed"
    return 0
  fi
  print
  bash "$script"
}

# ---------------------------------------------------------------------------
# tab completion
# ---------------------------------------------------------------------------

_dotcom_complete() {
  local -a commands=(help theme name preview reload update uninstall version ipo y2k crash screensaver stock webring $_dotcom_switch_order)
  if (( CURRENT == 2 )); then
    compadd -a commands
  else
    case $words[2] in
      theme)
        if (( CURRENT == 3 )); then
          compadd -a _dotcom_theme_names
          compadd create delete auto
        elif [[ $words[3] == (delete|remove|rm) ]]; then
          compadd -a _dotcom_user_themes
        elif [[ $words[3] == auto ]]; then
          compadd -a _dotcom_theme_names
        fi
        ;;
      name)             compadd -- --reset ;;
      webring)          compadd next prev random list refresh ;;
      screensaver)
        if (( CURRENT == 3 )); then
          compadd now list try style off 5 10 15 30
        elif [[ $words[3] == try ]]; then
          compadd -a _dotcom_screensavers
        elif [[ $words[3] == style ]]; then
          compadd random
          compadd -a _dotcom_screensavers
        fi
        ;;
      banner)
        if (( CURRENT == 3 )); then
          compadd on off style year
        elif [[ $words[3] == style ]]; then
          compadd -a _dotcom_banner_styles
        elif [[ $words[3] == year ]]; then
          compadd auto 1995 1996 1997 1998 1999 2000 2001 2002 2003
        fi
        ;;
      claude)           compadd on off ;;
      achievements)     compadd on off ;;
      # every other switch: on or off (this has to stay last: case stops at
      # the first pattern that matches)
      *) (( ${_dotcom_switch_order[(Ie)$words[2]]} )) && compadd on off ;;
    esac
  fi
}

(( $+functions[compdef] )) && compdef _dotcom_complete dotcom
