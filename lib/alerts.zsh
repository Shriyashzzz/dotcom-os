# Sounds and "download complete" alerts.
#
#   DOTCOM_SOUND=on       dial-up sound when a window opens, a chime when a
#                         long command finishes (off unless you turn it on)
#   DOTCOM_NOTIFY=off     no notification when a long command finishes
#   DOTCOM_NOTIFY_MIN=30  how many seconds counts as long

# Plays sounds/$1.wav in the background, if sound is on.
_dotcom_play() {
  [[ ${DOTCOM_SOUND:-off} == on ]] || return 0
  local file=$_dotcom_dir/sounds/$1.wav
  [[ -r $file ]] || return 0

  if (( $+commands[afplay] )); then
    afplay -v 0.45 $file &>/dev/null &!
  elif (( $+commands[paplay] )); then
    paplay $file &>/dev/null &!
  elif (( $+commands[aplay] )); then
    aplay -q $file &>/dev/null &!
  fi
}

# Is the terminal this shell runs in the app you're looking at right now?
_dotcom_terminal_is_front() {
  # macOS tells every app's processes which app they belong to
  [[ -n $__CFBundleIdentifier ]] || return 1
  (( $+commands[lsappinfo] )) || return 1
  local front=$(lsappinfo info -only bundleid "$(lsappinfo front 2>/dev/null)" 2>/dev/null)
  [[ $front == *\"$__CFBundleIdentifier\"* ]]
}

# Shows a desktop notification: $1 = title, $2 = message.
_dotcom_notify() {
  if [[ $OSTYPE == darwin* ]] && (( $+commands[osascript] )); then
    # the text goes in as arguments, never pasted into the script
    osascript - "$1" "$2" &>/dev/null <<'APPLESCRIPT'
on run argv
  display notification (item 2 of argv) with title (item 1 of argv)
end run
APPLESCRIPT
  elif (( $+commands[notify-send] )); then
    notify-send -- "$1" "$2" &>/dev/null
  fi
}

# Called by the prompt after every command.
_dotcom_after_command() {
  local -F elapsed=${_dotcom_last_elapsed:-0}
  (( elapsed >= ${DOTCOM_NOTIFY_MIN:-30} )) || return 0
  [[ ${DOTCOM_NOTIFY:-on} == off && ${DOTCOM_SOUND:-off} != on ]] && return 0

  _dotcom_format_duration $elapsed
  local took=$REPLY cmd=${_dotcom_last_cmd[1,60]} title
  local message="$cmd · $took"
  if (( _dotcom_last_status == 0 )); then
    title="You've got mail!"
    message="download complete: $message"
  else
    _dotcom_http_status $_dotcom_last_status "$_dotcom_last_cmd"
    title="dotcom.os: ${reply[1]} ${reply[2]}"
  fi

  # in the background, so the prompt shows up right away
  {
    if ! _dotcom_terminal_is_front; then
      [[ ${DOTCOM_NOTIFY:-on} != off ]] && _dotcom_notify "$title" "$message"
      _dotcom_play done
    fi
  } &!
}
