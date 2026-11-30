# Screensaver: popups. Registers itself; lib/screensaver.zsh runs it.

_dotcom_screensavers+=(popups)
_dotcom_screensaver_desc[popups]='pop-up ads until the computer gives up'

# ---------------------------------------------------------------------------
# popups: pop-up ads until the computer gives up
# ---------------------------------------------------------------------------

typeset -ga _dotcom_ss_popups=(
  'Congratulations!|You are visitor #1,000,000!|[ Claim prize ]'
  'Warning|Your computer is running SLOW.|[ Speed it up ] [ Also speed it up ]'
  'Hot IPOs in your area|3 startups near you want your money.|[ Invest ] [ Invest more ]'
  'Pre-approved!|You qualify for a $400M valuation.|[ Accept ]'
  'Error 404|Profit not found.|[ OK ] [ Pivot ]'
  'Download|trailer.mpg: 3% done, 6 hours left.|[ Cancel ]'
  'Install toolbar?|Get 14 toolbars for faster browsing!|[ Yes ] [ Also yes ]'
  'Y2K update|Restart now to survive the millennium?|[ Restart ] [ Panic ]'
  'Are you sure?|Do you really want to quit?|[ OK ] [ Cancel ] [ Maybe ]'
  'New message|Synergy Weekly, issue #4,812.|[ Read ] [ Read later ]'
  'Free screensaver!|You are looking at it right now.|[ Wow ]'
  'Low disk space|Only 3 MB left on drive C:.|[ Delete everything ]'
  'Security alert|Your password is "password".|[ Change it ] [ Keep it ]'
  'Survey|Rate this pop-up from 1 to 10.|[ 10 ] [ 10 ] [ 10 ]'
  'Click here!|Clicking here does nothing. Click anyway.|[ Click ]'
  'Business plan|Step 3 is still "???".|[ Ship it ]'
  'Stock options|Your 40,000 options are worth $0.00.|[ Frame them ]'
  'Burn rate alert|You spent $2M on a launch party.|[ Worth it ]'
)

_dotcom_ss_popups_init() {
  st=(count 0 phase add timer 0)
}

# draws one pop-up: title, message, buttons at row $1 col $2, width $3
_dotcom_ss_popup_draw() {
  local -i y=$1 x=$2 w=$3
  local title=$4 msg=$5 buttons=$6
  local bar=' ' gray='#c0c0c0' blue='#1673d1' ink='#000000' white='#ffffff'
  local head=" ${title}"
  head+="${(l:$(( w - ${#head} - 4 )):: :)}[x] "
  _dotcom_ss_putbg $y $x $white $blue "$head"
  _dotcom_ss_putbg $(( y + 1 )) $x $ink $gray "${(r:$w:: :)bar}"
  _dotcom_ss_putbg $(( y + 2 )) $x $ink $gray "${(r:$w:: :)${:-  $msg}}"
  _dotcom_ss_putbg $(( y + 3 )) $x $ink $gray "${(r:$w:: :)bar}"
  local -i pad=$(( (w - ${#buttons}) / 2 ))
  _dotcom_ss_putbg $(( y + 4 )) $x $ink $gray "${(r:$w:: :)${(l:$(( pad + ${#buttons} )):: :)buttons}}"
  _dotcom_ss_putbg $(( y + 5 )) $x $ink $gray "${(r:$w:: :)bar}"
}

_dotcom_ss_popups_frame() {
  st[timer]=$(( st[timer] + 1 ))

  if [[ ${st[phase]} == add ]]; then
    if (( st[timer] % 10 == 1 )); then
      local -a parts=("${(@s:|:)_dotcom_ss_popups[RANDOM % ${#_dotcom_ss_popups} + 1]}")
      local -i w=$(( ${#parts[2]} + 6 ))
      (( ${#parts[3]} + 6 > w )) && w=$(( ${#parts[3]} + 6 ))
      (( ${#parts[1]} + 10 > w )) && w=$(( ${#parts[1]} + 10 ))
      (( w > cols )) && w=$cols
      local -i x=$(( RANDOM % (cols - w + 1) + 1 )) y=$(( RANDOM % (rows - 7) + 1 ))
      _dotcom_ss_popup_draw $y $x $w "${parts[@]}"
      st[count]=$(( st[count] + 1 ))
      if (( st[count] >= 24 )); then
        st[phase]=oom st[timer]=0
        local -i bw=52
        (( bw > cols )) && bw=$cols
        _dotcom_ss_popup_draw $(( rows / 2 - 3 )) $(( (cols - bw) / 2 + 1 )) $bw \
          'System error' 'Out of memory: too many pop-ups.' '[ Close all windows ]'
      fi
    fi
  elif (( st[timer] > 45 )); then
    frame+="\e[2J"
    st=(count 0 phase add timer 0)
  fi
  _dotcom_ss_putbg $rows 1 ${c[text]} ${c[bg]} "${(r:$cols:: :)${:- pop-ups: ${st[count]} · press any key}}"
}
