# Mod: fav. Favorites for folders, like a 1999 browser's Favorites menu:
#
#   dotcom fav add [name]    add this folder (named after it, or as you say)
#   dotcom fav               the list
#   dotcom fav <n|name>      go there
#   dotcom fav rm <n|name>   remove one
#
# Kept in ~/.config/dotcom-os/favorites as "name<TAB>path" lines.

_dotcom_mod fav useful on 'favorites for folders: save one, jump back by number or name'
_dotcom_mod_example fav 'dotcom fav add · dotcom fav · dotcom fav <name>'
_dotcom_mod_cmd fav fav

typeset -g _dotcom_fav_file=$_dotcom_mod_dir/favorites

# the favorites, in $reply as name path name path …
_dotcom_fav_read() {
  reply=()
  [[ -r $_dotcom_fav_file ]] || return 0
  local name dir
  while IFS=$'\t' read -r name dir; do
    [[ -n $name && -n $dir ]] && reply+=("$name" "$dir")
  done < $_dotcom_fav_file
}

_dotcom_fav_write() {
  [[ -d ${_dotcom_fav_file:h} ]] || command mkdir -p ${_dotcom_fav_file:h} 2>/dev/null
  local -a pairs=("$@") lines=()
  local -i i
  for (( i = 1; i < ${#pairs}; i += 2 )); do
    lines+=("${pairs[i]}"$'\t'"${pairs[i+1]}")
  done
  if (( ${#lines} )); then
    print -rl -- $lines >| $_dotcom_fav_file
  else
    command rm -f $_dotcom_fav_file
  fi
}

# finds a favorite by number or name: its index (1-based pair) in $REPLY
_dotcom_fav_find() {
  local want=$1
  local -a favs=("${reply[@]}")
  local -i i n=0
  for (( i = 1; i < ${#favs}; i += 2 )); do
    n+=1
    if [[ $want == $n || $want == ${favs[i]} ]]; then
      REPLY=$i
      return 0
    fi
  done
  return 1
}

_dotcom_mod_fav_cmd() {
  local -A c=("${(@kv)_dotcom_color}")
  _dotcom_fav_read
  local -a favs=("${reply[@]}")
  local -i i n

  case $1 in
    '')
      if (( ! ${#favs} )); then
        _dotcom_note "no favorites yet. Add this folder: dotcom fav add"
        return
      fi
      print
      print -P -- "  %B%F{${c[dir]}}FAVORITES%f%b   %F{${c[dim]}}dotcom fav <number or name> to go there%f"
      print
      n=0
      for (( i = 1; i < ${#favs}; i += 2 )); do
        n+=1
        local mark=' '
        [[ ${favs[i+1]} == $PWD ]] && mark='➜'
        print -P -- "  %F{${c[arrow]}}${mark}%f %F{${c[text]}}${(l:2:)n}%f  %F{${c[user]}}${(r:16:)${favs[i]//\%/%%}}%f %F{${c[fg]}}${$(_dotcom_short_path ${favs[i+1]})//\%/%%}%f"
      done
      print
      ;;
    add|+)
      local name=${2:-${PWD:t}}
      [[ $PWD == / ]] && name=${2:-root}
      name=${name//[[:space:]]/-}
      for (( i = 1; i < ${#favs}; i += 2 )); do
        if [[ ${favs[i]} == $name ]]; then
          favs[i+1]=$PWD
          _dotcom_fav_write "${favs[@]}"
          _dotcom_ok "updated $name → $(_dotcom_short_path $PWD)"
          return
        fi
      done
      favs+=("$name" "$PWD")
      _dotcom_fav_write "${favs[@]}"
      _dotcom_ok "added to favorites as $name (#$(( ${#favs} / 2 )))"
      ;;
    rm|remove|delete)
      reply=("${favs[@]}")
      if [[ -z $2 ]] || ! _dotcom_fav_find "$2"; then
        _dotcom_fail "no favorite called ${2:-…}   (see them: dotcom fav)"
        return 1
      fi
      local gone=${favs[REPLY]}
      favs[REPLY,REPLY+1]=()
      _dotcom_fav_write "${favs[@]}"
      _dotcom_ok "removed $gone"
      ;;
    *)
      reply=("${favs[@]}")
      if ! _dotcom_fav_find "$1"; then
        _dotcom_fail "404 not found: no favorite called $1   (see them: dotcom fav)"
        return 1
      fi
      local dir=${favs[REPLY+1]}
      if [[ ! -d $dir ]]; then
        _dotcom_fail "404 not found: $(_dotcom_short_path $dir) isn't there anymore (dotcom fav rm ${favs[REPLY]})"
        return 1
      fi
      cd -- $dir
      ;;
  esac
}

_dotcom_mod_fav_complete() {
  _dotcom_fav_read
  local -a picks=()
  local -i i
  for (( i = 1; i < ${#reply}; i += 2 )); do
    picks+=("${reply[i]//:/\\:}:go to ${${$(_dotcom_short_path ${reply[i+1]})}//:/\\:}")
  done
  if (( CURRENT == 3 )); then
    picks+=('add:save this folder (add work: give it a name)' 'rm:forget a favorite')
    _describe -t favorites 'favorites' picks
  elif [[ $words[3] == (rm|remove|delete) ]]; then
    picks=(${picks:#(add|rm):*})
    _describe -t favorites 'favorite to forget' picks
  elif [[ $words[3] == add ]]; then
    compadd -x 'a short name for this folder, like: work'
  fi
}
