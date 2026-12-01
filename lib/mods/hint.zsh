# Mod: hint. Dial, the helpful modem, notices when you type out a command
# you already have an alias for:
#
#   [:|] It looks like you're typing git status. Your alias does that: gs
#
# Once per alias per window, so it teaches without nagging.

_dotcom_mod hint useful on "points out when you typed a command you already have an alias for"
_dotcom_mod_example hint 'nothing to type: it speaks up when you type out an alias'

typeset -gA _dotcom_hint_shown=()

_dotcom_mod_hint_preexec() {
  local line=$1 name value best='' best_value=''
  local -a words=(${(z)line})
  local first=${words[1]}
  # you used an alias: nothing to teach (unless it's one like ls='ls -G')
  if (( $+aliases[$first] )); then
    local -a fw=(${(z)aliases[$first]})
    [[ ${fw[1]} == $first ]] || return 0
  fi
  for name value in "${(@kv)aliases}"; do
    # aliases that just add flags to themselves (ls='ls -G') don't count
    local -a vw=(${(z)value})
    [[ ${vw[1]} == $name ]] && continue
    (( ${#name} < ${#value} )) || continue
    [[ $line == $value || $line == "$value "* ]] || continue
    # the longest match is the most specific alias
    (( ${#value} > ${#best_value} )) && { best=$name; best_value=$value; }
  done
  [[ -n $best && -z ${_dotcom_hint_shown[$best]} ]] || return 0
  _dotcom_hint_shown[$best]=1
  local -A c=("${(@kv)_dotcom_color}")
  print -P -- "%F{${c[user]}}[:|]%f %F{${c[dim]}}It looks like you're typing%f %F{${c[fg]}}${best_value//\%/%%}%f%F{${c[dim]}}. Your alias does that:%f %B%F{${c[text]}}${best//\%/%%}%f%b"
}
