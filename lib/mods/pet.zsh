# Mod: pet. A pocket pet that lives in your prompt, 1997-style.
#
#   Pixel (•‿•)              in the prompt
#   dotcom pet               how it's doing
#   dotcom pet feed          a snack
#   dotcom pet name Bit      rename it
#
# Commits feed it. Commands that work cheer it up; errors upset it. It
# gets hungry over a few hours and sleeps at night (11pm to 7am). It never
# dies: the worst that happens is it sulks until you commit something.

_dotcom_mod pet fun off 'a pocket pet in your prompt: commits feed it, errors upset it'
_dotcom_mod_example pet 'dotcom pet · dotcom pet feed'
_dotcom_mod_cmd pet pet

typeset -g _dotcom_pet_file=$_dotcom_mod_dir/pet
typeset -gA _dotcom_pet=()

_dotcom_pet_load() {
  _dotcom_pet=(name Pixel born $EPOCHSECONDS food 80 joy 80 last $EPOCHSECONDS fed 0)
  [[ -r $_dotcom_pet_file ]] || return 0
  local key value
  while IFS='=' read -r key value; do
    [[ -n $key && -n ${_dotcom_pet[$key]+x} ]] && _dotcom_pet[$key]=$value
  done < $_dotcom_pet_file
}

_dotcom_pet_save() {
  [[ -d ${_dotcom_pet_file:h} ]] || command mkdir -p ${_dotcom_pet_file:h} 2>/dev/null
  local key
  local -a lines=()
  for key in name born food joy last fed; do
    lines+=("$key=${_dotcom_pet[$key]}")
  done
  print -rl -- $lines >| $_dotcom_pet_file 2>/dev/null
}

# time passes: hungrier by about 5 an hour, a little less cheerful
_dotcom_pet_tick() {
  local -i mins=$(( (EPOCHSECONDS - _dotcom_pet[last]) / 60 ))
  (( mins > 0 )) || return 0
  local -i food=$(( _dotcom_pet[food] - mins / 12 )) joy=$(( _dotcom_pet[joy] - mins / 30 ))
  (( food < 0 )) && food=0
  (( joy < 0 )) && joy=0
  _dotcom_pet[food]=$food
  _dotcom_pet[joy]=$joy
  _dotcom_pet[last]=$EPOCHSECONDS
}

_dotcom_pet_change() {
  local key=$1
  local -i v=$(( _dotcom_pet[$key] + $2 ))
  (( v > 100 )) && v=100
  (( v < 0 )) && v=0
  _dotcom_pet[$key]=$v
}

