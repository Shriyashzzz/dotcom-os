# Mod: nowplaying. The song that's playing, like a 2000 media player's
# title bar:
#
#   ♫ now playing: Artist – Track      under the banner
#   dotcom np                          right now
#
# macOS: Music or Spotify (the first time, macOS asks whether your
# terminal may see what they're playing). Linux: anything playerctl knows,
# if playerctl is installed. Off until you turn it on.

_dotcom_mod nowplaying fun off "the song that's playing, under the banner and with dotcom np"
_dotcom_mod_example nowplaying 'dotcom np'
_dotcom_mod_cmd np nowplaying
_dotcom_mod_cmd nowplaying nowplaying

# "Artist – Track" in $REPLY, or returns 1 when nothing is playing
_dotcom_np_get() {
  REPLY=''
  if [[ $OSTYPE == darwin* ]] && (( $+commands[osascript] )); then
    # "is running" doesn't start an app that's closed
    # The app is only named inside `run script`, once it's known to be running,
    # so a Mac without Spotify never gets a "Where is Spotify?" dialog.
    # at most 2 seconds: while macOS waits for you to allow it (or on a Mac
    # with no one to ask), osascript would wait forever and hold up the banner
    REPLY=$(perl -e 'alarm shift; exec @ARGV' 2 osascript 2>/dev/null <<'APPLESCRIPT'
on np(appName)
  if application appName is running then
    return run script "tell application \"" & appName & "\"
  if player state is playing then return (artist of current track) & \" – \" & (name of current track)
end tell
return \"\""
  end if
  return ""
end np
set s to np("Spotify")
if s is "" then set s to np("Music")
return s
APPLESCRIPT
)
  elif (( $+commands[playerctl] )); then
    [[ $(playerctl status 2>/dev/null) == Playing ]] && \
      REPLY=$(playerctl metadata --format '{{artist}} – {{title}}' 2>/dev/null)
  fi
  [[ -n $REPLY && $REPLY != ' – ' ]]
}

_dotcom_mod_nowplaying_banner() {
  _dotcom_np_get || return 1
  REPLY="♫ now playing: $REPLY"
}

_dotcom_mod_nowplaying_cmd() {
  local -A c=("${(@kv)_dotcom_color}")
  if _dotcom_np_get; then
    print -P -- "%F{${c[spark]}}♫%f %F{${c[dim]}}now playing:%f %F{${c[text]}}${REPLY//\%/%%}%f"
  else
    _dotcom_note "nothing playing. The silence of a 56k modem that finally connected."
  fi
}

_dotcom_mod_nowplaying_complete() { (( CURRENT == 3 )) && compadd -x 'nothing to add: dotcom np shows the song that is playing' }
