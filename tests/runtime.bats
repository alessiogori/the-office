#!/usr/bin/env bats
#
# agents/lib/runtime.sh: sapere se un agente ha già una sessione aperta.

load 'helpers/setup'

setup() {
  setup_office_test
  use_manifest team-valid.json
  source "$OFFICE_ROOT/agents/lib/runtime.sh"
}

teardown() {
  for f in "$OFFICE_SHARED_DIR"/run/*.pid; do
    [ -f "$f" ] && kill "$(cat "$f")" 2>/dev/null
  done
  teardown_office_test
}

@test "senza pidfile l'agente non è in esecuzione" {
  run runtime_is_running stefano
  assert_failure
}

@test "con un pidfile di una sessione claude viva l'agente è in esecuzione" {
  fake_running_agent stefano
  run runtime_is_running stefano
  assert_success
}

@test "un pidfile di un processo terminato non conta" {
  mkdir -p "$OFFICE_SHARED_DIR/run"
  sh -c 'exit 0' & wait $!
  echo "$!" > "$OFFICE_SHARED_DIR/run/stefano.pid"
  run runtime_is_running stefano
  assert_failure
}

@test "un pid riusato da un processo che non è claude non conta" {
  mkdir -p "$OFFICE_SHARED_DIR/run"
  sleep 30 &
  echo "$!" > "$OFFICE_SHARED_DIR/run/stefano.pid"
  run runtime_is_running stefano
  kill %1 2>/dev/null
  assert_failure
}

@test "un pidfile corrotto non conta" {
  mkdir -p "$OFFICE_SHARED_DIR/run"
  echo "non-un-pid" > "$OFFICE_SHARED_DIR/run/stefano.pid"
  run runtime_is_running stefano
  assert_failure
}

@test "runtime_claim registra il pid indicato" {
  runtime_claim stefano 4242
  run cat "$OFFICE_SHARED_DIR/run/stefano.pid"
  assert_output "4242"
}
