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

typeset -g DOTCOM_VERSION=2.2.0

# On/off switches: `dotcom <switch> on|off`. Each maps to a setting.
typeset -ga _dotcom_switch_order=(banner animation headlines stats timer clock username tidy gitstatus badges claude typos achievements mascot keys autocopy sound notify)
typeset -gA _dotcom_switches=(
  banner    DOTCOM_BANNER
  animation DOTCOM_ANIMATION
  headlines DOTCOM_HEADLINES
  stats     DOTCOM_STATS
  timer     DOTCOM_TIMER
  clock     DOTCOM_CLOCK
  username  DOTCOM_USERNAME
  tidy      DOTCOM_TRANSIENT
  gitstatus DOTCOM_GIT_STATUS
  badges    DOTCOM_BADGES
  claude    DOTCOM_CLAUDE
  achievements DOTCOM_ACHIEVEMENTS
  mascot    DOTCOM_MASCOT
  keys      DOTCOM_KEYS
  autocopy  DOTCOM_AUTOCOPY
  typos     DOTCOM_NOT_FOUND
  sound     DOTCOM_SOUND
  notify    DOTCOM_NOTIFY
)
typeset -gA _dotcom_switch_desc=(
  banner    'the startup banner'
  animation 'the dial-up intro, ticker and rain'
  headlines 'a random dot-com headline in the banner'
  stats     'uptime and commits today in the banner'
  timer     '"downloaded in 42s" after slow commands'
  clock     'the time on the right'
  username  'your name in the prompt (always over SSH)'
  tidy      'shrink old prompts to "➜ command"'
  gitstatus '✱ changes, ↑ to push, ↓ to pull'
  badges    'Python env and Node version'
  claude    'Claude limits in the prompt and the banner'
  achievements '★ ACHIEVEMENT UNLOCKED ★ banners'
  mascot    'Dial, the helpful modem, after three errors'
  keys      'Shift+arrows select, Ctrl+Z undoes'
  autocopy  'copies a selection you stop on, for Cmd+C'
  typos     '404 + "did you mean" for typos'
  sound     'dial-up sound and a "done" chime'
  notify    'notification when a long command finishes'
)
# switches that start out off
typeset -gA _dotcom_switch_default=(sound off claude off username off)
# switches that only matter when a window opens
typeset -ga _dotcom_switch_on_start=(banner animation headlines stats)

