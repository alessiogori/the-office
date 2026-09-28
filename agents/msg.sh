#!/bin/bash
# msg.sh — Invia un messaggio strutturato nel prompt Claude Code di un altro agente
# Uso:     ./agents/msg.sh <mittente> <destinatario> "<messaggio>"
# Esempio: ./agents/msg.sh stefano walter "Ho finito il modulo pagamenti. Rivedi docs/payments.md."

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/team.sh"

SHARED_DIR="${OFFICE_SHARED_DIR:-$SCRIPT_DIR/../shared-context}"
LOG_FILE="$SHARED_DIR/MSG-LOG.jsonl"
INBOX_DIR="$SHARED_DIR/inbox"

FROM=$(echo "$1" | tr '[:upper:]' '[:lower:]')
RECIPIENT=$(echo "$2" | tr '[:upper:]' '[:lower:]')
MESSAGE="$3"

if [[ -z "$FROM" || -z "$RECIPIENT" || -z "$MESSAGE" ]]; then
  echo "Uso: ./agents/msg.sh <mittente> <destinatario> \"<messaggio>\"" >&2
  echo "Agenti: $(team_ids | tr '\n' ' ')" >&2
  exit 1
fi

if [[ "$FROM" == "$RECIPIENT" ]]; then
  echo "Errore: mittente e destinatario sono la stessa persona ('$FROM')." >&2
  exit 1
fi

# ── Valida e risolvi i nomi dal manifest ──────────────────────────────────────
team_validate "$FROM" || exit 1
team_validate "$RECIPIENT" || exit 1

FROM_NAME=$(team_get "$FROM" name)
WINDOW_NAME=$(team_get "$RECIPIENT" name)

# ── Assicura che shared-context/ e inbox/ esistano ───────────────────────────
mkdir -p "$(dirname "$LOG_FILE")"
mkdir -p "$INBOX_DIR/$RECIPIENT"

# ── Genera timestamp e ID univoco ─────────────────────────────────────────────
TIMESTAMP=$(date "+%Y-%m-%dT%H:%M:%S")
# Suffisso progressivo: due invii nello stesso secondo devono restare
# distinguibili, altrimenti il secondo sovrascrive il file inbox del primo.
MSG_BASE="msg-$(date +%Y%m%d-%H%M%S)-${FROM:0:3}${RECIPIENT:0:3}"
MSG_ID="$MSG_BASE"
MSG_N=1
while [ -e "$INBOX_DIR/$RECIPIENT/$MSG_ID.md" ] \
   || { [ -f "$LOG_FILE" ] && grep -qF "\"id\":\"$MSG_ID\"" "$LOG_FILE"; }; do
  MSG_N=$((MSG_N + 1))
  MSG_ID="$MSG_BASE-$MSG_N"
done

# ── Scrivi evento SENT nel log JSONL ──────────────────────────────────────────
# L'intera riga è serializzata da python: anche i nomi, non solo il testo,
# possono contenere virgolette. Separatori compatti: una riga per evento,
# nella forma "chiave":"valore" che i grep sul log si aspettano.
python3 - "$LOG_FILE" "$MSG_ID" "$TIMESTAMP" "$FROM_NAME" "$WINDOW_NAME" "$MESSAGE" <<'PY'
import json, sys
path, msg_id, ts, sender, recipient, text = sys.argv[1:7]
event = {"id": msg_id, "type": "SENT", "ts": ts, "from": sender, "to": recipient, "msg": text}
with open(path, "a") as f:
    f.write(json.dumps(event, ensure_ascii=False, separators=(",", ":")) + "\n")
PY

# ── Scrivi messaggio completo su file inbox ────────────────────────────────────
MSG_FILE="$INBOX_DIR/$RECIPIENT/$MSG_ID.md"

cat > "$MSG_FILE" << MSGFILE
--- MESSAGGIO IN ARRIVO ---
Da:        $FROM_NAME
A:         $WINDOW_NAME
Timestamp: $TIMESTAMP
ID:        $MSG_ID

$MESSAGE

Per rispondere:           ./agents/msg.sh $RECIPIENT $FROM "<tua risposta>"
Per confermare ricezione: ./agents/ack.sh $MSG_ID $RECIPIENT
---------------------------
MSGFILE

# ── Componi notifica singola riga per iTerm2 ──────────────────────────────────
NOTIFY_TEXT="Nuovo messaggio da $FROM_NAME (ID: $MSG_ID) — leggi shared-context/inbox/$RECIPIENT/$MSG_ID.md"

# ── Invia via iTerm2 AppleScript ──────────────────────────────────────────────
# Saltata quando OFFICE_NO_ITERM è impostata o osascript non c'è: il messaggio
# resta su log e inbox, che sono la consegna vera.
if [[ -n "${OFFICE_NO_ITERM:-}" ]] || ! command -v osascript >/dev/null 2>&1; then
  echo "Messaggio registrato per $WINDOW_NAME (consegna iTerm2 saltata)."
  echo "ID:   $MSG_ID"
  echo "File: $MSG_FILE"
  exit 0
fi

# Nome e testo passano come argomenti (argv), non incollati nel sorgente:
# un nome con virgolette non deve poter rompere o alterare lo script.
# Usa return (CR, 0x0D) invece di newline (LF, 0x0A) per triggerare il submit in Claude Code
RESULT=$(osascript - "$WINDOW_NAME" "$NOTIFY_TEXT" << 'EOF'
on run argv
  set windowName to item 1 of argv
  set theNotify to item 2 of argv
  tell application "iTerm2"
    set delivered to false
    repeat with aWindow in windows
      repeat with aTab in tabs of aWindow
        repeat with aSession in sessions of aTab
          set sessionMatched to false
          try
            if name of aSession contains windowName then set sessionMatched to true
          end try
          -- fallback: nome della finestra (es. settato da iterm.sh via AppleScript)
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
              write text theNotify newline NO
              delay 0.15
              write text "" & return newline NO
            end tell
            set delivered to true
            exit repeat
          end if
        end repeat
        if delivered then exit repeat
      end repeat
      if delivered then exit repeat
    end repeat
    if not delivered then
      return "NOT_FOUND"
    end if
    return "OK"
  end tell
end run
EOF
)

if [[ "$RESULT" == "NOT_FOUND" ]]; then
  echo "Errore: finestra '$WINDOW_NAME' non trovata in iTerm2."
  echo "Suggerimento: apri prima la finestra con  ./agents/iterm.sh $RECIPIENT"
  echo ""
  echo "Il messaggio è stato salvato comunque:"
  echo "  File: $MSG_FILE"
  echo "  ID:   $MSG_ID"
  exit 1
fi

echo "Messaggio inviato a $WINDOW_NAME."
echo "ID:  $MSG_ID"
echo "File: shared-context/inbox/$RECIPIENT/$MSG_ID.md"
echo "Log: shared-context/MSG-LOG.jsonl"
