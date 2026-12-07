# Screensaver: stars. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(stars)
_dotcom_screensaver_desc[stars]='warp speed, like every office PC in 1998'

# ---------------------------------------------------------------------------
# stars: fly through a starfield
# ---------------------------------------------------------------------------

_dotcom_ss_star_new() {
  fx[$1]=$(( (RANDOM / 32767.0) * 2 - 1 ))
  fy[$1]=$(( (RANDOM / 32767.0) * 2 - 1 ))
  fz[$1]=${2:-1.0}
}

_dotcom_ss_stars_init() {
  local -i i
  for (( i = 1; i <= 45; i++ )); do
    _dotcom_ss_star_new $i $(( 0.1 + (RANDOM / 32767.0) * 0.9 ))
    sx[i]=0 sy[i]=0
  done
}

_dotcom_ss_stars_frame() {
  local -F cx=$(( cols / 2.0 )) cy=$(( rows / 2.0 ))
  local -i i px py
  local star color

  for (( i = 1; i <= 45; i++ )); do
    (( sx[i] > 0 )) && frame+="\e[${sy[i]};${sx[i]}H "
    fz[i]=$(( fz[i] - 0.018 ))
    px=$(( int(cx + fx[i] / fz[i] * cx) ))
    py=$(( int(cy + fy[i] / fz[i] * cy) ))
    if (( fz[i] <= 0.02 || px < 1 || px > cols || py < 1 || py >= rows )); then
      _dotcom_ss_star_new $i
      sx[i]=0
      continue
    fi
    # nearer stars are brighter and bigger
    if (( fz[i] > 0.66 )); then
      star='.' color=${c[dim]}
    elif (( fz[i] > 0.33 )); then
      star='+' color=${c[fg]}
    else
      star='✦' color=${c[text]}
    fi
    _dotcom_ss_put $py $px $color $star
    sx[i]=$px sy[i]=$py
  done
  _dotcom_ss_caption "dotcom.os ✦ press any key"
}
