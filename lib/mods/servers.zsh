# Mod: servers. Which dev servers and databases are running on this
# computer, at a glance:
#
#   serving :3000 :5432          in the prompt
#   dotcom servers              each one: port, program, folder, process
#   dotcom servers stop 3000    stop the one on port 3000
#
# Looks for programs that serve while you develop (node, python, ruby,
# php, java, go, deno, bun, postgres, redis…) listening on a port. The
# check runs in the background every 20 seconds, so the prompt never waits.

_dotcom_mod servers useful off 'your running dev servers in the prompt: serving :3000 :5432'
_dotcom_mod_example servers 'dotcom servers · dotcom servers stop 3000'
_dotcom_mod_cmd servers servers

# in your own cache folder: not /tmp, where another user could plant it
typeset -g _dotcom_servers_cache=${XDG_CACHE_HOME:-$HOME/.cache}/dotcom-os/servers
typeset -gi _dotcom_servers_checked=0

# programs that count as dev servers (lowercase; a trailing * means "starts with")
typeset -ga _dotcom_servers_programs=(
  node 'node*' 'python*' 'ruby*' 'php*' java deno bun go puma uvicorn gunicorn
  hypercorn hugo jekyll caddy nginx httpd 'beam*' dotnet 'next-ser*' vite rails
  flask 'docker*' 'com.docke*' 'postgres*' 'redis*' mysqld mariadbd mongod 'elasticse*'
)
# databases count on their usual ports; anything else only below 15000, so
# build daemons on random high ports (Gradle, Kotlin) stay out of it
typeset -ga _dotcom_servers_db_ports=(3306 5432 6379 9200 27017)

