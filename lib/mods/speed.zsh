# Mod: speed. How fast dotcom.os loads, and what's slow:
#
#   dotcom speed
#
#   THIS PAGE LOADED IN 0.042s · best viewed on a T1
#   prompt    9 ms     the last prompt, from command to ready
#   modkit   11 ms     ████
#   prompt    6 ms     ██
#   …
#
# It times every part as a window opens, so there's nothing to set up.

_dotcom_mod speed useful on 'dotcom speed: how long dotcom.os takes to load, part by part'
_dotcom_mod_example speed 'dotcom speed'
_dotcom_mod_cmd speed speed

_dotcom_mod_speed_cmd() {
  local -A c=("${(@kv)_dotcom_color}")
  local -F total=${_dotcom_load_total:-0}
  local -a rows=()
  local part
  for part in ${(k)_dotcom_load_ms}; do
    rows+=("$(printf '%09.3f' ${_dotcom_load_ms[$part]}) $part")
  done
  local verdict='best viewed on a T1'
  (( total > 150 )) && verdict='best viewed on a 56k modem, with patience'
  (( total > 60 && total <= 150 )) && verdict='best viewed on DSL'

  print
  print -P -- "  %B%F{${c[dir]}}THIS PAGE LOADED IN $(printf '%.3f' $(( total / 1000 )))s%f%b %F{${c[dim]}}· ${verdict}%f"
  print
  if (( ${_dotcom_prompt_ms:-0} > 0 )); then
    print -P -- "    %F{${c[text]}}${(r:12:)${:-the prompt}}%f %F{${c[fg]}}$(printf '%5.1f' $_dotcom_prompt_ms) ms%f  %F{${c[dim]}}to draw (git fills in after, in the background)%f"
    print
  fi
  local row ms name
  local -i bar
  for row in ${${(On)rows}[1,14]}; do
    ms=${row%% *}
    name=${row#* }
    name=${name/#mod:/mod }
    (( bar = int(ms / (total > 0 ? total : 1) * 30 + 0.5) ))
    (( bar < 1 )) && bar=1
    print -P -- "    %F{${c[user]}}${(r:12:)name}%f %F{${c[fg]}}$(printf '%5.1f' $ms) ms%f  %F{${c[branch]}}${(l:bar::█:)}%f"
  done
  print
  _dotcom_note "modkit includes the mods listed below it. Slow one? dotcom mods off <name>"
}

_dotcom_mod_speed_complete() { (( CURRENT == 3 )) && compadd -x 'nothing to add: how long each part of dotcom.os takes to load' }
