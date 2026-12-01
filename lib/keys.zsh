# Text selection on the command line, like in any Mac text field:
#
#   Shift+← / Shift+→              select a character at a time
#   Option+Shift+← / →             select a word at a time (Ctrl+Shift too)
#   Shift+↑ / Shift+↓              select to the start / end of the line
#   Shift+Home / Shift+End         the same
#   Ctrl+A                         to the start of the line, as always,
#                                  with the whole line selected: Delete
#                                  deletes it; any other key (typing,
#                                  arrows, Ctrl+K…) works as it always did
#   Delete / Backspace             delete the selection
#   typing or pasting              replaces a Shift+arrow selection
#   Cmd+C                          copy (see below)
#   Ctrl+Z                         undo, while you're typing
#
# Terminal.app keeps Cmd+C for itself and never passes it to the shell, so
# a selection goes to the clipboard once you stop selecting for half a
# second: Cmd+C then has nothing to do, and Cmd+V pastes it. A selection
# you delete or type over before then is never copied, and clipboard
# managers see one copy, not every step of the selection.
# DOTCOM_AUTOCOPY=off leaves the clipboard alone.
#
# The selection is drawn in the theme's colors, unless your zle_highlight
# already sets a region style.
#
# DOTCOM_KEYS=off puts every key back the way it was.

autoload -Uz add-zle-hook-widget

typeset -ga _dotcom_keys_maps=(emacs viins)

# the keys (as the terminal sends them), and the widget each one runs
typeset -gA _dotcom_keys=(
  $'\e[1;2D'   _dotcom_sel_left       # Shift+←
  $'\e[1;2C'   _dotcom_sel_right      # Shift+→
  $'\e[1;2A'   _dotcom_sel_up         # Shift+↑
  $'\e[1;2B'   _dotcom_sel_down       # Shift+↓
  $'\e[1;2H'   _dotcom_sel_home       # Shift+Home
  $'\e[1;2F'   _dotcom_sel_end        # Shift+End
  $'\e[1;4D'   _dotcom_sel_word_left  # Option+Shift+←
  $'\e[1;4C'   _dotcom_sel_word_right # Option+Shift+→
  $'\e[1;10D'  _dotcom_sel_word_left  #   …as some terminals send it
  $'\e[1;10C'  _dotcom_sel_word_right
  $'\e\e[1;2D' _dotcom_sel_word_left  #   …with "Use Option as Meta key"
  $'\e\e[1;2C' _dotcom_sel_word_right
  $'\e[1;6D'   _dotcom_sel_word_left  # Ctrl+Shift+←
  $'\e[1;6C'   _dotcom_sel_word_right # Ctrl+Shift+→
  $'\x01'      _dotcom_sel_all        # Ctrl+A
  $'\x1a'      _dotcom_sel_undo       # Ctrl+Z
  $'\x7f'      _dotcom_sel_delete     # Backspace
  $'\e\x7f'    _dotcom_sel_delete     # Option+Backspace (deletes a selection, else a word)
  $'\x08'      _dotcom_sel_delete     # Backspace on some keyboards
  $'\e[3~'     _dotcom_sel_delete     # Delete (fn+Backspace)
)