_dotcom_pet_asleep() {
  local hour
  strftime -s hour '%H' $EPOCHSECONDS
  (( 10#$hour >= 23 || 10#$hour < 7 ))   # 08 is 8, not a bad octal number
}

# its face and how it feels, in $reply: face mood
_dotcom_pet_mood() {
  local -i food=${_dotcom_pet[food]} joy=${_dotcom_pet[joy]}
  if _dotcom_pet_asleep; then reply=('(-.-)zZ' 'asleep')
  elif (( food < 20 )); then reply=('(°o°)' 'hungry: a commit would do')
  elif (( joy < 25 )); then reply=('(;_;)' 'sulking: too many errors')
  elif (( joy >= 75 && food >= 50 )); then reply=('(^o^)' 'thrilled')
  else reply=('(•‿•)' 'content')
  fi
}

_dotcom_mod_pet_after() {
  local -i exit_status=$1
  _dotcom_pet_load
  _dotcom_pet_tick
  if (( exit_status == 0 )); then
    _dotcom_pet_change joy 1
    if [[ $3 == git\ commit* ]]; then
      _dotcom_pet_change food 25
      _dotcom_pet_change joy 5
      _dotcom_pet[fed]=$(( _dotcom_pet[fed] + 1 ))
    fi
  elif (( exit_status != 130 )); then
    _dotcom_pet_change joy -3
  fi
  _dotcom_pet_save
}

_dotcom_mod_pet_badge() {
  _dotcom_pet_load
  _dotcom_pet_tick
  _dotcom_pet_mood
  REPLY="${_dotcom_pet[name]} ${reply[1]}"
}

_dotcom_pet_bar() {
  local -i v=$1 n=$(( $1 / 10 ))
  REPLY="${(l:n::█:)}${(l:10-n::░:)} ${v}%%"
}

_dotcom_mod_pet_cmd() {
  local -A c=("${(@kv)_dotcom_color}")
  _dotcom_pet_load
  _dotcom_pet_tick
  case $1 in
    feed|snack)
      if _dotcom_pet_asleep; then
        _dotcom_note "${_dotcom_pet[name]} is asleep. Let it be."
        return
      fi
      _dotcom_pet_change food 15
      _dotcom_pet_change joy 3
      _dotcom_pet_save
      _dotcom_ok "${_dotcom_pet[name]} munches happily. (Commits are its favorite food.)"
      return
      ;;
    name|rename)
      local new="${*[2,-1]}"
      new=${new//[^A-Za-z0-9 ._-]/}
      if [[ -z $new ]]; then
        _dotcom_fail "use: dotcom pet name <name>"
        return 1
      fi
      _dotcom_pet[name]=${new[1,16]}
      _dotcom_pet_save
      _dotcom_ok "say hi to ${_dotcom_pet[name]}"
      return
      ;;
  esac
  _dotcom_pet_save
  _dotcom_pet_mood
  local face=${reply[1]} mood=${reply[2]}
  # (print -P reads backslashes, so each one in a mouth is written twice)
  local eyes='o  o' mouth='\\__/'
  case $mood in
    asleep)   eyes='-  -'; mouth=' __ ' ;;
    hungry*)  eyes='O  O'; mouth=' () ' ;;
    sulking*) eyes=';  ;'; mouth=' /\\ ' ;;
    thrilled) eyes='^  ^'; mouth='\\__/' ;;
    *)        eyes='•  •'; mouth=' ‿‿ ' ;;
  esac
  local -i days=$(( (EPOCHSECONDS - _dotcom_pet[born]) / 86400 ))
  print
  print -P -- "      %F{${c[user]}}.-\"\"\"\"-.%f"
  print -P -- "     %F{${c[user]}}/  ${eyes}  \\\\%f      %B%F{${c[text]}}${_dotcom_pet[name]//\%/%%}%f%b %F{${c[dim]}}${face//\%/%%}%f"
  print -P -- "    %F{${c[user]}}|   ${mouth}   |%f     %F{${c[fg]}}${mood}%f"
  print -P -- "     %F{${c[user]}}\\\\________/%f      %F{${c[dim]}}${days} day$( (( days == 1 )) || print s) old · ${_dotcom_pet[fed]} commit$( (( _dotcom_pet[fed] == 1 )) || print s) eaten%f"
  print -P -- "       %F{${c[user]}}\"    \"%f"
  print
  _dotcom_pet_bar ${_dotcom_pet[food]}
  print -P -- "    %F{${c[dim]}}food%f  %F{${c[branch]}}${REPLY}%f"
  _dotcom_pet_bar ${_dotcom_pet[joy]}
  print -P -- "    %F{${c[dim]}}joy %f  %F{${c[spark]}}${REPLY}%f"
  print
  _dotcom_note "commits feed it · dotcom pet feed for a snack · dotcom pet name <name>"
}

_dotcom_mod_pet_complete() {
  (( CURRENT == 3 )) || { [[ $words[3] == (name|rename) ]] && compadd -x 'a new name, like: Bit'; return }
  local -a picks=(
    'feed:a snack (commits are its favorite food)'
    'name:give it a new name, like: name Bit'
  )
  _describe -t pet 'your pet' picks
  compadd -x 'or nothing: see how it is doing'
}

# switched on for the first time: a pet hatches
_dotcom_mod_pet_toggle() {
  [[ $1 == on && ! -r $_dotcom_pet_file ]] || return 0
  _dotcom_pet_load
  _dotcom_pet_save
  _dotcom_note "a new pet hatched: ${_dotcom_pet[name]}. Say hi: dotcom pet"
}
