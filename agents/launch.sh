#!/usr/bin/env bash
# The Office — Launch agent
# Uso: ./agents/launch.sh [--dry-run] <agente>
# Esempio: ./agents/launch.sh stefano
#
# Gli agenti girano su Sonnet. OFFICE_MODEL=<modello> lo sostituisce.
# Un agente con una sessione già aperta non viene avviato una seconda volta.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/team.sh"
source "$SCRIPT_DIR/lib/runtime.sh"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
MODEL="${OFFICE_MODEL:-sonnet}"

DRY_RUN=""
if [ "${1:-}" = "--dry-run" ]; then
  DRY_RUN=1
  shift
fi

AGENT=$(echo "${1:-}" | tr '[:upper:]' '[:lower:]')

if [ -z "$AGENT" ]; then
  echo "Agenti disponibili:"
  team_ids | while read -r id; do
    printf "  %-12s (%s)\n" "$id" "$(team_get "$id" label)"
  done
  echo ""
  echo "Uso: ./agents/launch.sh <agente>"
  exit 0
fi

team_validate "$AGENT" || exit 1

NAME=$(team_get "$AGENT" name)
LABEL=$(team_get "$AGENT" label)
FOLDER=$(team_get "$AGENT" folder)

WAIT_MSG="Poi rispondi con un unico messaggio di ready (es: '$NAME pronto. In attesa del via.') e NON fare nient'altro: nessuna analisi, nessun file aggiuntivo, nessuna proposta. Aspetta il primo comando esplicito."

SOUL_MSG="Se $FOLDER/SOUL.md non esiste, scrivilo prima seguendo agents/_authoring/SOUL-AUTHORING.md e $FOLDER/ROLE-BRIEF.md, poi dichiara che l'hai appena forgiato."

PROMPT="Sei $NAME, $LABEL. Leggi $FOLDER/SOUL.md e $FOLDER/IDENTITY.md. $SOUL_MSG $WAIT_MSG"

if [ -n "$DRY_RUN" ]; then
  echo "$PROMPT"
  exit 0
fi

if RUNNING_PID=$(runtime_pid "$AGENT"); then
  echo "Errore: $NAME è già in esecuzione (pid $RUNNING_PID). Usa la sua finestra." >&2
  exit 1
fi

cd "$PROJECT_DIR" || exit 1
# exec: il pid registrato diventa quello della sessione claude.
# OFFICE_AGENT fa lavorare gli hook di stato in agents/claude-hooks/.
runtime_claim "$AGENT" "$$"
export OFFICE_AGENT="$AGENT"
exec claude --model "$MODEL" "$PROMPT"
