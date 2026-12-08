# 06 — Stato degli agenti e code di lavoro

## 1. Panoramica

Ogni persona dichiara cosa sta facendo (stato + task) e ha una coda di task pendenti. Le due informazioni alimentano la dashboard e servono al coordinatore per vedere chi è libero e chi è saturo.

## 2. Attori e permessi

| Attore | Cosa fa |
|---|---|
| Agente | Aggiorna il proprio stato; accoda e chiude task |
| Hook Claude Code | Aggiornano lo stato in automatico (sessioni con `OFFICE_AGENT`) |
| Coordinatore | Accoda task agli altri, legge la dashboard |

## 3. Flusso utente

```
./agents/setstatus.sh marco WORKING "Schema catalogo ricambi"
./agents/with-status.sh marco "Suite di integrazione" -- npm test   WORKING → comando → IDLE
./agents/qtask.sh add marco "Rivedere i vincoli"      → task-20260816-120000
./agents/qtask.sh list marco
./agents/qtask.sh done marco task-20260816-120000
./agents/setstatus.sh marco IDLE
```

## 4. Stati e transizioni

| Stato | Significato |
|---|---|
| `WORKING` | Sta lavorando su un task specifico (descrizione obbligatoria) |
| `IDLE` | Disponibile |
| `STANDBY` | Sessione chiusa (stato iniziale di ogni persona) |

```
STANDBY ──avvio──▶ IDLE ◀──▶ WORKING
   ▲                 │
   └──── /wrap-up ───┘
```

Transizioni libere (nessuna whitelist); con gli hook: `PreToolUse` → `WORKING "<nome tool>"`, `Stop` → `IDLE`.

## 5. Comandi principali

| Comando | Effetto |
|---|---|
| `setstatus.sh <id> <WORKING\|IDLE\|STANDBY> ["task"]` | Imposta lo stato |
| `with-status.sh <id> "<task>" -- <cmd…>` | Stato automatico attorno a un comando |
| `qtask.sh add <id> "<descr>"` | Accoda, stampa l'id |
| `qtask.sh list <id>` | Pendenti |
| `qtask.sh done <id> <task-id>` | Chiude |

## 6. Schermate e output

Conferme testuali su stdout; lo stato è visibile in dashboard ([07](07-dashboard.md)).

## 7. Dati

`shared-context/AGENT-STATUS.json` (`id → {status, task, ts}`), `shared-context/queues/<id>.json`. Scritture atomiche.

## 8. Configurazione

Hook in `.claude/settings.json` (bundle) + `OFFICE_AGENT` (esportata da `launch.sh`). Sessione manuale: `OFFICE_AGENT=<id> claude`.

## 9. Notifiche e log

Nessuna notifica; nessuno storico degli stati (solo l'ultimo valore).

## 10. Edge case e regole di business

- `WORKING` senza task → codice 1.
- Stato non valido o id sconosciuto → codice 1.
- `with-status.sh` rimette `IDLE` anche se il comando fallisce o viene interrotto.
- Con gli hook il task mostrato è il nome del tool: meno descrittivo di un `setstatus.sh` manuale, ma sempre aggiornato.
- Un task va in coda quando arriva mentre l'agente lavora su altro.
