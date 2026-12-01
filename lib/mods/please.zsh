# Mod: please. Forgot sudo? Ask nicely:
#
#   $ apt install htop       ✖ 403 forbidden
#   $ please                 runs: sudo apt install htop
#
# `please` is only made when nothing else has that name; `dotcom please`
# always works. It shows the command before running it.

_dotcom_mod please useful on 'please runs your last command again with sudo'
_dotcom_mod_example please 'please (after a 403)'
_dotcom_mod_cmd please please

_dotcom_mod_please_cmd() {
  local -A c=("${(@kv)_dotcom_color}")
  local last=$_dotcom_cmd_before
  if [[ -z $last ]]; then
    _dotcom_fail "nothing to retry yet"
    return 1
  fi
  if [[ $last == (please|dotcom please)* ]]; then
    _dotcom_fail "the last command was please itself; run the one you want first"
    return 1
  fi
  [[ $last == sudo\ * ]] && last=${last#sudo }
  # sudo only reaches the first command of a; b or a && b: don't pretend
  local -a words=(${(z)last})
  local w
  for w in $words; do
    if [[ $w == (';'|'&&'|'||'|'|'|'&'|'|&') ]]; then
      _dotcom_fail "please retries one command at a time. For this one: sudo zsh -c '…'"
      return 1
    fi
  done
  print -P -- "%F{${c[dim]}}↻ upgrading to premium membership:%f %F{${c[fg]}}sudo ${last//\%/%%}%f"
  # it's the line you typed a moment ago, with sudo in front: the same as sudo !!
  eval "sudo $last"
}

if ! (( $+commands[please] || $+aliases[please] )) && \
   { ! (( $+functions[please] )) || [[ ${functions[please]} == *_dotcom_mod_please_cmd* ]] }; then
  please() {
    setopt localoptions no_prompt_subst
    _dotcom_mod_on please || { _dotcom_fail "the please mod is off: dotcom mods on please"; return 1 }
    _dotcom_mod_please_cmd "$@"
  }
fi

_dotcom_mod_please_complete() { (( CURRENT == 3 )) && compadd -x 'nothing to add: it runs your last command again, with sudo' }
