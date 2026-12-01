# Mod: guard. Catches a risky command before it runs, and asks once:
#
#   ⚠ ARE YOU SURE? This is like hitting Reply All.
#     rm -rf ~ deletes your whole home folder.
#     Press Enter again to run it anyway, or change the line.
#
# It looks at the line when you press Enter; pressing Enter again on the
# same line runs it. What it catches:
#
#   rm -r on /, ~, $HOME, *, . or ..
#   git push --force (not --force-with-lease) to main or master
#   git reset --hard or git clean -f with uncommitted changes
#   chmod/chown -R on / or ~, dd onto a disk, mkfs

_dotcom_mod guard safety on 'asks before risky commands run: rm -rf ~, force-push to main, reset --hard'
_dotcom_mod_example guard 'nothing to type: press Enter twice to run a risky line anyway'

typeset -g _dotcom_guard_armed=''

# Why a command line is risky, in $REPLY; returns 1 when it's fine.
_dotcom_guard_check() {
  setopt localoptions extendedglob
  local line=$1
  local -a w=(${(z)line})
  local cmd=${w[1]} arg
  REPLY=''
  [[ $cmd == (sudo|command|builtin|nocorrect) ]] && { w=("${(@)w[2,-1]}"); cmd=${w[1]}; }

  case $cmd in
    rm)
      local recursive='' target
      for arg in "${(@)w[2,-1]}"; do
        [[ $arg == -[a-zA-Z]#[rR]* || $arg == --recursive ]] && recursive=1
      done
      [[ -n $recursive ]] || return 1
      for arg in "${(@)w[2,-1]}"; do
        [[ $arg == -* ]] && continue
        target=${(Q)arg}
        case $target in
          /|/\*)                 REPLY="$line deletes everything on this computer."; return 0 ;;
          \~|\~/|\~/\*|'$HOME'|'$HOME/'|"$HOME"|"$HOME/")
                                 REPLY="$line deletes your whole home folder."; return 0 ;;
          \*|./\*)               REPLY="$line deletes everything in $(_dotcom_short_path $PWD)."; return 0 ;;
          .|./|..|../)           REPLY="$line deletes $(_dotcom_short_path ${${target:a}:-$PWD}) and everything in it."; return 0 ;;
        esac
      done
      return 1
      ;;
    git)
      local sub=${w[2]}
      if [[ $sub == push ]]; then
        local force='' branch='' word
        for word in "${(@)w[3,-1]}"; do
          [[ $word == (-f|--force|+*) ]] && force=1
          [[ $word == -[a-zA-Z]#f[a-zA-Z]# && $word != --* ]] && force=1
          [[ ${word#+} == (main|master) || $word == *:(main|master) ]] && branch=${${word#+}##*:}
        done
        [[ -n $force ]] || return 1
        if [[ -z $branch ]]; then
          branch=$(_dotcom_git symbolic-ref --quiet --short HEAD 2>/dev/null)
          [[ $branch == (main|master) ]] || return 1
        fi
        REPLY="$line rewrites $branch on the server for everyone. (--force-with-lease is the safer way.)"
        return 0
      fi
      if [[ $sub == reset && ${w[(Ie)--hard]} -gt 0 ]] || [[ $sub == clean && ${(j: :)w} == *' -'[a-zA-Z]#f* ]]; then
        local changes=$(_dotcom_git status --porcelain 2>/dev/null | wc -l)
        (( changes > 0 )) || return 1
        REPLY="$line throws away ${changes// /} uncommitted change(s) for good."
        return 0
      fi
      return 1
      ;;
    chmod|chown)
      [[ ${w[(I)-R]} -gt 0 || ${w[(I)--recursive]} -gt 0 ]] || return 1
      for arg in "${(@)w[2,-1]}"; do
        if [[ ${(Q)arg} == (/|\~|\~/|'$HOME'|"$HOME") ]]; then
          REPLY="$line changes every file under ${(Q)arg}."
          return 0
        fi
      done
      return 1
      ;;
    dd)
      [[ $line == *of=/dev/(disk|sd|nvme|hd|mmcblk)* ]] || return 1
      REPLY="$line writes straight onto a disk, over whatever is on it."
      return 0
      ;;
    mkfs|mkfs.*|newfs*)
      REPLY="$line formats a disk."
      return 0
      ;;
  esac
  return 1
}

# Enter: run the line, unless it's risky and this is the first Enter
_dotcom_guard_accept() {
  emulate -L zsh
  if _dotcom_mod_on guard && [[ -n $BUFFER && $BUFFER != $_dotcom_guard_armed ]] && _dotcom_guard_check "$BUFFER"; then
    _dotcom_guard_armed=$BUFFER
    local why=$REPLY
    zle -M "⚠ ARE YOU SURE? This is like hitting Reply All.
  ${why}
  Press Enter again to run it anyway, or change the line."
    return 0
  fi
  _dotcom_guard_armed=''
  local map=$KEYMAP
  if (( $+functions[_dotcom_keymap] )); then _dotcom_keymap; map=$REPLY; fi
  [[ $map == main ]] && map=emacs
  zle ${_dotcom_guard_next[$map]:-${_dotcom_guard_next[emacs]:-.accept-line}}
}
zle -N _dotcom_guard_accept

_dotcom_guard_bind() {
  # remember what Enter did in each keymap, so we hand over to it
  # (other plugins wrap accept-line)
  # Recorded once: after `dotcom reload`, Enter is already ours, and what
  # it did before (your own widget, say) must not be forgotten.
  typeset -gA _dotcom_guard_next
  local map key before
  for map in emacs viins vicmd; do
    if [[ -z ${_dotcom_guard_next[$map]} ]]; then
      before=$(bindkey -M $map '^M' 2>/dev/null)
      before=${before##* }
      [[ $before == _dotcom_guard_accept || -z $before || $before == undefined-key ]] && before=accept-line
      _dotcom_guard_next[$map]=$before
    fi
    for key in '^M' '^J'; do
      bindkey -M $map $key _dotcom_guard_accept
    done
  done
  # zsh-autosuggestions: clear the suggestion when Enter goes through us.
  # Only added to its list once that list exists: zsh-autosuggestions
  # fills in its defaults only if nobody created the list first.
  if (( ${+ZSH_AUTOSUGGEST_CLEAR_WIDGETS} )); then
    _dotcom_guard_autosuggest
  else
    autoload -Uz add-zsh-hook
    add-zsh-hook precmd _dotcom_guard_autosuggest
  fi
}
_dotcom_guard_autosuggest() {
  (( ${+ZSH_AUTOSUGGEST_CLEAR_WIDGETS} )) || return 0
  add-zsh-hook -d precmd _dotcom_guard_autosuggest 2>/dev/null
  (( ${ZSH_AUTOSUGGEST_CLEAR_WIDGETS[(Ie)_dotcom_guard_accept]} )) || ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(_dotcom_guard_accept)
}
_dotcom_guard_bind
