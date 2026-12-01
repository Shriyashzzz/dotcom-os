# Mod: privacy. Keeps commands with passwords and API keys out of your
# history (and out of the recap and eta logs):
#
#   🔒 kept out of history: that line looks like it has a key or password in it
#
# It looks for well-known token shapes (GitHub, OpenAI, Anthropic, AWS,
# Slack, GitLab, Google, Stripe), private keys, and password=, token=,
# secret= or api_key= with a value. The command still runs; it just isn't
# written down.

_dotcom_mod privacy safety on 'keeps commands with API keys and passwords out of your history'
_dotcom_mod_example privacy 'nothing to type: it just works'

# Does this line hold a key or password?
_dotcom_private_line() {
  local line=$1
  [[ $line =~ '(ghp_|gho_|ghu_|ghs_|github_pat_)[A-Za-z0-9_]{20,}' ]] && return 0
  # sk- at the start of a word, so task-build-production-bundle isn't a key
  [[ $line =~ '(^|[^[:alnum:]_-])sk-(ant-|proj-)?[A-Za-z0-9_-]{20,}' ]] && return 0
  [[ $line =~ '(AKIA|ASIA)[0-9A-Z]{16}' ]] && return 0
  [[ $line =~ 'xox[abprs]-[A-Za-z0-9-]{10,}' ]] && return 0
  [[ $line =~ 'glpat-[A-Za-z0-9_-]{20,}' ]] && return 0
  [[ $line =~ 'AIza[0-9A-Za-z_-]{35}' ]] && return 0
  [[ $line =~ '(sk|rk)_live_[0-9A-Za-z]{20,}' ]] && return 0
  [[ $line =~ 'PRIVATE KEY' ]] && return 0
  [[ ${(L)line} =~ '(password|passwd|token|secret|api_?key|apikey)=[^[:space:]$]{6,}' ]] && return 0
  [[ ${(L)line} =~ 'bearer [a-z0-9._~+/-]{20,}' ]] && return 0
  return 1
}

# zsh asks every zshaddhistory hook before saving a line
_dotcom_privacy_history() {
  emulate -L zsh
  _dotcom_mod_on privacy || return 0
  _dotcom_private_line "$1" || return 0
  local -A c=("${(@kv)_dotcom_color}")
  print -P -- "%F{${c[spark]}}🔒 kept out of history:%f %F{${c[dim]}}that line looks like it has a key or password in it%f" >&2
  return 1
}
autoload -Uz add-zsh-hook
add-zsh-hook zshaddhistory _dotcom_privacy_history
