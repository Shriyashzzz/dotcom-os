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

typeset -g DOTCOM_VERSION=1.1.0

# On/off switches: `dotcom <switch> on|off`. Each maps to a setting.
typeset -ga _dotcom_switch_order=(banner animation headlines stats timer clock tidy gitstatus badges typos sound notify)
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
  typos     '404 + "did you mean" for typos'
  sound     'dial-up sound and a "done" chime'
  notify    'notification when a long command finishes'
)
# switches that start out off
typeset -gA _dotcom_switch_default=(sound off)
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
    uninstall)           _dotcom_cmd_uninstall ;;
    version|-v|--version) print -r -- "dotcom.os $DOTCOM_VERSION" ;;
    intro)               _dotcom_cmd_toggle animation "$@" ;;
    banner)
      if [[ $1 == style ]]; then
        _dotcom_cmd_banner_style $2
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
    print -P -- "    %F{${c[user]}}${(r:26:)1}%f%F{${c[fg]}}$2%f"
  }
  _dotcom_help_value() {
    print -P -- "    %F{${c[dim]}}${(r:12:)1}%f%F{${c[text]}}${2//\%/%%}%f"
  }
  _dotcom_help_heading() {
    print -P -- "  %B%F{${c[dir]}}$1%f%b"
  }

  print
  print -P -- "  %F{${c[error]}}●%F{${c[dir]}}●%F{${c[branch]}}●%f %B%F{${c[user]}}dotcom.os%f%b %F{${c[spark]}}✦%f  %F{${c[dim]}}v$DOTCOM_VERSION%f"
  print

  _dotcom_help_heading "COMMANDS"
  _dotcom_help_row "dotcom theme"            "list the color themes"
  _dotcom_help_row "dotcom theme <name>"     "switch theme, e.g. dotcom theme aqua-night"
  _dotcom_help_row "dotcom banner style"     "ticker, logo, matrix or minimal"
  _dotcom_help_row "dotcom screensaver"      "start the screensaver now"
  _dotcom_help_row "dotcom screensaver <min>" "idle minutes before it starts, or off"
  _dotcom_help_row "dotcom name <name>"      "change the name in the prompt"
  _dotcom_help_row "dotcom name --reset"     "go back to your username"
  _dotcom_help_row "dotcom preview"          "replay the startup intro"
  _dotcom_help_row "dotcom reload"           "reload after editing the theme files"
  _dotcom_help_row "dotcom uninstall"        "remove dotcom.os"
  _dotcom_help_row "dotcom help  ·  /help"   "this screen"
  print

  _dotcom_help_heading "JUST FOR FUN"
  _dotcom_help_row "dotcom ipo"              "take your terminal public"
  _dotcom_help_row "dotcom y2k"              "relive midnight, December 31 1999"
  _dotcom_help_row "dotcom crash"            "the Nasdaq 1995–2002, as a chart"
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
    print -P -- "    %F{${c[user]}}${(r:12:)sw}%f$state  %F{${c[fg]}}${_dotcom_switch_desc[$sw]//\%/%%}%f"
  done
  print

  _dotcom_help_heading "RIGHT NOW"
  _dotcom_help_value theme     "${DOTCOM_THEME:-soft-silver}"
  _dotcom_help_value banner "${DOTCOM_BANNER_STYLE:-ticker} style"
  if [[ ${DOTCOM_SCREENSAVER:-10} == (off|0) ]]; then
    _dotcom_help_value screensaver "off"
  else
    _dotcom_help_value screensaver "after ${DOTCOM_SCREENSAVER:-10} idle minutes"
  fi
  if [[ -n $DOTCOM_NAME ]]; then
    _dotcom_help_value name "$DOTCOM_NAME"
  else
    _dotcom_help_value name "$USERNAME (your username)"
  fi
  if [[ $_dotcom_color_mode == truecolor ]]; then
    _dotcom_help_value colors "24-bit (exact)"
  else
    _dotcom_help_value colors "256 (closest match)"
  fi
  print

  _dotcom_help_heading "FILES"
  _dotcom_help_value theme    "$(_dotcom_short_path $_dotcom_dir)"
  _dotcom_help_value settings "$(_dotcom_short_path $_dotcom_config_file)"
  print

  _dotcom_note "Settings in ~/.zshrc (like DOTCOM_THEME=ice) win over these commands."
  _dotcom_note "Changing single colors and more: see the README."
  print

  unfunction _dotcom_help_row _dotcom_help_value _dotcom_help_heading
}

# ---------------------------------------------------------------------------
# dotcom theme [name]
# ---------------------------------------------------------------------------