# Lists listening dev servers as "port<TAB>program<TAB>pid" lines.
_dotcom_servers_scan() {
  local -a out=()
  local line port prog pid
  if (( $+commands[lsof] )); then
    local cur_pid='' cur_prog=''
    for line in ${(f)"$(lsof -nP -iTCP -sTCP:LISTEN -a -u $UID -Fpcn 2>/dev/null)"}; do
      case $line in
        p*) cur_pid=${line#p} ;;
        c*) cur_prog=${line#c} ;;
        n*) port=${line##*:}; [[ $port == <-> ]] && out+=("$port"$'\t'"$cur_prog"$'\t'"$cur_pid") ;;
      esac
    done
  elif (( $+commands[ss] )); then
    for line in ${(f)"$(ss -ltnpH 2>/dev/null)"}; do
      [[ $line == *users:* ]] || continue
      port=${${(z)line}[4]##*:}
      prog=${${line#*users:\(\(\"}%%\"*}
      pid=${${line#*pid=}%%,*}
      [[ $port == <-> ]] && out+=("$port"$'\t'"$prog"$'\t'"$pid")
    done
  fi
  local -a dev=() seen=()
  local p
  for line in $out; do
    port=${line%%$'\t'*}
    prog=${${line#*$'\t'}%%$'\t'*}
    (( ${seen[(Ie)$port]} )) && continue
    (( port < 15000 || ${_dotcom_servers_db_ports[(Ie)$port]} )) || continue
    for p in $_dotcom_servers_programs; do
      if [[ ${(L)prog} == ${~p} ]]; then
        dev+=("$line")
        seen+=($port)
        break
      fi
    done
  done
  print -rl -- ${(n)dev}
}

# after a command: refresh the cache in the background if it's old
_dotcom_mod_servers_after() { _dotcom_servers_refresh }
_dotcom_servers_refresh() {
  (( EPOCHSECONDS - _dotcom_servers_checked < 20 )) && return 0
  _dotcom_servers_checked=$EPOCHSECONDS
  [[ -d ${_dotcom_servers_cache:h} ]] || command mkdir -p ${_dotcom_servers_cache:h} 2>/dev/null
  { _dotcom_servers_scan >| $_dotcom_servers_cache.$$ 2>/dev/null && command mv -f $_dotcom_servers_cache.$$ $_dotcom_servers_cache } &!
}

_dotcom_mod_servers_badge() {
  _dotcom_servers_refresh
  [[ -s $_dotcom_servers_cache ]] || return 1
  local -a ports=(${${(f)"$(<$_dotcom_servers_cache)"}%%$'\t'*})
  ports=(${(M)ports:#<->})        # port numbers only
  (( ${#ports} )) || return 1
  local extra=''
  local -a shown=(${ports[1,3]/#/:})
  (( ${#ports} > 3 )) && extra=" +$(( ${#ports} - 3 ))"
  REPLY="serving ${(j: :)shown}${extra}"
}

_dotcom_mod_servers_cmd() {
  local -A c=("${(@kv)_dotcom_color}")
  local -a rows=(${(f)"$(_dotcom_servers_scan)"})
  # refresh the badge while we're at it
  [[ -d ${_dotcom_servers_cache:h} ]] || command mkdir -p ${_dotcom_servers_cache:h} 2>/dev/null
  print -rl -- $rows >| $_dotcom_servers_cache 2>/dev/null
  _dotcom_servers_checked=$EPOCHSECONDS

  if [[ $1 == (stop|kill) ]]; then
    local want=${2#:} row
    if [[ $want != <-> ]]; then
      _dotcom_fail "use: dotcom servers stop <port>"
      return 1
    fi
    for row in $rows; do
      if [[ ${row%%$'\t'*} == $want ]]; then
        local pid=${row##*$'\t'} prog=${${row#*$'\t'}%%$'\t'*}
        if kill $pid 2>/dev/null; then
          _dotcom_ok "stopped $prog on :$want (process $pid). 503 service unavailable."
          _dotcom_servers_checked=0
        else
          _dotcom_fail "couldn't stop process $pid on :$want"
          return 1
        fi
        return
      fi
    done
    _dotcom_fail "404 not found: nothing of yours is serving on :$want"
    return 1
  fi

  print
  print -P -- "  %B%F{${c[dir]}}SERVERS ONLINE%f%b   %F{${c[dim]}}dev servers and databases you're running%f"
  print
  if (( ! ${#rows} )); then
    print -P -- "  %F{${c[dim]}}none. All quiet on the server farm.%f"
    print
    return
  fi
  local row port prog pid dir
  for row in $rows; do
    port=${row%%$'\t'*}
    prog=${${row#*$'\t'}%%$'\t'*}
    pid=${row##*$'\t'}
    dir=''
    if (( $+commands[lsof] )); then
      dir=${${(M)${(f)"$(lsof -a -p $pid -d cwd -Fn 2>/dev/null)"}:#n*}#n}
    elif [[ -r /proc/$pid/cwd ]]; then
      dir=${$(readlink /proc/$pid/cwd 2>/dev/null)}
    fi
    print -P -- "    %F{${c[branch]}}●%f %F{${c[text]}}${(r:7:)${:-:$port}}%f %F{${c[user]}}${(r:12:)prog}%f %F{${c[fg]}}${${dir:+$(_dotcom_short_path $dir)}//\%/%%}%f %F{${c[dim]}}pid $pid%f"
  done
  print
  _dotcom_note "stop one: dotcom servers stop <port>"
}

_dotcom_mod_servers_complete() {
  if (( CURRENT == 3 )); then
    local -a picks=('stop:stop one by its port: stop 3000')
    _describe -t servers 'servers' picks
    _dotcom_menu_only
    compadd -x 'or nothing: what is serving, and from which folder'
  elif [[ $words[3] == (stop|kill) ]]; then
    local -a ports=()
    [[ -r $_dotcom_servers_cache ]] && ports=(${${(f)"$(<$_dotcom_servers_cache)"}%%$'\t'*})
    compadd -X 'ports that are serving' -a ports
  fi
}
