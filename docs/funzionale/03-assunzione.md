# 03 — Assunzione di una persona

## 1. Panoramica

Aggiunge una persona a un team esistente scegliendo un ruolo dal catalogo distribuito nel progetto. Da quel momento tutti gli script la conoscono.

## 2. Attori e permessi

| Attore | Cosa fa |
|---|---|
| Operatore umano | Lancia `hire.sh` |
| Coordinatore | Per prassi decide le assunzioni; il comando non lo verifica |

## 3. Flusso utente

```
./agents/hire.sh                      interattivo (gum): ruolo → nome
./agents/hire.sh <ruolo> "<Nome>"     diretto, senza gum
   ├─ crea agents/<id>/ (IDENTITY, HEARTBEAT, ROLE-BRIEF, log, SOUL se in catalogo)
   ├─ aggiunge la voce a TEAM.json con un colore non ancora usato
   ├─ AGENT-STATUS.json → STANDBY
   └─ inbox/<id>/ e queues/<id>.json
```

## 4. Stati e transizioni

La nuova persona nasce in `STANDBY`.

## 5. Comandi principali

| Comando | Esempio |
|---|---|
| `./agents/hire.sh` | — |
| `./agents/hire.sh <ruolo> "<Nome>"` | `./agents/hire.sh security "Niccolò"` → id `niccolo` |

## 6. Schermate e output

Interattivo: `gum filter` sui ruoli per categoria, `gum input` per il nome. Diretto: messaggi di conferma su stdout.

## 7. Dati

`TEAM.json` (nuova voce), `AGENT-STATUS.json`, `agents/<id>/`, `shared-context/inbox/<id>/`, `shared-context/queues/<id>.json`. Implementazione in [tecnica/06](../tecnica/06-script-agenti.md#hiresh).

## 8. Configurazione

`OFFICE_AGENTS_DIR` cambia dove viene creata la cartella; `OFFICE_CATALOG_FILE` il catalogo usato.

## 9. Notifiche e log

Nessun messaggio agli altri agenti: va comunicato dal coordinatore con `msg.sh`.

## 10. Edge case e regole di business

- Ruolo fuori catalogo, nome vuoto o id già presente → codice 2, nulla viene toccato.
- Un secondo backend con un altro nome è legittimo.
- Se un passo fallisce, i precedenti vengono annullati (`rollback`): mai mezzo agente.
- Nei progetti generati non esiste `catalog/souls/`: l'anima nasce al primo avvio.
- Rimuovere una persona non è previsto.