_dotcom_cmd_theme() {
  if (( ! $# )); then
    _dotcom_list_themes
    return
  fi

  local theme=$1
  if [[ -z ${_dotcom_theme_data[$theme]} ]]; then
    _dotcom_fail "no theme called \"$theme\""
    _dotcom_note "themes: ${(j:, :)_dotcom_theme_names}"
    return 1
  fi

  typeset -g DOTCOM_THEME=$theme
  _dotcom_config_set DOTCOM_THEME $theme
  _dotcom_apply_colors
  _dotcom_ok "switched to $theme"

  if [[ $TERM_PROGRAM == Apple_Terminal ]]; then
    if _dotcom_update_terminal_profile $theme; then
      _dotcom_ok "updated the window colors in Terminal's dotcom-os profile"
    else
      _dotcom_note "couldn't update Terminal's dotcom-os profile, so only the prompt changed."
      _dotcom_note "run ./install.sh from the repo to add the profile."
    fi
  else
    _dotcom_note "the prompt changed; your terminal app's own settings decide the background."
  fi

  _dotcom_warn_if_preset DOTCOM_THEME
}

_dotcom_list_themes() {
  local current=${DOTCOM_THEME:-soft-silver}
  local theme marker
  local -a v

  print
  print -P -- "  %B%F{${_dotcom_color[dir]}}THEMES%f%b"
  print

  for theme in $_dotcom_theme_names; do
    v=(${=_dotcom_theme_data[$theme]})
    # bg fg text dim user dir branch spark arrow error
    if [[ $theme == $current ]]; then
      marker="%F{${_dotcom_color[branch]}}▸%f"
    else
      marker=" "
    fi
    print -P -- "  $marker %B${(r:12:)theme}%b %K{$v[1]} %F{$v[10]}●%F{$v[6]}●%F{$v[7]}●%f %B%F{$v[5]}you%f%b %F{$v[4]}»%f %F{$v[6]}~/code%f %F{$v[4]}»%f %F{$v[7]}⎇ main%f %F{$v[8]}✦%f %k  %F{${_dotcom_color[dim]}}${_dotcom_theme_desc[$theme]}%f"
  done

  print
  _dotcom_note "switch with: dotcom theme <name>"
  print
}

# Terminal.app wants colors as three numbers from 0 to 65535.
_dotcom_hex_to_applescript() {
  local h=${1#\#}
  print -r -- "$(( 16#${h[1,2]} * 257 )), $(( 16#${h[3,4]} * 257 )), $(( 16#${h[5,6]} * 257 ))"
}

# Sets the background, text and cursor colors of the dotcom-os profile, so
# every window using it changes at once.
_dotcom_update_terminal_profile() {
  local -a v=(${=_dotcom_theme_data[$1]})
  local bg=$(_dotcom_hex_to_applescript $v[1])
  local fg=$(_dotcom_hex_to_applescript $v[2])
  local bold=$(_dotcom_hex_to_applescript $v[3])
  local cursor=$(_dotcom_hex_to_applescript $v[9])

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
    for s in $_dotcom_banner_styles; do
      if [[ $s == $current ]]; then
        print -P -- "  %F{${_dotcom_color[branch]}}▸%f %B$s%b"
      else
        print -r -- "    $s"
      fi
    done
    _dotcom_note "switch with: dotcom banner style <name>, see it with: dotcom preview"
    return
  fi

  if (( ! ${_dotcom_banner_styles[(Ie)$style]} )); then
    _dotcom_fail "no banner style called \"$style\""
    _dotcom_note "styles: ${(j:, :)_dotcom_banner_styles}"
    return 1
  fi

  typeset -g DOTCOM_BANNER_STYLE=$style
  _dotcom_config_set DOTCOM_BANNER_STYLE $style
  _dotcom_ok "banner style is now $style. Run dotcom preview to see it."
  _dotcom_warn_if_preset DOTCOM_BANNER_STYLE
}

# ---------------------------------------------------------------------------
# dotcom screensaver [now | <minutes> | on | off]
# ---------------------------------------------------------------------------

_dotcom_cmd_screensaver() {
  local value=${1:-now}
  case $value in
    now|preview) _dotcom_screensaver; return ;;
    on)          value=10 ;;
    off|0)       value=off ;;
    <->)         ;;
    *)
      _dotcom_fail "use: dotcom screensaver, dotcom screensaver <minutes> or dotcom screensaver off"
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
  local -a commands=(help theme name preview reload uninstall version ipo y2k crash screensaver $_dotcom_switch_order)
  if (( CURRENT == 2 )); then
    compadd -a commands
  else
    case $words[2] in
      theme)            compadd -a _dotcom_theme_names ;;
      *) (( ${_dotcom_switch_order[(Ie)$words[2]]} )) && compadd on off ;;
      name)             compadd -- --reset ;;
      screensaver)      compadd now off 5 10 15 30 ;;
      banner)
        if (( CURRENT == 3 )); then
          compadd on off style
        elif [[ $words[3] == style ]]; then
          compadd -a _dotcom_banner_styles
        fi
        ;;
    esac
  fi
}

(( $+functions[compdef] )) && compdef _dotcom_complete dotcom
