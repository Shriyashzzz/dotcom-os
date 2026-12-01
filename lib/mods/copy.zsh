# Mod: copy. Right-click, Save As, for the command line:
#
#   dotcom copy          copy the last command you ran
#   dotcom copy path     copy this folder's path
#   dotcom copy <file>   copy what's in a file
#
# Uses the same clipboard as text selection: pbcopy on a Mac; wl-copy,
# xclip or xsel on Linux; otherwise your terminal's own clipboard.

_dotcom_mod copy useful on 'dotcom copy: the last command, this folder path, or a file, to the clipboard'
_dotcom_mod_example copy 'dotcom copy · dotcom copy path'
_dotcom_mod_cmd copy copy

_dotcom_mod_copy_cmd() {
  local what
  case $1 in
    '')
      what=$_dotcom_cmd_before
      if [[ -z $what || $what == dotcom\ copy* ]]; then
        _dotcom_fail "nothing to copy yet: run a command first"
        return 1
      fi
      _dotcom_clipboard_put "$what"
      _dotcom_ok "copied: $what"
      ;;
    path|pwd|folder)
      _dotcom_clipboard_put "$PWD"
      _dotcom_ok "copied: $PWD"
      ;;
    *)
      if [[ ! -f $1 ]]; then
        _dotcom_fail "404 not found: $1"
        return 1
      fi
      if (( $(wc -c < $1) > 1048576 )); then
        _dotcom_fail "$1 is over 1 MB: too big for a 56k clipboard"
        return 1
      fi
      _dotcom_clipboard_put "$(<$1)"
      local -i n=$(wc -l < $1)
      _dotcom_ok "copied what's in $1 ($n line${${n:#1}:+s})"
      ;;
  esac
}

_dotcom_mod_copy_complete() {
  (( CURRENT == 3 )) || return
  local -a picks=('path:this folder'\''s path')
  _describe -t copy 'copy' picks
  compadd -x 'or a file to copy what is in it; nothing copies the last command'
  _files
}
