# dotcom.os
# A zsh prompt straight out of the 2000 tech boom.
#
# Load it from your ~/.zshrc:
#   source /path/to/dotcom-os/dotcom-os.zsh

# Nothing to do for scripts and other non-interactive shells.
[[ -o interactive ]] || return 0

# macOS and Linux only; Windows shells like Git Bash and Cygwin aren't supported.
if [[ $OSTYPE == (cygwin|msys)* ]]; then
  print -u2 -- "dotcom.os runs on macOS and Linux, not Windows, so it isn't loading here."
  return 0
fi

autoload -Uz add-zsh-hook
zmodload zsh/datetime   # $EPOCHREALTIME and strftime: timer, clock, auto theme
setopt prompt_subst

# Where this file lives: ~/.dotcom-os once installed, or your clone.
typeset -g _dotcom_dir=${${(%):-%x}:A:h}

# ---------------------------------------------------------------------------
# Settings
#
# `dotcom theme`, `dotcom banner` and friends save your choices here.
# Anything you set in ~/.zshrc before sourcing this file wins over it.
# ---------------------------------------------------------------------------

typeset -g _dotcom_config_file=${XDG_CONFIG_HOME:-$HOME/.config}/dotcom-os/config
typeset -ga _dotcom_config_keys=(
  DOTCOM_THEME DOTCOM_BANNER DOTCOM_ANIMATION DOTCOM_NAME DOTCOM_NOT_FOUND
  DOTCOM_TIMER DOTCOM_CLOCK DOTCOM_TRANSIENT DOTCOM_GIT_STATUS DOTCOM_BADGES
  DOTCOM_BANNER_STYLE DOTCOM_HEADLINES DOTCOM_STATS
  DOTCOM_SOUND DOTCOM_NOTIFY DOTCOM_SCREENSAVER DOTCOM_THEME_DAY DOTCOM_THEME_NIGHT
  DOTCOM_SCREENSAVER_STYLE DOTCOM_CLAUDE DOTCOM_ACHIEVEMENTS DOTCOM_MASCOT
  DOTCOM_BUBBLE_YEAR DOTCOM_KEYS DOTCOM_AUTOCOPY DOTCOM_USERNAME DOTCOM_GIT_ASYNC
)

_dotcom_read_config() {
  emulate -L zsh
  # remember which settings ~/.zshrc already chose
  typeset -ga _dotcom_preset=()
  local key
  for key in $_dotcom_config_keys; do
    [[ -n ${(P)key} ]] && _dotcom_preset+=($key)
  done

  [[ -r $_dotcom_config_file ]] || return 0

  # read KEY=value lines; the file is never run as code
  local line value
  while IFS= read -r line; do
    [[ $line == DOTCOM_*=* ]] || continue
    key=${line%%=*}
    value=${line#*=}
    if [[ $key =~ '^DOTCOM_MOD_[A-Z_]+$' ]]; then
      # a mod's on/off: ~/.zshrc still wins
      [[ -n ${(P)key} && -z ${_dotcom_mod_from_file[$key]} ]] && continue
      typeset -gA _dotcom_mod_from_file
      _dotcom_mod_from_file[$key]=1
      typeset -g "$key=$value"
      continue
    fi
    (( ${_dotcom_config_keys[(Ie)$key]} )) || continue
    (( ${_dotcom_preset[(Ie)$key]} )) && continue
    typeset -g "$key=$value"
  done < $_dotcom_config_file
}

# Saves KEY=value to the settings file; an empty value removes the key.
_dotcom_config_set() {
  emulate -L zsh
  local key=$1 value=${2//$'\n'/}
  local -a lines=()
  [[ -d ${_dotcom_config_file:h} ]] || command mkdir -p -m 700 ${_dotcom_config_file:h}
  [[ -r $_dotcom_config_file ]] && lines=("${(@f)$(<$_dotcom_config_file)}")
  lines=(${lines:#$key=*})
  [[ -n $value ]] && lines+=("$key=$value")
  print -rl -- $lines > $_dotcom_config_file
}

_dotcom_read_config

# ---------------------------------------------------------------------------
# Colors
#
# The colors come from a theme (see lib/themes.zsh, or run `dotcom theme`).
# Terminals with 24-bit color get them exactly. Anywhere else zsh picks the
# closest of the 256 standard colors. Single colors can be overridden in
# ~/.zshrc before this file is sourced, e.g.
#   DOTCOM_COLOR_DIR='#ffb86b'
# ---------------------------------------------------------------------------

_dotcom_has_truecolor() {
  emulate -L zsh
  if [[ -n $DOTCOM_TRUECOLOR ]]; then
    [[ $DOTCOM_TRUECOLOR == (1|on|yes|true) ]]
    return
  fi
  [[ $COLORTERM == (truecolor|24bit) ]] && return 0
  # Terminal.app supports 24-bit color from macOS 26 on (version 460+),
  # but doesn't set COLORTERM.
  [[ $TERM_PROGRAM == Apple_Terminal && ${TERM_PROGRAM_VERSION%%.*} -ge 460 ]] && return 0
  return 1
}

if _dotcom_has_truecolor; then
  typeset -g _dotcom_color_mode=truecolor
else
  typeset -g _dotcom_color_mode=256
  zmodload zsh/nearcolor 2>/dev/null
fi

# how long each part takes to load, for `dotcom speed`
typeset -gA _dotcom_load_ms=()
typeset -gF _dotcom_load_start=$EPOCHREALTIME
_dotcom_source() {
  # each file loads with zsh's own options: yours (nounset, ksharrays,
  # globsubst…) and your aliases (mkdir -pv, rm -i…) stay out of it
  emulate -L zsh
  setopt no_aliases
  local -F t=$EPOCHREALTIME
  source "$_dotcom_dir/lib/$1.zsh"
  _dotcom_load_ms[$1]=$(( (EPOCHREALTIME - t) * 1000 ))
}

_dotcom_source themes
_dotcom_apply_colors
_dotcom_sync_terminal_profile

# ---------------------------------------------------------------------------
# Everything else lives in lib/, one file per feature
# ---------------------------------------------------------------------------

_dotcom_source prompt       # the prompt and its layouts
_dotcom_source layouts      # the themes with a shape of their own
_dotcom_source bubble       # the bubble's timeline, a quarter a day
_dotcom_source banner       # the startup banner
_dotcom_source command      # the dotcom command and /help
_dotcom_source claude       # dotcom claude and the limits badge
_dotcom_source mods         # achievements, Dial, stock, holidays, webring
_dotcom_source notfound     # 404 + "did you mean"
_dotcom_source extras       # dotcom ipo, y2k, crash
_dotcom_source alerts       # sounds and notifications
_dotcom_source screensaver  # the screensavers (lib/screensavers/)
_dotcom_source keys         # Shift+arrow selection, Ctrl+A, copy
_dotcom_source modkit       # dotcom mods, and every mod in lib/mods/

typeset -gF _dotcom_load_total=$(( (EPOCHREALTIME - _dotcom_load_start) * 1000 ))

# The intro plays once per shell (`dotcom reload` doesn't replay it), just
# before the first prompt: after the rest of your .zshrc has loaded, so
# pressing Ctrl+C to skip it can't cut your .zshrc short.
_dotcom_banner_once() {
  add-zsh-hook -d precmd _dotcom_banner_once
  setopt localoptions localtraps
  trap 'return 0' INT     # Ctrl+C skips the rest of the intro
  _dotcom_banner
}
if [[ -z ${_dotcom_loaded:-} ]]; then
  typeset -g _dotcom_loaded=1
  add-zsh-hook precmd _dotcom_banner_once
fi
