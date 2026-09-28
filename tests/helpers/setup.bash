#!/usr/bin/env bash
# Helper caricato da ogni file .bats.

OFFICE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export OFFICE_ROOT

load "$OFFICE_ROOT/tests/bats/bats-support/load.bash"
load "$OFFICE_ROOT/tests/bats/bats-assert/load.bash"

# Crea una shared-context/ isolata per il test corrente e la esporta.
# Ogni test che tocca lo stato DEVE chiamarla nel proprio setup().
setup_office_test() {
  OFFICE_TEST_DIR="$(mktemp -d)"
  mkdir -p "$OFFICE_TEST_DIR/shared-context"
  export OFFICE_SHARED_DIR="$OFFICE_TEST_DIR/shared-context"
}

teardown_office_test() {
  if [ -n "$OFFICE_TEST_DIR" ] && [ -d "$OFFICE_TEST_DIR" ]; then
    rm -rf "$OFFICE_TEST_DIR"
  fi
}

# Installa una fixture di manifest nella shared-context isolata.
use_manifest() {
  cp "$OFFICE_ROOT/tests/fixtures/$1" "$OFFICE_SHARED_DIR/TEAM.json"
}

# Mette nel PATH un osascript finto: salva lo script ricevuto su stdin e gli
# argomenti, e risponde "OK". Serve a verificare cosa verrebbe eseguito in
# iTerm2 senza aprire finestre. Va chiamata dopo setup_office_test.
stub_osascript() {
  mkdir -p "$OFFICE_TEST_DIR/bin"
  cat > "$OFFICE_TEST_DIR/bin/osascript" <<'STUB'
#!/usr/bin/env bash
dir="$(dirname "$0")/.."
cat >> "$dir/osascript.script"
for a in "$@"; do printf '%s\n' "$a"; done >> "$dir/osascript.args"
echo OK
STUB
  chmod +x "$OFFICE_TEST_DIR/bin/osascript"
  export PATH="$OFFICE_TEST_DIR/bin:$PATH"
  unset OFFICE_NO_ITERM
}

# Installa team-valid.json con un nome che contiene virgolette e apici.
use_manifest_with_quotes() {
  python3 - "$OFFICE_ROOT/tests/fixtures/team-valid.json" "$OFFICE_SHARED_DIR/TEAM.json" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
for m in data["team"]:
    if m["id"] == "marwen":
        m["name"] = 'Marwen "l\'Implacabile"'
json.dump(data, open(sys.argv[2], "w"), ensure_ascii=False)
PY
}

# Mette nel PATH un claude finto: registra argomenti, OFFICE_AGENT e il proprio
# pid in $OFFICE_TEST_DIR, poi esce. Serve a verificare come launch.sh avvia
# Claude Code senza aprire una sessione. Va chiamata dopo setup_office_test.
stub_claude() {
  mkdir -p "$OFFICE_TEST_DIR/bin"
  cat > "$OFFICE_TEST_DIR/bin/claude" <<'STUB'
#!/usr/bin/env bash
dir="$(dirname "$0")/.."
printf '%s\n' "$@" > "$dir/claude.args"
printf '%s\n' "${OFFICE_AGENT:-}" > "$dir/claude.agent"
printf '%s\n' "$$" > "$dir/claude.pid"
STUB
  chmod +x "$OFFICE_TEST_DIR/bin/claude"
  export PATH="$OFFICE_TEST_DIR/bin:$PATH"
}

# Avvia in background un processo che si chiama claude e resta vivo, e lo
# registra come sessione dell'agente <id>. Stampa il pid.
fake_running_agent() {
  mkdir -p "$OFFICE_TEST_DIR/bin" "$OFFICE_SHARED_DIR/run"
  printf '#!/usr/bin/env bash\nsleep 30\n' > "$OFFICE_TEST_DIR/bin/claude-running"
  chmod +x "$OFFICE_TEST_DIR/bin/claude-running"
  "$OFFICE_TEST_DIR/bin/claude-running" >/dev/null 2>&1 &
  local pid=$!
  echo "$pid" > "$OFFICE_SHARED_DIR/run/$1.pid"
  echo "$pid"
}
