# Screensaver: modem. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(modem)
_dotcom_screensaver_desc[modem]='a 56k modem that never quite finishes'

# ---------------------------------------------------------------------------
# modem: a 56k modem that never quite finishes
# ---------------------------------------------------------------------------

typeset -ga _dotcom_ss_dial_script=(
  'ATZ' 'OK' 'ATDT 555-0100' '(beep boop beep beep boop)' 'RING' 'RING'
  'CARRIER 2100' 'PROTOCOL: V.90' 'COMPRESSION: V.42bis' 'CONNECT 56000/ARQ/V90'
)

_dotcom_ss_modem_init() {
  st=(phase dial step 0 t 0 bytes 0 drop $(( 150 + RANDOM % 150 )))
  sn=()
  grid=()   # the waveform
  delay=0.08
}

_dotcom_ss_modem_log() {
  sn+=("$1")
  (( ${#sn} > 9 )) && sn=("${(@)sn[-9,-1]}")
}

_dotcom_ss_modem_frame() {
  local -i w=56 i
  local -i x0=$(( (cols - w) / 2 + 1 )) y0=$(( rows / 2 - 8 ))
  (( x0 < 1 )) && x0=1
  (( y0 < 1 )) && y0=1
  st[t]=$(( st[t] + 1 ))

  case ${st[phase]} in
    dial)
      if (( st[t] % 9 == 0 )); then
        st[step]=$(( st[step] + 1 ))
        _dotcom_ss_modem_log "${_dotcom_ss_dial_script[st[step]]}"
        if (( st[step] >= ${#_dotcom_ss_dial_script} )); then
          st[phase]=online st[t]=0 st[bytes]=0 st[drop]=$(( 150 + RANDOM % 150 ))
        fi
      fi
      ;;
    online)
      st[bytes]=$(( st[bytes] + 300 + RANDOM % 700 ))
      if (( st[t] >= st[drop] )); then
        _dotcom_ss_modem_log 'NO CARRIER'
        _dotcom_ss_modem_log '(someone picked up the phone)'
        st[phase]=hangup st[t]=0
      fi
      ;;
    hangup)
      if (( st[t] > 30 )); then
        _dotcom_ss_modem_log 'redialing...'
        st[phase]=dial st[step]=0 st[t]=0
      fi
      ;;
  esac

  # the lights
  local on=${c[branch]} off=${c[dim]} rd=$off sd=$off hs=$off cd=$off oh=$off
  case ${st[phase]} in
    online) hs=$on cd=$on oh=$on; (( RANDOM % 2 )) && rd=$on; (( RANDOM % 3 == 0 )) && sd=$on ;;
    dial)   oh=$on; (( RANDOM % 4 == 0 )) && sd=$on ;;
  esac
  local -a labels=(HS AA CD OH RD SD TR MR) leds=($hs $on $cd $oh $rd $sd $on $on)

  _dotcom_ss_put $y0 $x0 ${c[dim]} "╭${(l:$(( w - 2 ))::─:)}╮"
  _dotcom_ss_put $y0 $(( x0 + 3 )) ${c[text]} " 56K EXTERNAL MODEM "
  local labels_line='' leds_line=''
  for (( i = 1; i <= 8; i++ )); do
    labels_line+="  ${labels[i]}  "
  done
  _dotcom_ss_put $(( y0 + 1 )) $x0 ${c[dim]} "│${(r:$(( w - 2 )):: :)labels_line}│"
  frame+="\e[$(( y0 + 2 ));${x0}H%F{${c[dim]}}│%f"
  for (( i = 1; i <= 8; i++ )); do
    frame+="   %F{${leds[i]}}●%f  "
  done
  frame+="${(l:$(( w - 2 - 48 )):: :)}%F{${c[dim]}}│%f"

  # the waveform scrolls left
  local bars='▁▂▃▄▅▆▇█' wave=''
  local -i level
  case ${st[phase]} in
    online) level=$(( RANDOM % 8 + 1 )) ;;
    dial)   level=$(( RANDOM % 3 == 0 ? RANDOM % 8 + 1 : 1 )) ;;
    *)      level=1 ;;
  esac
  grid+=($level)
  (( ${#grid} > w - 4 )) && grid=("${(@)grid[-$(( w - 4 )),-1]}")
  for i in $grid; do wave+=${bars[i]}; done
  _dotcom_ss_put $(( y0 + 3 )) $x0 ${c[dim]} "│ "
  _dotcom_ss_put $(( y0 + 3 )) $(( x0 + 2 )) ${c[user]} "${(r:$(( w - 4 )):: :)wave}"
  _dotcom_ss_put $(( y0 + 3 )) $(( x0 + w - 2 )) ${c[dim]} " │"
  _dotcom_ss_put $(( y0 + 4 )) $x0 ${c[dim]} "╰${(l:$(( w - 2 ))::─:)}╯"

  # the log
  for (( i = 1; i <= 9; i++ )); do
    _dotcom_ss_put $(( y0 + 5 + i )) $x0 ${c[fg]} "${(r:$w:: :)sn[i]}"
  done

  # the download that never finishes
  local status_line=''
  if [[ ${st[phase]} == online ]]; then
    _dotcom_ss_commas ${st[bytes]}
    local -i pct=$(( st[bytes] / 400000 ))
    status_line="downloading trailer.mpg  $REPLY bytes  ${pct}%  about 6 hours left"
  fi
  _dotcom_ss_put $(( y0 + 16 )) $x0 ${c[branch]} "${(r:$w:: :)status_line}"
  _dotcom_ss_caption "56k · please don't pick up the phone · press any key"
}
