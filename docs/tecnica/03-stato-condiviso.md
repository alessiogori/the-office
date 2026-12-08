# 03 — Stato condiviso (`shared-context/`)

Gli agenti non si parlano: leggono e scrivono file. `shared-context/` è l'equivalente del database.

## Mappa dei file

| File | Scrittore | Formato | In git |
|---|---|---|---|
| `TEAM.json` | `setup.sh`, `hire.sh` | manifest del team ([02](02-catalogo-manifest.md)) | sì |
| `AGENT-STATUS.json` | `setstatus.sh` (anche via hook e `with-status.sh`), `hire.sh` | `id → {status, task, ts}` | no |
| `MSG-LOG.jsonl` | `msg.sh`, `ack.sh` | JSONL append-only, eventi `SENT` / `ACK` | no |
| `inbox/<id>/<msg-id>.md` | `msg.sh` (crea), `ack.sh` (rimuove) | un file markdown per messaggio | no |
| `queues/<id>.json` | `qtask.sh`, `setup.sh`, `hire.sh` | array di task pendenti | no |
| `run/<id>.pid` | `launch.sh` (via `runtime_claim`) | pid della sessione claude | no |
| `THESIS.md`, `ROADMAP.md`, `BRAND-GUIDE.md` | `setup.sh` (segnaposto), poi a mano | markdown letto da tutti gli agenti | sì |

L'esclusione da git dei file runtime è in `.gitignore` (sezione "Runtime data").

## Invarianti

| Regola | Perché | Dove |
|---|---|---|
| `MSG-LOG.jsonl` solo in append | La storia non si riscrive; `SENT` e `ACK` sono eventi separati | `agents/msg.sh:56`, `agents/ack.sh:87` |
| Ogni altra scrittura: temporaneo nella stessa dir + `os.replace` | Gli altri agenti leggono in parallelo: mai un file a metà | `agents/setstatus.sh:56`, `agents/qtask.sh:69`, `agents/lib/runtime.sh:39` |
| Ogni script rispetta `OFFICE_SHARED_DIR` | Isolamento dei test: nessun test scrive nello stato reale | `SHARED_DIR="${OFFICE_SHARED_DIR:-…}"` in ogni script |
| JSON serializzato da `python3`, valori via `argv` | Nomi con virgolette e apici non rompono né JSON né AppleScript | `agents/msg.sh:56`, `tests/applescript.bats` |

## Formati

### `AGENT-STATUS.json`

```json
{ "alessio": { "status": "WORKING", "task": "Strategia Q3", "ts": "2026-05-03T00:01:13" } }
```

Se il file manca, `setstatus.sh` lo inizializza con tutti gli id del manifest in `STANDBY` (`agents/setstatus.sh:42`).

### `MSG-LOG.jsonl`

```json
{"id":"msg-20260816-123853-stemar","type":"SENT","ts":"2026-08-16T12:38:53","from":"Stefano","to":"Marwen","msg":"Fix pronto"}
{"id":"msg-20260816-123853-stemar","type":"ACK","ts":"…","ack_by":"Marwen","original_from":"Stefano","original_to":"Marwen"}
```

Id messaggio: `msg-<AAAAMMGG>-<HHMMSS>-<3 lettere mittente><3 lettere destinatario>`, suffisso `-2`, `-3`… per invii nello stesso secondo (`agents/msg.sh:43`). `from`/`to` sono **nomi** visualizzati, non id.

### `inbox/<id>/<msg-id>.md`

```
--- MESSAGGIO IN ARRIVO ---
Da:        <Nome mittente>
A:         <Nome destinatario>
Timestamp: <ts>
ID:        <msg-id>

<testo>

Per rispondere:           ./agents/msg.sh <dest> <mitt> "<tua risposta>"
Per confermare ricezione: ./agents/ack.sh <msg-id> <dest>
---------------------------
```

### `queues/<id>.json`

```json
[ { "id": "task-20260816-120000", "ts": "2026-08-16T12:00:00", "task": "Rivedere lo schema" } ]
```

Suffisso progressivo per due accodamenti nello stesso secondo (`agents/qtask.sh:58`).

### `run/<id>.pid`

Un pid. Conta solo se il processo è vivo **ed è claude** (`agents/lib/runtime.sh:20`): un pidfile orfano non blocca nulla.

## Documenti di contesto

| File | Contenuto | Generato da |
|---|---|---|
| `THESIS.md` | Cosa crede il progetto | `setup.sh:531` |
| `ROADMAP.md` | Priorità | `setup.sh:557` |
| `BRAND-GUIDE.md` | Voce e tono | `setup.sh:582` |

Nati con segnaposto: su un progetto che ha già una visione non vanno sovrascritti (vedi `INTEGRAZIONE.md` del bundle).

## Sessioni

`docs/sessions/YYYY-MM-DD-session.md` (nei progetti generati e in questo repo): un file al giorno, ogni agente aggiorna solo la propria sezione. La cartella è creata da `setup.sh:529` nei bundle.
