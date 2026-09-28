#!/usr/bin/env bats
#
# I testi che finiscono in iTerm2 (nomi, percorsi) passano a osascript come
# argomenti, mai incollati nel sorgente AppleScript: un nome con le virgolette
# non deve poter rompere lo script, né iniettarci istruzioni.

load 'helpers/setup'

setup() {
  setup_office_test
  use_manifest_with_quotes
  stub_osascript
}
teardown() { teardown_office_test; }

@test "msg passa il nome del destinatario come argomento, non nel sorgente" {
  run "$OFFICE_ROOT/agents/msg.sh" stefano marwen "Fix pronto"
  assert_success
  run grep -c "Implacabile" "$OFFICE_TEST_DIR/osascript.script"
  assert_output "0"
  run grep -c "Implacabile" "$OFFICE_TEST_DIR/osascript.args"
  refute_output "0"
}

@test "ack passa il nome del mittente come argomento, non nel sorgente" {
  OFFICE_NO_ITERM=1 "$OFFICE_ROOT/agents/msg.sh" marwen stefano "Bug aperto"
  MSG_ID=$(ls "$OFFICE_SHARED_DIR/inbox/stefano/" | sed 's/\.md$//')
  run "$OFFICE_ROOT/agents/ack.sh" "$MSG_ID" stefano
  assert_success
  run grep -c "Implacabile" "$OFFICE_TEST_DIR/osascript.script"
  assert_output "0"
  run grep -c "Implacabile" "$OFFICE_TEST_DIR/osascript.args"
  refute_output "0"
}

@test "iterm passa nome e comando come argomenti, non nel sorgente" {
  run "$OFFICE_ROOT/agents/iterm.sh" marwen
  assert_success
  run grep -c "Implacabile" "$OFFICE_TEST_DIR/osascript.script"
  assert_output "0"
  run grep -c "launch.sh" "$OFFICE_TEST_DIR/osascript.script"
  assert_output "0"
  run grep -c "Implacabile" "$OFFICE_TEST_DIR/osascript.args"
  refute_output "0"
}

@test "con un nome tra virgolette il log resta JSON valido" {
  OFFICE_NO_ITERM=1 "$OFFICE_ROOT/agents/msg.sh" marwen stefano "Bug aperto"
  MSG_ID=$(ls "$OFFICE_SHARED_DIR/inbox/stefano/" | sed 's/\.md$//')
  OFFICE_NO_ITERM=1 "$OFFICE_ROOT/agents/ack.sh" "$MSG_ID" stefano
  run python3 - "$OFFICE_SHARED_DIR/MSG-LOG.jsonl" <<'PY'
import json, sys
events = [json.loads(l) for l in open(sys.argv[1])]
print(events[0]["from"])
print(events[1]["original_from"])
PY
  assert_success
  assert_line --index 0 'Marwen "l'"'"'Implacabile"'
  assert_line --index 1 'Marwen "l'"'"'Implacabile"'
}

@test "iterm non apre una seconda finestra per un agente già in esecuzione" {
  pid=$(fake_running_agent stefano)
  run "$OFFICE_ROOT/agents/iterm.sh" stefano
  kill "$pid" 2>/dev/null
  assert_success
  assert_output --partial "già in esecuzione"
  [ ! -f "$OFFICE_TEST_DIR/osascript.script" ]
}
