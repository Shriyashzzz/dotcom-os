# Screensaver: burn. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(burn)
_dotcom_screensaver_desc[burn]='watch the money burn'

# ---------------------------------------------------------------------------
# burn: money falls into an ASCII fire
# ---------------------------------------------------------------------------

_dotcom_ss_bill_new() {
  sx[$1]=$(( RANDOM % (cols - 4) + 1 ))
  fy[$1]=$(( -(RANDOM % 12) ))
  sy[$1]=0
}

_dotcom_ss_burn_init() {
  delay=0.12   # the fire is the busiest style: fewer frames, same look
  local -i H=$(( rows / 3 < 8 ? 8 : rows / 3 )) n i
  st=(W $cols H $H burned 0 max $(( H * 3 )))
  n=$(( cols * H ))
  grid=()
  for (( i = 1; i <= n; i++ )); do grid[i]=0; done
  # the bottom row burns at full heat forever
  for (( i = n - cols + 1; i <= n; i++ )); do grid[i]=${st[max]}; done
  for (( i = 1; i <= 7; i++ )); do _dotcom_ss_bill_new $i; done
}

_dotcom_ss_burn_frame() {
  local -i W=${st[W]} H=${st[H]} max=${st[max]}
  local -i n=$(( W * H )) top=$(( rows - H )) src dst rnd v r col i q
  # flame colors, coolest to hottest
  local -a heat_color=('#3a1212' '#8b1a1a' '#d9480f' '#f76707' '#fcc419' '#fff3bf')
  local heat_chars=' .:-*#█'

  # each cell takes its heat from the one below, drifting and cooling
  for (( src = W + 1; src <= n; src++ )); do
    rnd=$(( RANDOM & 3 ))
    dst=$(( src - W - rnd + 1 ))
    (( dst < 1 )) && dst=1
    v=$(( grid[src] - (RANDOM % 7) ))
    (( v < 0 )) && v=0
    grid[dst]=$v
  done

  # draw the fire, one row at a time, grouping runs of one color
  local line run_color cell_color ch
  for (( r = 1; r < H; r++ )); do
    line="\e[$(( top + r - 1 ));1H"
    run_color=''
    for (( col = 1; col <= W; col++ )); do
      v=${grid[$(( (r - 1) * W + col ))]}
      q=$(( v * 6 / max ))
      (( q > 6 )) && q=6
      ch=${heat_chars[q + 1]}
      if (( q == 0 )); then
        cell_color=''
      else
        cell_color=${heat_color[q]}
      fi
      if [[ $cell_color != $run_color ]]; then
        [[ -n $run_color ]] && line+='%f'
        [[ -n $cell_color ]] && line+="%F{$cell_color}"
        run_color=$cell_color
      fi
      line+=$ch
    done
    [[ -n $run_color ]] && line+='%f'
    frame+=$line
  done

  # the money
  for (( i = 1; i <= 7; i++ )); do
    (( sy[i] > 0 )) && _dotcom_ss_blank ${sy[i]} ${sx[i]} 3
    fy[i]=$(( fy[i] + 0.5 ))
    r=$(( int(fy[i]) ))
    if (( r >= top )); then
      st[burned]=$(( st[burned] + (RANDOM % 900 + 100) * 10000 ))
      _dotcom_ss_bill_new $i
      continue
    fi
    if (( r >= 3 )); then
      _dotcom_ss_put $r ${sx[i]} ${c[branch]} '[$]'
      sy[i]=$r
    else
      sy[i]=0
    fi
  done

  _dotcom_ss_commas ${st[burned]}
  _dotcom_ss_center 1 ${c[text]} "BURN RATE ████▌   burned so far: \$$REPLY"
  _dotcom_ss_caption "money goes in, nothing comes out · press any key"
}
