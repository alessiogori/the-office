# 01 — Architettura

## Stack tecnologico

| Layer | Tecnologia |
|---|---|
| Linguaggio | bash, compatibile **3.2** (quella di serie su macOS) |
| Dati | JSON (`catalog/roles.json`, `shared-context/*.json`) e JSONL append-only (`MSG-LOG.jsonl`) |
| Mutazione JSON | `python3` inline (`python3 - <args> <<'PY'`), mai `jq` |
| TUI | [`gum`](https://github.com/charmbracelet/gum), solo nei percorsi interattivi |
| Terminali | iTerm2 + AppleScript (`osascript`), opzionale |
| Agenti | Claude Code (`claude --model sonnet`) |
| Test | bats-core (submodule in `tests/bats/`) + `expect` per il wizard |

Non c'è codice applicativo né build: script bash, dati JSON e markdown.

## Il problema che risolve

Un team di agenti AI ha bisogno di **confini** e di **memoria condivisa**. Il sistema li dà con dei file: gli agenti non si parlano, leggono e scrivono in `shared-context/`, e ognuno ha un `IDENTITY.md` che dice cosa può toccare.

## Pattern architetturali

### 1. Catalogo e manifest

| File | Ruolo | Note |
|---|---|---|
| `catalog/roles.json` | il **possibile**: 36 figure, 7 categorie, 5 di coordinamento | distribuito nei bundle, serve a `hire.sh` |
| `shared-context/TEAM.json` | l'**attuale**: chi c'è in questo progetto | unica sorgente degli id validi |

Nessuno script contiene un elenco di agenti: tutti leggono il manifest. Dettaglio in [02-catalogo-manifest.md](02-catalogo-manifest.md).

### 2. Coordinamento via filesystem

Ogni scambio passa da `shared-context/`. Due invarianti: `MSG-LOG.jsonl` è solo appeso; ogni altro file si scrive su temporaneo + `os.replace`. Vedi [03-stato-condiviso.md](03-stato-condiviso.md).

### 3. Identità dal nome, non dal ruolo

L'`id` è il nome della persona normalizzato (`Niccolò` → `niccolo`, `agents/lib/roster.sh:96`). Così due backend engineer sono due persone distinte, non `backend-1`/`backend-2`.

### 4. Identità generata, anima scritta

`IDENTITY.md` (confini) è derivato meccanicamente dal ruolo; `SOUL.md` (carattere) è scritto a mano o al primo avvio. Vedi [07-anime-identita.md](07-anime-identita.md).

### 5. Forma ad argomenti per ogni percorso interattivo

Ogni comando che usa `gum` ha un equivalente non interattivo (`setup.sh --config`, `hire.sh <ruolo> "<Nome>"`). È ciò che rende il sistema testabile e usabile senza `gum`.

## Layout del repository

```
the-office/
├── setup.sh                 wizard / generatore del bundle (744 righe)
├── agents/
│   ├── *.sh                 10 script operativi (msg, ack, setstatus, qtask, …)
│   ├── lib/                 team.sh, roster.sh, runtime.sh, tui.sh
│   ├── claude-hooks/        pre-tool.sh, stop.sh (stato automatico)
│   ├── _authoring/          SOUL-AUTHORING.md (copia di catalog/)
│   └── <id>/                cartelle persona del team di questo repo
├── catalog/
│   ├── roles.json           36 ruoli
│   ├── souls/               6 anime scritte (ceo, engineer, product, marketing, uiux, tester)
│   ├── templates/           7 template: 6 di log (build-log, backlog, …) + heartbeat
│   └── SOUL-AUTHORING.md    sorgente distribuita nei bundle
├── shared-context/          stato condiviso del team di questo repo
├── tests/                   12 file .bats, 159 test, helper e fixture
├── exports/                 bundle generati da setup.sh (es. exports/maiev/)
├── examples/                PRD, content calendar, build log d'esempio
├── traffic-data/            snapshot JSON d'esempio
├── .claude/commands/        slash command del team di questo repo (non esportati)
└── CLAUDE.md, AGENTS.md, GEMINI.md   stesso sistema descritto per tool diversi
```

## Ciclo di vita di un agente

```
setup.sh / hire.sh
    │
    ├── roster_generate_person          agents/lib/roster.sh:157
    │     ├── IDENTITY.md   generato dai dati del ruolo
    │     ├── HEARTBEAT.md  da template
    │     ├── ROLE-BRIEF.md i dati del ruolo, leggibili
    │     ├── <LOG>.md      se il ruolo ne prevede uno
    │     └── SOUL.md       solo se catalog/souls/<slug>.md esiste
    ├── voce in TEAM.json (id, folder, colore)
    └── inbox/<id>/ e queues/<id>.json
              │
              ▼
       launch.sh <id>                   agents/launch.sh:43
              ├── SOUL.md manca? → l'agente lo scrive dal brief
              ├── run/<id>.pid ← pid della sessione
              ├── export OFFICE_AGENT → hook di stato attivi
              └── exec claude --model sonnet "<prompt>"
```

## Variabili d'ambiente

| Variabile | Effetto | Letta da |
|---|---|---|
| `OFFICE_SHARED_DIR` | Sposta `shared-context/`; meccanismo di isolamento dei test | tutti gli script |
| `OFFICE_TEAM_FILE` | Sposta il solo `TEAM.json` | `agents/lib/team.sh:12` |
| `OFFICE_CATALOG_FILE` | Sposta `catalog/roles.json` | `agents/lib/roster.sh:9` |
| `OFFICE_AGENTS_DIR` | Dove `hire.sh` crea la cartella persona | `agents/hire.sh:18` |
| `OFFICE_NO_ITERM` | Salta la consegna AppleScript | `agents/msg.sh:87`, `ack.sh` |
| `OFFICE_ASSUME_NO_GUM` | Simula l'assenza di gum (test del preflight) | `agents/lib/tui.sh:20` |
| `OFFICE_AGENT` | Attiva gli hook di stato automatico | `agents/claude-hooks/*.sh` |
| `OFFICE_MODEL` | Modello degli agenti (default `sonnet`) | `agents/launch.sh:13` |
| `OFFICE_TUI_TESTS` | Abilita i test interattivi del wizard | `tests/tui-interactive.bats` |
| `REFRESH` | Intervallo di `live-dashboard.sh` (default 5 s) | `agents/live-dashboard.sh:18` |

## Vincoli di compatibilità

| Vincolo | Conseguenza |
|---|---|
| bash 3.2 | Niente `declare -A`, `${var^^}`, `${var,,}`, `mapfile`. Case con `tr`, liste con `while read` |
| `python3 -` legge il programma da stdin | I dati passano da `argv`, mai via pipe (`agents/setstatus.sh:41`) |
| Nessuna dipendenza nuova | `python3` è già presente su macOS/Linux: preferito a `jq` |

## Gestione degli errori

| Codice | Significato |
|---|---|
| 0 | Tutto bene |
| 1 | Errore d'uso: argomento mancante, id sconosciuto, stato non valido |
| 2 | Progetto/config inutilizzabile: manifest o catalogo mancante o corrotto, config non valida, `gum` assente e rifiutato, rifiuti di `setup.sh`/`hire.sh` |

Messaggi in italiano su stderr; lo stderr di `python3` è soppresso e le config sono validate prima di essere lette: mai un traceback all'utente.

## Punti di estensione

| Voglio… | Dove |
|---|---|
| Aggiungere una figura | `catalog/roles.json` → [funzionale/08](../funzionale/08-estendere-catalogo.md) |
| Dare un'anima fissa a una figura | `catalog/souls/<slug>.md` → [07-anime-identita.md](07-anime-identita.md) |
| Nuovo template di log | `catalog/templates/<nome>.md` |
| Nuovo script operativo | `agents/<nome>.sh` + aggiunta alla lista copiata da `setup.sh:653` + test in `tests/scripts.bats` |
