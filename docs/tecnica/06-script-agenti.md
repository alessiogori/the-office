# 06 — Script operativi (`agents/*.sh`)

Reference tecnica dei 10 script. Gli id vengono sempre da `TEAM.json` (`team_validate`); input normalizzati in minuscolo con `tr`. Uso lato utente nelle schede [funzionali](../funzionale/README.md).

## Riepilogo

| Script | Righe | Sintassi | Scrive |
|---|---|---|---|
| `launch.sh` | 60 | `[--dry-run] [<id>]` | `run/<id>.pid` |
| `iterm.sh` | 148 | `[--dry-run] <id\|all\|dashboard>` | finestre iTerm2 |
| `setstatus.sh` | 68 | `<id> <WORKING\|IDLE\|STANDBY> ["task"]` | `AGENT-STATUS.json` |
| `with-status.sh` | 28 | `<id> "<task>" -- <comando…>` | via `setstatus.sh` |
| `msg.sh` | 157 | `<mittente> <destinatario> "<testo>"` | `MSG-LOG.jsonl`, `inbox/` |
| `ack.sh` | 171 | `<msg-id> <id>` | `MSG-LOG.jsonl`, `inbox/` |
| `qtask.sh` | 120 | `<add\|done\|list> <id> […]` | `queues/<id>.json` |
| `dashboard.sh` | 90 | — | niente (sola lettura) |
| `live-dashboard.sh` | 147 | `[--once]`, `REFRESH=<s>` | niente |
| `hire.sh` | 153 | `[<ruolo> "<Nome>"]` | cartella persona, `TEAM.json`, `AGENT-STATUS.json`, `inbox/`, `queues/` |

## `setstatus.sh`

| Passo | Riga |
|---|---|
| Valida id e stato (`WORKING\|IDLE\|STANDBY`) | `setstatus.sh:24-28` |
| `WORKING` senza task → exit 1 | `setstatus.sh:31` |
| Status file assente → inizializza tutti gli id in `STANDBY` | `setstatus.sh:42` |
| Scrittura atomica `{status, task, ts}` | `setstatus.sh:56` |

## `with-status.sh`

`trap cleanup EXIT INT TERM` (`with-status.sh:25`): `WORKING` prima del comando, `IDLE` sempre dopo, anche su errore o interruzione.

## `msg.sh`

| Passo | Riga |
|---|---|
| Mittente e destinatario obbligatori e validi | `msg.sh:17-30` |
| Id `msg-<data>-<ora>-<mit3><des3>` + suffisso progressivo | `msg.sh:43` |
| Evento `SENT` (append) | `msg.sh:56` |
| File inbox | `msg.sh:65` |
| Consegna AppleScript, saltata con `OFFICE_NO_ITERM` | `msg.sh:87-97` |
| Finestra non trovata → exit 1 (messaggio già salvato) | `msg.sh:151` |

## `ack.sh`

| Passo | Riga |
|---|---|
| Lookup nel log: `SENT` presente, `ACK` già esistente, mittente/destinatario | `ack.sh:33-56` |
| Id non trovato come `SENT` → exit 1 (confronto letterale, non pattern) | `ack.sh:60` |
| Già confermato → avviso, nessun secondo `ACK` | `ack.sh:66` |
| Solo il destinatario può confermare | `ack.sh:76-78` |
| Evento `ACK` (append) | `ack.sh:87` |
| Rimozione del file inbox | `ack.sh:102-105` |
| Notifica al mittente via iTerm2 | `ack.sh:110` |

## `qtask.sh`

| Sottocomando | Riga | Effetto |
|---|---|---|
| `add <id> "<descr>"` | `qtask.sh:43` | Accoda `{id: task-<stamp>[-n], ts, task}`, stampa l'id |
| `done <id> <task-id>` | `qtask.sh:75` | Rimuove il task; id inesistente → exit 1 |
| `list <id>` | `qtask.sh:100` | Elenca i pendenti |

## `dashboard.sh` / `live-dashboard.sh`

Una riga per persona del manifest: nome, ruolo, stato, n. task in coda, task corrente. Chi è in `AGENT-STATUS.json` ma non nel manifest non viene mostrato (`dashboard.sh:25`). `live-dashboard.sh` ridisegna ogni `REFRESH` secondi (default 5, `live-dashboard.sh:18`); `--once` disegna una volta senza gestione del terminale (usato dai test).

## `hire.sh`

```
hire.sh [<ruolo> "<Nome>"]
   ├─ senza argomenti → tui_require_gum + scelta ruolo/nome    hire.sh:29
   ├─ ruolo fuori catalogo / nome vuoto / id esistente → exit 2   hire.sh:37-53
   ├─ trap rollback EXIT                                       hire.sh:85
   ├─ roster_generate_person                                   hire.sh:88
   ├─ voce in TEAM.json (colore: roster_next_color)            hire.sh:95-116
   ├─ AGENT-STATUS.json: STANDBY                               hire.sh:125
   ├─ inbox/<id>/ + queues/<id>.json
   └─ successo → disarma il rollback                           hire.sh:143
```

`rollback` (`hire.sh:62`) rimuove la cartella creata e, se già scritta, la voce del manifest: mai mezzo agente. Rimuovere una persona non è previsto.

## Codici di uscita

| Codice | Significato |
|---|---|
| 0 | OK |
| 1 | Errore d'uso: argomento mancante, id sconosciuto, stato non valido, finestra iTerm2 non trovata |
| 2 | Progetto/config inutilizzabile: manifest o catalogo assente/corrotto, `gum` rifiutato, rifiuti di `setup.sh`/`hire.sh` |
