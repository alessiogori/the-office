# 07 — Dashboard del team

## 1. Panoramica

Vista d'insieme del team: chi c'è, chi lavora, su cosa, quanti task ha in coda. Snapshot singolo o refresh continuo in una finestra dedicata.

## 2. Attori e permessi

| Attore | Cosa fa |
|---|---|
| Operatore umano / coordinatore | Consulta la dashboard |

Sola lettura: nessuno script di dashboard scrive stato.

## 3. Flusso utente

```
./agents/dashboard.sh                  snapshot
./agents/live-dashboard.sh             refresh ogni 5 s, Ctrl+C per uscire
REFRESH=10 ./agents/live-dashboard.sh  intervallo personalizzato
./agents/live-dashboard.sh --once      un solo disegno a colori
./agents/iterm.sh dashboard            dashboard live in una finestra iTerm2
```

## 4. Stati e transizioni

Mostra `WORKING` / `IDLE` / `STANDBY` ([06](06-stato-code.md)).

## 5. Comandi principali

Vedi flusso.

## 6. Schermate e output

Una riga per persona, nell'ordine del manifest: nome, ruolo, stato, task in coda, task corrente.

## 7. Dati

Legge `TEAM.json`, `AGENT-STATUS.json`, `queues/<id>.json`.

## 8. Configurazione

`REFRESH` (secondi, default 5) per `live-dashboard.sh`.

## 9. Notifiche e log

Nessuna.

## 10. Edge case e regole di business

- Il manifest è la verità: chi compare in `AGENT-STATUS.json` ma non in `TEAM.json` non viene mostrato.
- `AGENT-STATUS.json` assente o corrotto → tutti mostrati in `STANDBY`; coda illeggibile → 0 (`agents/dashboard.sh:29-44`).
- Se la dashboard non si aggiorna mentre gli agenti lavorano, gli hook non sono attivi (sessione avviata senza `launch.sh` / `iterm.sh`).