dotcom() {
  # plain zsh options while we run, so print -P never expands $ in our text
  emulate -L zsh
  setopt no_prompt_subst

  local cmd=${1:-help}
  (( $# )) && shift

  case $cmd in
    help|-h|--help)
      # taller than the window: page it (q quits), so the top doesn't scroll away
      if [[ -t 1 ]] && (( $+commands[less] )); then
        local page
        page=$(_dotcom_cmd_help)
        if (( ${#${(f)page}} > ${LINES:-24} - 2 )); then
          print -r -- "$page" | command less -RFX
        else
          print -r -- "$page"
        fi
      else
        _dotcom_cmd_help
      fi
      ;;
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
    uninstall)           _dotcom_cmd_uninstall "$@" ;;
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
    mods|mod)            _dotcom_cmd_mods "$@" ;;
    *)
      if [[ -n ${_dotcom_mod_cmds[$cmd]} ]]; then
        _dotcom_mod_dispatch $cmd "$@"
        return
      fi
      if [[ -n ${_dotcom_switches[$cmd]} ]]; then
        _dotcom_cmd_toggle $cmd "$@"
        return
      fi
      # a mod by name (guard, hint, privacy have no command of their own):
      # on, off, or how it's set
      if (( ${_dotcom_mods[(Ie)$cmd]} )); then
        if [[ -n $1 && $1 != (on|off) ]]; then
          _dotcom_fail "use: dotcom $cmd on, or dotcom $cmd off"
          return 1
        elif [[ $1 == (on|off) ]]; then
          _dotcom_cmd_mods $1 $cmd
        elif _dotcom_mod_on $cmd; then
          _dotcom_note "$cmd is on: ${_dotcom_mod_desc[$cmd]}. Turn it off: dotcom $cmd off"
        else
          _dotcom_note "$cmd is off: ${_dotcom_mod_desc[$cmd]}. Turn it on: dotcom $cmd on"
        fi
        return
      fi
      _dotcom_fail "unknown command: $cmd"
      # a typo of one of dotcom's own words? (them → theme)
      local word best=''
      local -i score best_score=3
      for word in help theme name preview reload update uninstall version ipo y2k crash \
                  screensaver stock webring mods claude achievements banner \
                  ${(k)_dotcom_mod_cmds} $_dotcom_switch_order; do
        _dotcom_distance $cmd $word
        score=$REPLY
        (( score < best_score )) && { best_score=$score; best=$word }
      done
      if [[ -n $best ]]; then
        print -P -- "  %F{${_dotcom_color[dim]}}did you mean%f %Bdotcom $best%b %F{${_dotcom_color[dim]}}?%f"
      else
        print -P -- "  try %B/help%b to see what dotcom can do"
      fi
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

# Splits $1 into lines of at most $2 characters, at spaces, in $reply2.
_dotcom_wrap() {
  local text=$1 line='' word
  local -i width=$2
  (( width < 20 )) && width=20
  typeset -ga reply2=()
  # fits already: kept exactly as it is (spacing included)
  if (( ${(m)#text} <= width )); then
    reply2=("$text")
    return
  fi
  for word in ${(s: :)text}; do
    if [[ -z $line ]]; then
      line=$word
    elif (( ${(m)#line} + 1 + ${(m)#word} <= width )); then
      line+=" $word"
    else
      reply2+=("$line")
      line="  $word"
    fi
  done
  [[ -n $line ]] && reply2+=("$line")
}

# Messages: ✔ done, ✖ didn't work, and a quiet note. Long ones wrap at a
# space to fit the window, the rest lined up under the first line.
_dotcom_ok() {
  _dotcom_wrap "$1" $(( ${COLUMNS:-80} - 5 ))
  local line mark="%F{${_dotcom_color[branch]}}✔%f"
  for line in "${reply2[@]}"; do
    print -P -- "  $mark ${${line#  }//\%/%%}"
    mark=' '
  done
}

_dotcom_fail() {
  _dotcom_wrap "$1" $(( ${COLUMNS:-80} - 5 ))
  local line mark="%F{${_dotcom_color[error]}}✖%f"
  for line in "${reply2[@]}"; do
    print -P -- "  $mark ${${line#  }//\%/%%}" >&2
    mark=' '
  done
}

_dotcom_note() {
  _dotcom_wrap "$1" $(( ${COLUMNS:-80} - 3 ))
  local line
  for line in "${reply2[@]}"; do
    print -P -- "  %F{${_dotcom_color[dim]}}${line//\%/%%}%f"
  done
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
    _dotcom_note "heads up: $1 is also set in your shell's setup (~/.zshrc or the environment), and that wins in new windows."
    _dotcom_note "remove that line from ~/.zshrc to let this setting stick."
  fi
}

# ---------------------------------------------------------------------------
# dotcom help
# ---------------------------------------------------------------------------

_dotcom_cmd_help() {
  local -A c=("${(@kv)_dotcom_color}")

  # long text wraps at a space to fit the window, under where it started
  _dotcom_help_row() {
    _dotcom_wrap "$2" $(( ${COLUMNS:-80} - 39 ))
    local part first=$1
    for part in "${reply2[@]}"; do
      print -P -- "    %F{${c[user]}}${(r:34:)first}%f%F{${c[fg]}}${part//\%/%%}%f"
      first=''
    done
  }
  _dotcom_help_heading() {
    print -P -- "  %B%F{${c[dir]}}$1%f%b"
  }
  # one thing you can pick: what it is, what it is now, the command, the choices
  _dotcom_help_pick() {
    [[ -n $1 ]] && print -P -- "    %B%F{${c[text]}}${(r:13:)1}%f%b %F{${c[dim]}}now:%f %F{${c[branch]}}${2//\%/%%}%f"
    print -P -- "    ${(r:13:): } %F{${c[user]}}${3//\%/%%}%f"
    _dotcom_wrap "$4" $(( ${COLUMNS:-80} - 22 ))
    local part
    for part in "${reply2[@]}"; do
      print -P -- "    ${(r:13:): } %F{${c[dim]}}${part//\%/%%}%f"
    done
  }

  local theme_now=$_dotcom_active_theme
  [[ $DOTCOM_THEME == auto ]] && theme_now="auto (right now $_dotcom_active_theme)"
  local saver_now=${DOTCOM_SCREENSAVER_STYLE:-random}
  if [[ ${DOTCOM_SCREENSAVER:-10} == (off|0) ]]; then
    saver_now+=", but switched off"
  else
    saver_now+=", after ${DOTCOM_SCREENSAVER:-10} idle minute${${${DOTCOM_SCREENSAVER:-10}:#1}:+s}"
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

  _dotcom_help_heading "MODS"
  _dotcom_help_row "dotcom mods"             "${#_dotcom_mods} add-ons; switch one: dotcom <name> on|off"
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
  _dotcom_help_row "dotcom uninstall"        "remove it (--purge: settings too)"
  _dotcom_help_row "dotcom help  ·  /help"   "this screen"
  print

  local colors_now="256 (closest match)"
  [[ $_dotcom_color_mode == truecolor ]] && colors_now="24-bit (exact)"
  print -P -- "  %F{${c[dim]}}name: ${${DOTCOM_NAME:-$USERNAME}//\%/%%} · colors: $colors_now%f"
  print -P -- "  %F{${c[dim]}}settings: ${$(_dotcom_short_path $_dotcom_config_file)//\%/%%}%f"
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
    *)                _dotcom_theme_switch ${(L)1} ;;   # Ice works as well as ice
  esac
}

_dotcom_check_theme_name() {
  if [[ -z ${_dotcom_theme_data[$1]} ]]; then
    _dotcom_fail "no theme called \"$1\""
    _dotcom_note "see them all, with previews: dotcom theme"
    return 1
  fi
}

# Tells Terminal.app about the new colors, or explains why the
# background didn't change.
_dotcom_report_window_colors() {
  if [[ $TERM_PROGRAM == Apple_Terminal ]]; then
    if _dotcom_update_terminal_profile $_dotcom_active_theme; then
      command mkdir -p ${_dotcom_config_file:h}
      print -r -- $_dotcom_active_theme > ${_dotcom_config_file:h}/applied-theme
      _dotcom_ok "updated the window colors in Terminal's dotcom-os profile"
    else
      _dotcom_note "couldn't update Terminal's dotcom-os profile, so only the prompt changed."
      _dotcom_note "run ./install.sh from the repo to add the profile."
    fi
  else
    _dotcom_note "only the prompt's colors changed: your terminal app keeps its own background (a light theme needs a light one)."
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
  local -A f=(layout twoline dots ●●● sep '' spark '' greet '' rainbow 0)
  for pair in "${(@s:|:)_dotcom_theme_flavor[$theme]}"; do
    [[ $pair == *=* ]] && f[${pair%%=*}]=${pair#*=}
  done
  case ${f[layout]} in
    chat)  REPLY="%F{$v[4]}[14:05] <%f%B%F{$v[5]}you%f%b%F{$v[4]}@%f%F{$v[6]}code%f%F{$v[4]}(%f%F{$v[7]}main%f%F{$v[4]})>%f" ;;
    dos)   REPLY="%F{$v[3]}C:\\\\USERS\\\\YOU\\\\CODE%f %F{$v[7]}[MAIN]%f%F{$v[3]}>%f" ;;
    quote) REPLY="%B%F{$v[5]}\$YOU%f%b %F{$v[3]}104.20%f %F{$v[7]}▲ +4.20%%%f %F{$v[4]}│%f %F{$v[6]}~/code%f" ;;
    pager) REPLY="%F{$v[4]}▣%f %F{$v[3]}2:05P%f %B%F{$v[5]}YOU%f%b %F{$v[6]}~/CODE%f %F{$v[7]}[MAIN]%f" ;;
    # the layouts in lib/layouts.zsh draw their own sample
    *) if (( $+functions[_dotcom_preview_${f[layout]}] )); then _dotcom_preview_${f[layout]}; return; fi ;|
    *)
      # the same parts, in the same order, as _dotcom_layout_twoline
      local d=${f[dots]} who="%B%F{$v[5]}you%f%b" sep='  '
      (( f[rainbow] )) && who="%B%F{$v[5]}y%F{$v[6]}o%F{$v[7]}u%f%b"
      [[ -n ${f[sep]} ]] && sep=" %F{$v[4]}${f[sep]}%f "
      if [[ -n ${f[greet]} ]]; then
        REPLY="%F{$v[7]}${f[greet]//\{name\}/$who%F{$v[7]}}%f$sep"
      else
        REPLY="%F{$v[10]}${d[1]}%F{$v[6]}${d[2]}%F{$v[7]}${d[3]}%f "
        _dotcom_show_name && REPLY+="$who$sep"
      fi
      REPLY+="%F{$v[2]}~/%f%B%F{$v[6]}code%f%b$sep%F{$v[7]}⎇ main%f"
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
    _dotcom_fail "use lowercase letters, numbers and dashes, up to 24 characters"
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

  command mkdir -p $_dotcom_user_theme_dir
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

  command rm -f $_dotcom_user_theme_dir/$name.theme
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
    _dotcom_ok "screensaver starts after $value idle minute${${value:#1}:+s}"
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
    if _dotcom_show_name; then
      print -r -- "the prompt shows: ${DOTCOM_NAME:-$USERNAME}"
    else
      print -r -- "your name is hidden on this computer (it shows over SSH): dotcom username on, or dotcom name <name>"
    fi
    return
  fi

  if [[ $1 == (--reset|reset) ]]; then
    unset DOTCOM_NAME
    _dotcom_config_set DOTCOM_NAME ""
    if _dotcom_show_name; then
      _dotcom_ok "back to your username ($USERNAME)"
    else
      _dotcom_ok "name cleared; your prompt shows no name (dotcom username on shows $USERNAME)"
    fi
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

  local before=$DOTCOM_VERSION installed='' new_head
  # the version that's installed, not just downloaded: an update that
  # downloaded but didn't install tries again
  [[ -r $_dotcom_dir/installed-commit ]] && installed=$(<$_dotcom_dir/installed-commit)
  [[ -n $installed ]] || installed=$(git -C "$src" rev-parse HEAD 2>/dev/null)
  _dotcom_note "dialing up GitHub…"
  if ! git -C "$src" fetch --quiet 2>/dev/null; then
    _dotcom_fail "couldn't reach GitHub. Check your connection and try again."
    return 1
  fi
  if ! git -C "$src" merge --ff-only --quiet '@{u}' 2>/dev/null; then
    if [[ -n $(git -C "$src" status --porcelain 2>/dev/null) ]]; then
      _dotcom_fail "the copy in $(_dotcom_short_path $src) has changes of its own, so it can't update."
      _dotcom_note "to see them:  git -C ${(q-)src} status"
      _dotcom_note "to keep them aside and update: git -C ${(q-)src} stash, then dotcom update"
      _dotcom_note "to throw them away: git -C ${(q-)src} reset --hard @{u}"
    else
      _dotcom_fail "the copy in $(_dotcom_short_path $src) has gone its own way from GitHub's."
      _dotcom_note "to match GitHub: git -C ${(q-)src} reset --hard @{u}"
    fi
    return 1
  fi
  new_head=$(git -C "$src" rev-parse HEAD 2>/dev/null)

  if [[ $installed == $new_head ]]; then
    _dotcom_ok "you already have the newest version ($before)"
    return 0
  fi

  if [[ $src != $_dotcom_dir ]]; then
    # into the folder it's installed in now, wherever that is
    DOTCOM_INSTALL_DIR=$_dotcom_dir bash "$src/install.sh" </dev/null >/dev/null || {
      _dotcom_fail "the new version downloaded but didn't install; run: bash ${(q-)src}/install.sh"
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
  local config=${_dotcom_config_file:h}
  # already uninstalled in this window: --purge can still clear the settings
  if [[ ! -f $script && $1 == --purge && -d $config ]]; then
    read -q "?  Delete your dotcom.os settings, themes and mod data in $(_dotcom_short_path $config)? [y/N] " || { print; _dotcom_note "nothing changed"; return 0 }
    print
    command rm -rf -- $config && _dotcom_ok "removed $(_dotcom_short_path $config)"
    return
  fi
  if [[ ! -f $script ]]; then
    _dotcom_fail "can't find uninstall.sh next to the theme ($(_dotcom_short_path $_dotcom_dir))"
    return 1
  fi

  if [[ $1 == --purge ]]; then
    read -q "?  Remove dotcom.os, and delete your settings, themes and mod data in $(_dotcom_short_path $config)? [y/N] " || { print; _dotcom_note "nothing changed"; return 0 }
  else
    read -q "?  Remove dotcom.os? This puts your old prompt back; your settings stay in $(_dotcom_short_path $config). [y/N] " || { print; _dotcom_note "nothing changed"; return 0 }
  fi
  print
  bash "$script" "$@"
}

# ---------------------------------------------------------------------------
# tab completion
# ---------------------------------------------------------------------------

# With a single choice, Tab would type it in for you and the menu (with
# its hint) would never show: list it instead, on an empty word.
_dotcom_menu_only() {
  [[ -z $PREFIX ]] || return 0
  compstate[insert]=''
  compstate[list]='list force'
}

_dotcom_complete() {
  # mods with no command of their own (guard, hint, privacy) still switch:
  # dotcom guard off
  local -a nocmd=() m
  for m in $_dotcom_mods; do
    (( ${${(v)_dotcom_mod_cmds}[(Ie)$m]} )) || nocmd+=($m)
  done
  local -a commands=(help theme name preview reload update uninstall version ipo y2k crash screensaver stock webring mods ${(k)_dotcom_mod_cmds} $nocmd $_dotcom_switch_order)
  if (( CURRENT == 2 )); then
    # each with what it does, so Tab is a menu, not just a list of words
    local -A what=(
      help 'everything dotcom can do' theme 'list themes, or switch: theme <name>'
      name 'the name in the prompt' preview 'replay the intro' reload 'reload the theme'
      update 'get the newest version' uninstall 'remove dotcom.os' version 'print the version'
      ipo 'take your terminal public' y2k 'relive midnight, 1999' crash 'the Nasdaq, 1995–2002'
      screensaver 'start or pick a screensaver' stock 'your session as a stock chart'
      webring 'hop between your git projects' mods 'list mods, or switch one on or off'
      claude 'your Claude limits and tokens' banner 'banner style and year'
      achievements 'your trophy case'
    )
    local -a menu=()
    local word mod desc
    for word in $commands banner claude achievements; do
      desc=''
      if [[ -n ${what[$word]} ]]; then
        desc=${what[$word]}
      elif mod=${_dotcom_mod_cmds[$word]} && [[ -n $mod ]]; then
        desc=${_dotcom_mod_desc[$mod]}
      elif (( ${nocmd[(Ie)$word]} )); then
        desc="on|off: ${_dotcom_mod_desc[$word]}"
      elif [[ -n ${_dotcom_switch_desc[$word]} ]]; then
        desc="on|off: ${_dotcom_switch_desc[$word]}"
      fi
      (( ${#desc} > 58 )) && desc="${desc[1,57]% *}…"
      menu+=("$word${desc:+:${desc//:/\:}}")
    done
    menu=(${(u)menu})
    # Narrowed down to a few (dotcom p<Tab>): each with what it does.
    # Everything at once: just the names, in three short groups.
    local -a few=(${(M)menu:#${PREFIX}*})
    if [[ -n $PREFIX ]] && (( ${#few} <= 8 )); then
      _describe -t commands 'dotcom' few
    else
      local -a core=() mods=() switches=()
      for word in ${menu%%:*}; do
        [[ $word == nowplaying ]] && continue      # np is the same, and shorter
        if [[ -n ${_dotcom_mod_cmds[$word]} ]] || (( ${nocmd[(Ie)$word]} )); then mods+=($word)
        elif (( ${_dotcom_switch_order[(Ie)$word]} )); then switches+=($word)
        else core+=($word)
        fi
      done
      mods=(${(ou)mods})
      compadd -J commands -X '%Bcommands%b' -a core
      compadd -J mods -X '%Bmods%b' -a mods
      compadd -J switches -X '%Bswitches%b  (each one: on or off)' -a switches
    fi
  else
    case $words[2] in
      theme)
        if (( CURRENT == 3 )); then
          local -a picks=() t
          for t in $_dotcom_theme_names; do picks+=("$t:${${_dotcom_theme_desc[$t]:-one you made}//:/\\:}"); done
          picks+=('create:make your own, color by color' 'delete:delete one you made' 'auto:one theme by day, another by night')
          _describe -t themes 'themes' picks
        elif [[ $words[3] == (delete|remove|rm) ]]; then
          compadd -a _dotcom_user_themes
        elif [[ $words[3] == auto ]]; then
          compadd -X 'the day theme, then the night one' -a _dotcom_theme_names
        elif [[ $words[3] == (create|new) ]]; then
          compadd -x 'a name for it, like: retro-wave'
        fi
        ;;
      name)
        local -a picks=('--reset:back to your username')
        _describe -t names 'name' picks
        compadd -x 'or the name to show, like: Neo'
        _dotcom_menu_only
        ;;
      webring)
        local -a picks=('next:the next site in the ring' 'prev:the one before' 'random:surprise me'
                        'list:every project in the ring' 'refresh:look for new projects')
        _describe -t webring 'webring' picks
        ;;
      screensaver)
        if (( CURRENT == 3 )); then
          local -a picks=('now:start one right now' 'list:all of them, and which one is picked'
                          'try:watch one without picking it' 'style:pick the one you get'
                          'off:never start on its own' 'on:after 10 idle minutes'
                          '5:after 5 idle minutes' '15:after 15 idle minutes' '30:after 30 idle minutes')
          _describe -t screensaver 'screensaver' picks
        elif [[ $words[3] == (try|style) ]]; then
          local -a picks=() n
          [[ $words[3] == style ]] && picks+=('random:a different one every time')
          for n in $_dotcom_screensavers; do picks+=("$n:${${_dotcom_screensaver_desc[$n]}//:/\\:}"); done
          _describe -t screensavers 'screensavers' picks
        fi
        ;;
      banner)
        if (( CURRENT == 3 )); then
          local -a picks=('on:show the banner in new windows' 'off:no banner'
                          'style:ticker, logo, matrix or minimal' 'year:pin the bubble to a year')
          _describe -t banner 'banner' picks
        elif [[ $words[3] == style ]]; then
          local -a picks=('ticker:the stock ticker box' 'logo:the big pixel logo'
                          'matrix:a second of green rain' 'minimal:a couple of quiet lines')
          _describe -t styles 'banner styles' picks
        elif [[ $words[3] == year ]]; then
          local -a picks=('auto:a quarter a day, through the whole bubble' '1995:the web is new' '1997:everyone needs a home page'
                          '1999:the party' '2000:the peak, March 10' '2000q1:the very top' '2001:the crash'
                          '2002:the bottom' '2003:rebooting')
          _describe -t years 'years' picks
        fi
        ;;
      claude)
        local -a picks=('on:your limits in the prompt and banner' 'off:keep them out of the prompt')
        _describe -t claude 'claude' picks
        ;;
      mods)
        if (( CURRENT == 3 )); then
          local -a picks=('on:switch a mod on' 'off:switch a mod off' 'list:every mod, and how to use it')
          _describe -t mods 'mods' picks
        elif [[ $words[3] == (on|off) ]]; then
          # only the ones it would change: on offers mods that are off
          local -a picks=() m
          for m in $_dotcom_mods; do
            if [[ $words[3] == on ]]; then _dotcom_mod_on $m && continue
            else _dotcom_mod_on $m || continue
            fi
            picks+=("$m:${${_dotcom_mod_desc[$m]}//:/\\:}")
          done
          _describe -t mods "mods to switch ${words[3]}" picks
        fi
        ;;
      achievements)
        local -a picks=('on:achievement banners' 'off:no more trophies')
        _describe -t achievements 'achievements' picks
        ;;
      # every other switch: on or off (this has to stay last: case stops at
      # the first pattern that matches)
      *)
        local modname=${_dotcom_mod_cmds[$words[2]]}
        (( ${_dotcom_mods[(Ie)$words[2]]} )) && [[ -z $modname ]] && modname=$words[2]
        if [[ -n $modname ]] && (( CURRENT == 3 )); then
          # switching it is always one of the choices: the one that changes something
          local -a flip
          if _dotcom_mod_on $modname; then flip=("off:turn $modname off")
          else flip=("on:turn $modname on")
          fi
          _describe -t switch 'switch' flip
        fi
        if [[ -n $modname ]] && (( $+functions[_dotcom_mod_${modname}_complete] )); then
          _dotcom_mod_${modname}_complete
        fi
        # on or off would be typed in when it's the only choice, and Enter
        # would switch the mod: list the menu instead, on an empty word
        if [[ -n $modname ]] && (( CURRENT == 3 )); then
          _dotcom_menu_only
        elif (( ${_dotcom_switch_order[(Ie)$words[2]]} )); then
          local -a picks=("on:turn on ${${_dotcom_switch_desc[$words[2]]}//:/\\:}" 'off:turn it off')
          _describe -t switch "$words[2]" picks
        fi
        ;;
    esac
  fi
}

# Tab completion needs zsh's completion system (compinit), which most
# setups (oh-my-zsh, prezto, zinit…) start, often after this theme loads.
# So if it isn't running yet, look again at the first prompt, and if your
# .zshrc never started it, start it then (its cache goes with ours).
_dotcom_register_completion() {
  if (( ! $+functions[compdef] )); then
    [[ $1 == first-prompt ]] || return 1
    local dump=${XDG_CACHE_HOME:-$HOME/.cache}/dotcom-os/zcompdump
    [[ -d ${dump:h} ]] || command mkdir -p ${dump:h} 2>/dev/null
    autoload -Uz compinit && compinit -i -d $dump 2>/dev/null
    (( $+functions[compdef] )) || return 1
  fi
  compdef _dotcom_complete dotcom
  add-zsh-hook -d precmd _dotcom_complete_first 2>/dev/null
  return 0
}
_dotcom_complete_first() { _dotcom_register_completion first-prompt }
_dotcom_register_completion || add-zsh-hook precmd _dotcom_complete_first
