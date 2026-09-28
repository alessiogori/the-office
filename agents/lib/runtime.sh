#!/usr/bin/env bash
# runtime.sh — quali agenti hanno una sessione Claude Code aperta.
# Sourceata da launch.sh e iterm.sh, per non avviare due volte la stessa persona.
#
# launch.sh registra il proprio pid in shared-context/run/<id>.pid e poi fa
# exec di claude, quindi il pid registrato è quello della sessione. Un pidfile
# conta solo se quel processo è vivo ed è davvero claude: un pidfile rimasto da
# una sessione chiusa, o un pid riusato dal sistema, non blocca nulla.
#
# Il controllo è sul processo, non sul titolo della finestra iTerm2: il titolo
# lo cambia la shell, il processo no.

RUNTIME_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"

runtime_dir() {
  echo "${OFFICE_SHARED_DIR:-$RUNTIME_LIB_DIR/../../shared-context}/run"
}

# Stampa il pid della sessione aperta di <id>. Fallisce se non ce n'è una.
runtime_pid() {
  local file pid
  file="$(runtime_dir)/$1.pid"
  [ -f "$file" ] || return 1
  pid="$(cat "$file" 2>/dev/null)"
  case "$pid" in
    ''|*[!0-9]*) return 1 ;;
  esac
  kill -0 "$pid" 2>/dev/null || return 1
  ps -p "$pid" -o command= 2>/dev/null | grep -q claude || return 1
  echo "$pid"
}

runtime_is_running() {
  runtime_pid "$1" >/dev/null
}

# runtime_claim <id> <pid>: registra <pid> come sessione di <id>.
# Scrittura su temporaneo e rename, come ogni file in shared-context/.
runtime_claim() {
  local dir tmp
  dir="$(runtime_dir)"
  mkdir -p "$dir"
  tmp="$(mktemp "$dir/.$1.pid.XXXXXX")"
  echo "$2" > "$tmp"
  mv -f "$tmp" "$dir/$1.pid"
}
