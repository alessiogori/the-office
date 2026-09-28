#!/bin/bash
# ack.sh — Conferma la ricezione di un messaggio inter-agente
# Uso:     ./agents/ack.sh <msg-id> <agente-corrente>
# Esempio: ./agents/ack.sh msg-20260412-153042-stemar marwen

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/team.sh"

SHARED_DIR="${OFFICE_SHARED_DIR:-$SCRIPT_DIR/../shared-context}"
LOG_FILE="$SHARED_DIR/MSG-LOG.jsonl"
INBOX_DIR="$SHARED_DIR/inbox"

MSG_ID="$1"
ACK_BY_RAW=$(echo "${2:-}" | tr '[:upper:]' '[:lower:]')

if [[ -z "$MSG_ID" || -z "$ACK_BY_RAW" ]]; then
  echo "Uso: ./agents/ack.sh <msg-id> <agente-corrente>" >&2
  echo "Agenti: $(team_ids | tr '\n' ' ')" >&2
  exit 1
fi

team_validate "$ACK_BY_RAW" || exit 1

if [[ ! -f "$LOG_FILE" ]]; then
  echo "Errore: $LOG_FILE non trovato." >&2
  exit 1
fi

# ── Cerca il messaggio nel log ────────────────────────────────────────────────
# Il log si legge come JSON, evento per evento: l'id si confronta per
# uguaglianza (un id come "msg-.*" non combacia con niente), e i nomi con
# virgolette arrivano interi invece che troncati al primo apice.
# Quattro righe: SENT trovato (1/0), riga dell'ACK esistente, mittente, destinatario.
LOOKUP=$(python3 - "$LOG_FILE" "$MSG_ID" <<'PY'
import json, sys
path, wanted = sys.argv[1], sys.argv[2]
sent, ack_line = None, ""
for line in open(path):
    try:
        e = json.loads(line)
    except ValueError:
        continue
    if e.get("id") != wanted:
        continue
    if e.get("type") == "SENT":
        sent = e
    elif e.get("type") == "ACK":
        ack_line = line.strip()
print("1" if sent else "0")
print(ack_line)
print((sent or {}).get("from", ""))
print((sent or {}).get("to", ""))
PY
)
SENT_FOUND=$(printf '%s\n' "$LOOKUP" | sed -n 1p)
EXISTING_ACK=$(printf '%s\n' "$LOOKUP" | sed -n 2p)
FROM_NAME=$(printf '%s\n' "$LOOKUP" | sed -n 3p)
TO_NAME=$(printf '%s\n' "$LOOKUP" | sed -n 4p)

if [[ "$SENT_FOUND" != "1" ]]; then
  echo "Errore: ID '$MSG_ID' non trovato in MSG-LOG.jsonl (o non è un evento SENT)." >&2
  exit 1
fi

# ── Verifica che non sia già stato ACK'd ──────────────────────────────────────
if [[ -n "$EXISTING_ACK" ]]; then
  echo "Attenzione: il messaggio '$MSG_ID' è già stato confermato."
  echo "$EXISTING_ACK"
  exit 0
fi

# ── Nome visualizzato dell'agente che fa ACK, dal manifest ───────────────────
ACK_BY_NAME=$(team_get "$ACK_BY_RAW" name)

# ── Solo il destinatario può confermare ──────────────────────────────────────
# Un ACK da parte di un terzo lascerebbe il file nell'inbox del vero
# destinatario e gli impedirebbe di confermare a sua volta.
if [ -n "$TO_NAME" ] && [ "$TO_NAME" != "$ACK_BY_NAME" ]; then
  echo "Errore: '$MSG_ID' è indirizzato a $TO_NAME, non a $ACK_BY_NAME." >&2
  echo "Solo il destinatario può confermare un messaggio." >&2
  exit 1
fi

# ── Scrivi evento ACK nel log JSONL ───────────────────────────────────────────
ACK_TIMESTAMP=$(date "+%Y-%m-%dT%H:%M:%S")

python3 - "$LOG_FILE" "$MSG_ID" "$ACK_TIMESTAMP" "$ACK_BY_NAME" "$FROM_NAME" "$TO_NAME" <<'PY'
import json, sys
path, msg_id, ts, ack_by, sender, recipient = sys.argv[1:7]
event = {"id": msg_id, "type": "ACK", "ts": ts, "ack_by": ack_by,
         "original_from": sender, "original_to": recipient}
with open(path, "a") as f:
    f.write(json.dumps(event, ensure_ascii=False, separators=(",", ":")) + "\n")
PY

echo "ACK registrato."
echo "  Messaggio: $MSG_ID"
echo "  Inviato da: $FROM_NAME  →  a: $TO_NAME"
echo "  Confermato da: $ACK_BY_NAME  alle $ACK_TIMESTAMP"
echo "  Log: shared-context/MSG-LOG.jsonl"

# ── Elimina il file inbox (messaggio processato) ──────────────────────────────
INBOX_FILE="$INBOX_DIR/$ACK_BY_RAW/$MSG_ID.md"
if [[ -f "$INBOX_FILE" ]]; then
  rm "$INBOX_FILE"
  echo "  Inbox: shared-context/inbox/$ACK_BY_RAW/$MSG_ID.md rimosso."
fi

# ── Notifica il mittente originale in iTerm2 ─────────────────────────────────
if [[ -n "$FROM_NAME" && -z "${OFFICE_NO_ITERM:-}" ]] && command -v osascript >/dev/null 2>&1; then
  ACK_TEXT="--- ACK RICEVUTO --- ID: $MSG_ID | Confermato da: $ACK_BY_NAME | $ACK_TIMESTAMP ---"
  # Nome e testo passano come argomenti, non incollati nel sorgente AppleScript.
  NOTIFY_RESULT=$(osascript - "$FROM_NAME" "$ACK_TEXT" << 'EOF'
on run argv
  set windowName to item 1 of argv
  set ackText to item 2 of argv
  tell application "iTerm2"
    set notified to false
    repeat with aWindow in windows
      repeat with aTab in tabs of aWindow
        repeat with aSession in sessions of aTab
          set sessionMatched to false
          try
            if name of aSession contains windowName then set sessionMatched to true
          end try
          if not sessionMatched then
            try
              if profile name of aSession contains windowName then set sessionMatched to true
            end try
          end if
          if not sessionMatched then
            try
              if name of aWindow contains windowName then set sessionMatched to true
            end try
          end if
          if sessionMatched then
            tell aSession
              write text ackText newline NO
              delay 0.15
              write text "" & return newline NO
            end tell
            set notified to true
            exit repeat
          end if
        end repeat
        if notified then exit repeat
      end repeat
      if notified then exit repeat
    end repeat
    if not notified then
      return "NOT_FOUND"
    end if
    return "OK"
  end tell
end run
EOF
)

  if [[ "$NOTIFY_RESULT" == "NOT_FOUND" ]]; then
    echo "Avviso: finestra '$FROM_NAME' non trovata in iTerm2 — ACK non consegnato in real-time."
    # Il log conserva il nome, non l'id: "Niccolò" ha id "niccolo".
    FROM_ID=""
    for candidate in $(team_ids); do
      if [ "$(team_get "$candidate" name)" = "$FROM_NAME" ]; then
        FROM_ID="$candidate"
        break
      fi
    done
    echo "Suggerimento: apri la finestra con  ./agents/iterm.sh ${FROM_ID:-<id-mittente>}"
  fi
fi