# What each key did before, so it still works with no selection, and with
# DOTCOM_KEYS=off. Recorded once, so `dotcom reload` doesn't record ours.
if (( ! ${+_dotcom_keys_before} )); then
  typeset -gA _dotcom_keys_before=()
  () {
    # one `bindkey -L` per keymap (forking once per key cost ~30 ms)
    local map key line caret ch
    local -i code
    local -A bound
    for map in $_dotcom_keys_maps; do
      bound=()
      for line in ${(f)"$(bindkey -M $map -L 2>/dev/null)"}; do
        # bindkey -M emacs "^A" beginning-of-line
        [[ $line == "bindkey -M $map \""* ]] || continue
        line=${line#"bindkey -M $map \""}
        caret=${line%%\" *}
        bound[$caret]=${line##* }
      done
      for key in ${(k)_dotcom_keys}; do
        # the key as bindkey writes it: ^[ for Esc, ^? for Delete, ^A…
        caret=''
        for ch in ${(s::)key}; do
          code=$(( #ch ))
          if (( code == 127 )); then caret+='^?'
          elif (( code < 32 )); then caret+="^${(#)$(( code + 64 ))}"
          else caret+=$ch
          fi
        done
        [[ -n ${bound[$caret]} ]] && _dotcom_keys_before[$map:$key]=${bound[$caret]}
      done
    done
  }
fi

# The selection we made: anchor and cursor, plus the line as it was, so
# typing over it can be undone into a replacement.
typeset -g _dotcom_sel_on=0 _dotcom_sel_buffer=''
typeset -gi _dotcom_sel_cursor=0 _dotcom_sel_mark=0
# 1 for Ctrl+A's selection: only Delete acts on it, every other key does
# what it did before (so Ctrl+A then `sudo ` still adds sudo at the front)
typeset -gi _dotcom_sel_soft=0

_dotcom_keys_enabled() { [[ ${DOTCOM_KEYS:-on} != off ]] }

# The keymap in use. $KEYMAP says "main" when main is a link to emacs or
# viins (bindkey -e / -v), so which one is looked up at each new line.
typeset -g _dotcom_main_map=emacs
_dotcom_main_map_check() {
  local link
  link=$(bindkey -lL main 2>/dev/null)
  if [[ $link == *viins* ]]; then _dotcom_main_map=viins; else _dotcom_main_map=emacs; fi
}
typeset -gi _dotcom_main_map_checked=0
_dotcom_keymap() {
  REPLY=$KEYMAP
  if [[ $REPLY == main ]]; then
    # looked up at most once a line, and only when a key needs it
    (( _dotcom_main_map_checked )) || { _dotcom_main_map_check; _dotcom_main_map_checked=1 }
    REPLY=$_dotcom_main_map
  fi
  return 0
}

# Runs whatever the key did before dotcom.os bound it.
_dotcom_keys_fallback() {
  emulate -L zsh
  _dotcom_keymap
  local map=emacs
  [[ $REPLY == viins ]] && map=viins
  local before=${_dotcom_keys_before[$map:$KEYS]}
  [[ -n $before && $before != undefined-key && $before != _dotcom_* ]] || return 0
  zle $before
}

# Puts text on the clipboard: pbcopy on a Mac, wl-copy/xclip/xsel on
# Linux, otherwise the terminal's own clipboard escape (OSC 52).
_dotcom_clipboard() {
  [[ ${DOTCOM_AUTOCOPY:-on} != off ]] || return 0
  _dotcom_clipboard_put "$1"
}

# Copies the selection once it has stayed put for half a second: a timer in
# the background (zle -F) answers, and only a selection that's still there
# is copied. Each new step of the selection restarts the timer.
typeset -g _dotcom_sel_pending=''
typeset -gi _dotcom_sel_timer=-1
_dotcom_sel_copy_later() {
  [[ ${DOTCOM_AUTOCOPY:-on} != off ]] || return 0
  _dotcom_sel_copy_cancel
  _dotcom_sel_pending=$1
  [[ -n $1 ]] || return 0
  local -i fd
  # zselect waits in hundredths of a second, inside zsh (no sleep to start)
  exec {fd}< <(zmodload zsh/zselect 2>/dev/null; zselect -t 50 2>/dev/null; print)
  _dotcom_sel_timer=$fd
  zle -F $fd _dotcom_sel_copy_ready
}
_dotcom_sel_copy_cancel() {
  _dotcom_sel_pending=''
  (( _dotcom_sel_timer >= 0 )) || return 0
  zle -F $_dotcom_sel_timer 2>/dev/null
  exec {_dotcom_sel_timer}<&- 2>/dev/null
  _dotcom_sel_timer=-1
}
_dotcom_sel_copy_ready() {
  emulate -L zsh
  local text=$_dotcom_sel_pending
  _dotcom_sel_copy_cancel
  (( _dotcom_sel_on )) || return 0
  # a key or password never goes to the clipboard (or its manager's history)
  if (( $+functions[_dotcom_private_line] )) && _dotcom_private_line "$text"; then
    return 0
  fi
  _dotcom_clipboard "$text"
  return 0
}

# the same, whatever autocopy says (for dotcom copy, which you asked for)
_dotcom_clipboard_put() {
  [[ -n $1 ]] || return 0
  if (( $+commands[pbcopy] )); then
    print -rn -- "$1" | pbcopy
  elif [[ -n $WAYLAND_DISPLAY ]] && (( $+commands[wl-copy] )); then
    print -rn -- "$1" | wl-copy 2>/dev/null
  elif [[ -n $DISPLAY ]] && (( $+commands[xclip] )); then
    print -rn -- "$1" | xclip -selection clipboard 2>/dev/null
  elif [[ -n $DISPLAY ]] && (( $+commands[xsel] )); then
    print -rn -- "$1" | xsel --clipboard --input 2>/dev/null
  else
    printf '\e]52;c;%s\a' "$(print -rn -- "$1" | base64 | tr -d '\n')" > /dev/tty
  fi
}

# The selected text, and where it starts and ends.
_dotcom_sel_range() {
  local -i lo=$MARK hi=$CURSOR
  (( lo > hi )) && { lo=$CURSOR; hi=$MARK }
  reply=($lo $hi)
}

# Starts a selection (or keeps the one going), moves the cursor with the
# given widget, then copies what's selected.
_dotcom_sel_move() {
  emulate -L zsh
  if (( ! REGION_ACTIVE || ! _dotcom_sel_on )); then
    MARK=$CURSOR
    REGION_ACTIVE=1
    _dotcom_sel_on=1
  fi
  _dotcom_sel_soft=0   # Shift+arrows after Ctrl+A make it a real selection
  zle $1
  _dotcom_sel_remember
}

_dotcom_sel_remember() {
  _dotcom_sel_buffer=$BUFFER
  _dotcom_sel_cursor=$CURSOR
  _dotcom_sel_mark=$MARK      # a paste moves MARK, so keep our own copy
  _dotcom_sel_range
  _dotcom_sel_copy_later "${BUFFER[reply[1]+1,reply[2]]}"
}

_dotcom_sel_done() {
  REGION_ACTIVE=0
  _dotcom_sel_on=0
  _dotcom_sel_soft=0
  _dotcom_sel_copy_cancel
}

_dotcom_sel_left()       { _dotcom_keys_enabled || { _dotcom_keys_fallback; return }; _dotcom_sel_move .backward-char }
_dotcom_sel_right()      { _dotcom_keys_enabled || { _dotcom_keys_fallback; return }; _dotcom_sel_move .forward-char }
_dotcom_sel_home()       { _dotcom_keys_enabled || { _dotcom_keys_fallback; return }; _dotcom_sel_move .beginning-of-line }
_dotcom_sel_end()        { _dotcom_keys_enabled || { _dotcom_keys_fallback; return }; _dotcom_sel_move .end-of-line }
_dotcom_sel_word_left()  { _dotcom_keys_enabled || { _dotcom_keys_fallback; return }; _dotcom_sel_move .backward-word }
_dotcom_sel_word_right() { _dotcom_keys_enabled || { _dotcom_keys_fallback; return }; _dotcom_sel_move .emacs-forward-word }

# Up and down: a line up or down in a multi-line command, otherwise to the
# start or end of the line.
_dotcom_sel_line_up()   { zle .up-line   || zle .beginning-of-line }
_dotcom_sel_line_down() { emulate -L zsh; zle .down-line || zle .end-of-line }
zle -N _dotcom_sel_line_up
zle -N _dotcom_sel_line_down
_dotcom_sel_up()   { _dotcom_keys_enabled || { _dotcom_keys_fallback; return }; _dotcom_sel_move _dotcom_sel_line_up }
_dotcom_sel_down() { _dotcom_keys_enabled || { _dotcom_keys_fallback; return }; _dotcom_sel_move _dotcom_sel_line_down }

# Ctrl+A: to the start of the line, as always, with the line selected.
# Delete then deletes it all; any other key works as after a plain Ctrl+A.
# On an empty line it does only what it did before.
_dotcom_sel_all() {
  emulate -L zsh
  if ! _dotcom_keys_enabled || [[ -z $BUFFER ]]; then
    _dotcom_keys_fallback
    return
  fi
  MARK=$#BUFFER
  CURSOR=0
  REGION_ACTIVE=1
  _dotcom_sel_on=1
  _dotcom_sel_remember
  _dotcom_sel_soft=1
}

# Delete/Backspace: with a selection, delete it; without one, as before.
_dotcom_sel_delete() {
  emulate -L zsh
  if _dotcom_keys_enabled && (( REGION_ACTIVE && _dotcom_sel_on )); then
    _dotcom_sel_range
    BUFFER=${BUFFER[1,reply[1]]}${BUFFER[reply[2]+1,-1]}
    CURSOR=$reply[1]
    _dotcom_sel_done
  else
    _dotcom_keys_fallback
  fi
}

# Ctrl+Z: undo. Cmd+Z is Terminal.app's, like
# Cmd+C. (A running program still gets Ctrl+Z as "pause": this only acts at
# the prompt.)
_dotcom_sel_undo() {
  emulate -L zsh
  # also on an empty line: Ctrl+A, Delete, Ctrl+Z brings it all back. But
  # with nothing typed or changed on this line, Ctrl+Z does what it did
  # before (oh-my-zsh's fancy-ctrl-z resumes a paused job, say)
  if _dotcom_keys_enabled && { [[ -n $BUFFER ]] || (( UNDO_CHANGE_NO != _dotcom_sel_undo_start )) }; then
    _dotcom_sel_done
    zle .undo
  else
    _dotcom_keys_fallback
  fi
}

# After every other key: typing or pasting replaces the selection, and
# anything else (an arrow, say) just ends it.
_dotcom_sel_after_key() {
  emulate -L zsh
  (( _dotcom_sel_on )) || return 0
  [[ $LASTWIDGET == _dotcom_sel_* ]] && return 0
  # a paste redraws once before its text arrives: that keeps the selection
  [[ $LASTWIDGET == *bracketed-paste* && $BUFFER == $_dotcom_sel_buffer ]] && (( CURSOR == _dotcom_sel_cursor )) && return 0

  # Left or Right with a selection lands at its start or end, as in any
  # text field, instead of one character past where the cursor was
  if (( ! _dotcom_sel_soft )) && [[ $LASTWIDGET == (*backward-char|*forward-char) ]]; then
    local -i a=$_dotcom_sel_mark z=$_dotcom_sel_cursor
    (( a > z )) && { a=$_dotcom_sel_cursor; z=$_dotcom_sel_mark }
    [[ $LASTWIDGET == *backward-char ]] && CURSOR=$a || CURSOR=$z
    _dotcom_sel_done
    return 0
  fi

  # Ctrl+A's selection: the key already did its usual thing; just end it
  if (( ! _dotcom_sel_soft )) && [[ $LASTWIDGET == (self-insert|*-self-insert|bracketed-paste) ]] && (( CURSOR > _dotcom_sel_cursor )); then
    local typed=${BUFFER[_dotcom_sel_cursor+1,CURSOR]}
    zle .undo     # take the insert back, so the replacement is one undo step
    local -i lo=$_dotcom_sel_mark hi=$_dotcom_sel_cursor
    (( lo > hi )) && { lo=$_dotcom_sel_cursor; hi=$_dotcom_sel_mark }
    BUFFER=${_dotcom_sel_buffer[1,lo]}${typed}${_dotcom_sel_buffer[hi+1,-1]}
    CURSOR=$(( lo + $#typed ))
  fi
  _dotcom_sel_done
}

typeset -gi _dotcom_sel_undo_start=0
_dotcom_sel_reset() {
  emulate -L zsh
  _dotcom_sel_on=0
  _dotcom_sel_soft=0
  _dotcom_sel_undo_start=$UNDO_CHANGE_NO   # where this line's edits begin
  _dotcom_sel_copy_cancel
  _dotcom_main_map_checked=0
}

# The selection in the theme's colors, before each prompt. Leaves a region
# style you set yourself alone.
_dotcom_sel_colors() {
  emulate -L zsh
  [[ ${DOTCOM_KEYS:-on} == off ]] && return 0
  # a region style that isn't ours: yours, so keep it
  local mine=${_dotcom_sel_style:-none}
  [[ -n ${(M)zle_highlight:#region:*} && ${(M)zle_highlight:#region:*} != $mine ]] && return 0
  local style="region:bg=${_dotcom_color[dim]},fg=${_dotcom_color[text]}"
  zle_highlight=(${zle_highlight:#region:*} $style)
  typeset -g _dotcom_sel_style=$style
}
add-zsh-hook precmd _dotcom_sel_colors

() {
  local w
  for w in ${(u)${(v)_dotcom_keys}}; do
    zle -N $w
  done
  local map key
  for map in $_dotcom_keys_maps; do
    for key in ${(k)_dotcom_keys}; do
      bindkey -M $map -- $key ${_dotcom_keys[$key]}
    done
  done
}

add-zle-hook-widget line-pre-redraw _dotcom_sel_after_key
add-zle-hook-widget line-init _dotcom_sel_reset
