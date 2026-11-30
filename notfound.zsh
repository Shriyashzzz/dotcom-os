# "404: page not found" for mistyped commands, with a suggestion:
#
#   ➜ gti status
#   ✖ 404 page gti not found
#     did you mean git status ?
#
# DOTCOM_NOT_FOUND=off leaves command-not-found alone.

[[ ${DOTCOM_NOT_FOUND:-on} == off ]] && return 0

# Another tool (like Homebrew's command-not-found) already handles this;
# don't step on it.
if (( $+functions[command_not_found_handler] )) && [[ -z $_dotcom_owns_not_found ]]; then
  return 0
fi
typeset -g _dotcom_owns_not_found=1

command_not_found_handler() {
  emulate -L zsh
  setopt no_prompt_subst
  local typo=$1
  local -A c=("${(@kv)_dotcom_color}")

  if [[ ${DOTCOM_NOT_FOUND:-on} == off ]]; then
    print -r -- "zsh: command not found: $typo" >&2
    return 127
  fi

  local template=${_dotcom_fl[typo]}
  [[ -n $template ]] || template='✖ 404 page {cmd} not found'
  _dotcom_fill "$template" cmd "%B${typo//\%/%%}%b%F{${c[error]}}"
  print -P -- "%F{${c[error]}}${REPLY}%f" >&2

  _dotcom_guess_command $typo
  if [[ -n $REPLY ]]; then
    local fixed="$REPLY${2:+ ${argv[2,-1]}}"
    print -P -- "  %F{${c[dim]}}did you mean%f %B%F{${c[user]}}${fixed//\%/%%}%f%b %F{${c[dim]}}?%f" >&2
  fi
  return 127
}

# Finds the command closest to a typo, in $REPLY (empty if nothing is close).
# Letters in the wrong order (gti → git) win first, then the fewest edits.
_dotcom_guess_command() {
  emulate -L zsh
  setopt no_prompt_subst
  local typo=$1 cand best='' sorted_typo
  local -i n=${#typo} best_score=99 score
  REPLY=''
  (( n >= 2 )) || return

  sorted_typo=${(j::)${(os::)typo}}

  local -a pool=(${(k)commands} ${(k)aliases} ${(k)functions} ${(k)builtins})
  for cand in ${(u)pool}; do
    (( ${#cand} >= n - 1 && ${#cand} <= n + 1 )) || continue
    [[ $cand == _* || $cand == $typo ]] && continue
    # cheap filter: must start with one of the typo's first two letters
    [[ ${cand[1]} == ${typo[1]} || ${cand[1]} == ${typo[2]} ]] || continue

    if [[ ${(j::)${(os::)cand}} == $sorted_typo ]]; then
      score=0                       # same letters, different order
    else
      _dotcom_distance $typo $cand
      score=$REPLY
    fi
    if (( score < best_score )); then
      best_score=$score
      best=$cand
    fi
  done

  # more than two edits away isn't a typo anymore
  (( best_score <= 2 )) && REPLY=$best || REPLY=''
}

# Edit distance between two words (Damerau-Levenshtein, adjacent swaps
# count as one edit), in $REPLY.
_dotcom_distance() {
  emulate -L zsh
  setopt no_prompt_subst
  local a=$1 b=$2
  local -i la=${#1} lb=${#2} w=$(( ${#2} + 1 )) i j cost best t
  local -a d

  for (( i = 0; i <= la; i++ )); do d[i*w+1]=$i; done
  for (( j = 0; j <= lb; j++ )); do d[j+1]=$j; done

  for (( i = 1; i <= la; i++ )); do
    for (( j = 1; j <= lb; j++ )); do
      [[ ${a[i]} == ${b[j]} ]] && cost=0 || cost=1
      best=$(( d[(i-1)*w+j+1] + 1 ))                           # delete
      t=$(( d[i*w+j] + 1 ));          (( t < best )) && best=t  # insert
      t=$(( d[(i-1)*w+j] + cost ));   (( t < best )) && best=t  # change
      if (( i > 1 && j > 1 )) && [[ ${a[i]} == ${b[j-1]} && ${a[i-1]} == ${b[j]} ]]; then
        t=$(( d[(i-2)*w+j-1] + 1 ));  (( t < best )) && best=t  # swap
      fi
      d[i*w+j+1]=$best
    done
  done
  REPLY=${d[la*w+lb+1]}
}
