# Architettura

Come è fatto il sistema, e perché è fatto così. Leggilo se devi modificarlo, non solo usarlo.

## Il problema che risolve

Un team di agenti AI ha bisogno di due cose che di solito mancano: **confini** e **memoria condivisa**. Senza confini ogni agente fa tutto, e la separazione dei ruoli diventa teatro. Senza memoria condivisa ogni sessione riparte da zero.

Il sistema risolve entrambi con dei file. Gli agenti non si parlano: leggono e scrivono in `shared-context/`, e ognuno ha un `IDENTITY.md` che dice cosa può toccare.

## Catalogo e manifest

La distinzione portante.

**`catalog/roles.json` — il possibile.** 36 figure con missione, `can`, `cannot`, `collaborates`, log di ruolo e `tension`. Non descrive nessun team in particolare: descrive cosa un team può contenere. Viene distribuito ai progetti generati, perché `hire.sh` deve avere da cosa scegliere.

**`shared-context/TEAM.json` — l'attuale.** Chi c'è davvero in questo progetto:

```json
{
  "version": 1,
  "team": [
    { "id": "marco", "name": "Marco", "role": "backend",
      "label": "Backend Engineer", "folder": "agents/marco",
      "log": "BUILD-LOG.md", "color": "#4a90e2", "coordinator": false }
  ]
}
```

`id` è la chiave usata ovunque: `AGENT-STATUS.json`, `inbox/<id>/`, `queues/<id>.json`, ogni comando. È il nome della persona normalizzato — minuscolo, senza accenti né spazi.

**Perché l'identità viene dal nome e non dal ruolo.** Se l'id fosse lo slug del ruolo, due backend engineer nello stesso team sarebbero impossibili, o diventerebbero `backend-1` e `backend-2`. Un messaggio come `./agents/msg.sh backend-1 qa-2 "..."` perde esattamente l'effetto squadra che è il senso del progetto.

## Le librerie

Divise per **frequenza d'uso**, non per argomento.

### `agents/lib/team.sh` — chi c'è

La carica ogni script, a ogni comando. Deve restare piccola e senza dipendenze.

| Funzione | Cosa fa |
|----------|---------|
| `team_manifest_path` | Percorso del manifest, rispettando `OFFICE_TEAM_FILE` e `OFFICE_SHARED_DIR` |
| `team_require_manifest` | Esce con codice 2 e messaggio leggibile se manca o è corrotto |
| `team_ids` | Un id per riga, nell'ordine del manifest |
| `team_validate <id>` | 0 o 1; in errore stampa gli id validi |
| `team_get <id> <campo>` | `name`, `role`, `label`, `folder`, `log`, `color`, `coordinator` |
| `team_coordinators` | Gli id con `coordinator: true` |

### `agents/lib/roster.sh` — chi potrebbe esserci

La caricano solo `setup.sh` e `hire.sh`. Conosce il catalogo e sa costruire una cartella persona.

| Funzione | Cosa fa |
|----------|---------|
| `roster_slugs` | Tutti gli slug del catalogo |
| `roster_coordinator_slugs` | Solo i ruoli di coordinamento |
| `roster_role_get <slug> <campo>` | Un campo del ruolo; le liste una voce per riga |
| `roster_choices` | Righe `Categoria · Label<TAB>slug` per `gum filter` |
| `roster_id_from_name <nome>` | Id di una persona: `Niccolò` → `niccolo` |
| `roster_slugify <testo>` | Come sopra ma conserva i trattini: `acme-shop` resta tale |
| `roster_next_color <team.json>` | Un colore non ancora usato dal team |
| `roster_generate_person <slug> <nome> <id> <dir>` | Crea la cartella persona con tutti i suoi file, in un solo processo python |

### `agents/lib/runtime.sh` — chi è già in esecuzione

La caricano `launch.sh` e `iterm.sh`, per non avviare due volte la stessa persona.

| Funzione | Cosa fa |
|----------|---------|
| `runtime_pid <id>` | Il pid della sessione aperta; fallisce se non ce n'è una |
| `runtime_is_running <id>` | 0 se l'agente ha una sessione claude viva |
| `runtime_claim <id> <pid>` | Registra il pid in `run/<id>.pid`, via temporaneo e rename |

`launch.sh` registra il proprio pid e poi fa `exec claude`, quindi il pid registrato è quello della sessione. Un pidfile conta solo se il processo è vivo **ed è claude**: un pidfile rimasto da una sessione chiusa, o un pid riusato dal sistema, non blocca nulla. Il controllo guarda il processo e non il titolo della finestra iTerm2, perché il titolo lo può cambiare la shell.

### `agents/lib/tui.sh` — le schermate

Solo i percorsi interattivi. **Ogni comando ha una forma ad argomenti che non la usa**: è ciò che rende il sistema testabile senza pilotare una TUI, e utilizzabile su una macchina senza `gum`.

## Coordinamento via filesystem

| File | Chi scrive | Formato |
|------|-----------|---------|
| `TEAM.json` | `setup.sh`, `hire.sh` | il team |
| `AGENT-STATUS.json` | `setstatus.sh` | `id → {status, task, ts}` |
| `MSG-LOG.jsonl` | `msg.sh`, `ack.sh` | append-only, eventi `SENT` e `ACK` |
| `inbox/<id>/` | `msg.sh` | un file markdown per messaggio |
| `queues/<id>.json` | `qtask.sh` | array di task pendenti |
| `run/<id>.pid` | `launch.sh` | pid della sessione aperta, fuori da git |

### Due invarianti

**`MSG-LOG.jsonl` non viene mai riscritto.** `SENT` e `ACK` sono eventi separati sulla stessa timeline, e la storia non si modifica. Puoi interrogarlo con `grep` o `jq` sapendo che nessuna riga è mai cambiata.

**Ogni altra scrittura è atomica.** File temporaneo nella stessa directory, poi `os.replace`. Gli altri agenti stanno leggendo mentre tu scrivi: un `TEAM.json` letto a metà romperebbe ogni script simultaneamente. `os.replace` sullo stesso filesystem è atomico, quindi un lettore vede la versione vecchia o quella nuova, mai una via di mezzo.

### Perché `python3` e non `jq`

`jq` è lo strumento giusto per il lavoro, ma è una dipendenza in più da installare. `python3` c'è già su ogni macOS e ogni Linux moderno, e gli script lo usavano comunque per l'escaping JSON dei messaggi. Una dipendenza implicita già pagata batte una esplicita nuova.

Un dettaglio che costa un'ora se non lo sai: `python3 -` legge **il programma** da stdin, quindi non puoi anche passargli dati via pipe. I dati passano da `argv`.

## Il ciclo di vita di un agente

```
setup.sh / hire.sh
    │
    ├── roster_generate_person
    │     ├── IDENTITY.md      generato dai dati del ruolo
    │     ├── HEARTBEAT.md     da template
    │     ├── ROLE-BRIEF.md    i dati del ruolo, leggibili
    │     ├── <LOG>.md         se il ruolo ne prevede uno
    │     └── SOUL.md          solo se il catalogo ne ha una scritta
    │
    ├── voce in TEAM.json      con id, folder, colore
    └── inbox/ e queues/
              │
              ▼
       launch.sh <id>
              │
              ├── SOUL.md manca? → viene scritto ora, dal brief
              │                     e dal contesto del progetto
              └── l'agente legge, si ferma, aspetta un ordine
```

**Perché `IDENTITY.md` è generato e `SOUL.md` no.** L'identità definisce i confini di accesso: deve essere prevedibile, uguale a parità di ruolo, e verificabile. Se fosse scritta a mano ogni copia divergerebbe. L'anima descrive come pensa un agente: se fosse generata da un template, tutti gli agenti suonerebbero uguali, e si perderebbe la cosa che distingue questo sistema da un elenco di prompt.

## Il flusso dei messaggi

```
msg.sh marco davide "Schema pronto"
    │
    ├── team_validate su entrambi        ← id fuori dal manifest = errore
    ├── team_get per i nomi visualizzati
    ├── append SENT su MSG-LOG.jsonl
    ├── scrive inbox/davide/<id>.md
    └── AppleScript → finestra iTerm2 di "Davide"
            │
            └── saltato se OFFICE_NO_ITERM o osascript assente:
                il messaggio resta comunque su log e inbox
```

Nomi, testi e percorsi arrivano a `osascript` come argomenti (`on run argv`), mai incollati nel sorgente AppleScript, e le righe del log sono serializzate da `python3`: un nome come `Marwen "l'Implacabile"` non rompe lo script né il JSON. Per la stessa ragione `live-dashboard.sh` passa i percorsi al suo blocco python via `argv`.

La finestra si trova per **nome sessione**, che `iterm.sh` imposta leggendolo dal manifest. Le tre parti — chi apre la finestra, chi manda, chi conferma — leggono tutte la stessa sorgente, quindi restano allineate da sole. Prima del manifest c'erano tre mappe cablate da tenere in sincronia a mano.

## Variabili d'ambiente

| Variabile | Effetto |
|-----------|---------|
| `OFFICE_SHARED_DIR` | Sposta `shared-context/`. È il meccanismo con cui i test si isolano: ogni script deve rispettarla |
| `OFFICE_TEAM_FILE` | Sposta il solo `TEAM.json` |
| `OFFICE_CATALOG_FILE` | Sposta `catalog/roles.json` |
| `OFFICE_AGENTS_DIR` | Dove `hire.sh` crea la cartella persona |
| `OFFICE_NO_ITERM` | Salta la consegna AppleScript |
| `OFFICE_ASSUME_NO_GUM` | Simula l'assenza di gum, per i test del preflight |
| `OFFICE_AGENT` | Attiva gli hook di stato automatico |

## Vincoli di compatibilità

**bash 3.2.** macOS ne ha uno del 2007 di serie, e il sistema deve funzionarci. Niente array associativi (`declare -A`), niente `${var^^}`, niente `mapfile`. Il case si cambia con `tr`, le liste si scorrono con `while read`.

Questo vincolo è costato la riscrittura di `iterm.sh`, che era zsh con `typeset -A`, e la correzione di un `${FROM_NAME,,}` in `ack.sh` che su macOS non ha mai funzionato.

**Gestione degli errori.** Ogni errore esce con un messaggio in italiano su stderr: codice 1 per un comando sbagliato (argomento mancante, id sconosciuto), codice 2 per un progetto o una configurazione inutilizzabili. La tabella completa è in [Comandi](comandi.md#codici-di-uscita). Lo stderr di `python3` è soppresso, e le config vengono validate prima di essere lette: un traceback non è un messaggio d'errore per chi usa lo strumento.

## Hook di stato automatico

`agents/claude-hooks/pre-tool.sh` (PreToolUse) e `stop.sh` (Stop) chiamano `setstatus.sh` per marcare l'agente WORKING/IDLE senza intervento manuale. Richiedono `OFFICE_AGENT=<id>` nell'ambiente; senza quella variabile escono in silenzio, quindi una sessione Claude Code qualunque nello stesso progetto non li attiva.

`setup.sh` li copia in ogni bundle e li registra nel `.claude/settings.json` del progetto. Se il file esiste già viene integrato: permessi e hook preesistenti restano, e gli hook di the-office non vengono mai aggiunti due volte. `launch.sh` esporta `OFFICE_AGENT`, quindi ogni agente avviato con `launch.sh` o `iterm.sh` aggiorna il proprio stato da solo. La registrazione risultante è:

```json
{
  "hooks": {
    "PreToolUse": [{ "hooks": [{ "type": "command",
      "command": "$CLAUDE_PROJECT_DIR/agents/claude-hooks/pre-tool.sh" }] }],
    "Stop": [{ "hooks": [{ "type": "command",
      "command": "$CLAUDE_PROJECT_DIR/agents/claude-hooks/stop.sh" }] }]
  }
}
```

Una sessione avviata a mano la attiva con `OFFICE_AGENT=<id> claude`. Il task mostrato in dashboard sarà il nome del tool in uso: meno descrittivo di un `setstatus.sh` manuale, ma sempre aggiornato.

## Cosa finisce in un bundle

| Percorso | Nel bundle | Note |
|----------|-----------|------|
| `agents/*.sh`, `agents/lib/` | sì | |
| `agents/claude-hooks/` | sì | registrati in `.claude/settings.json` |
| `agents/_authoring/SOUL-AUTHORING.md` | sì | copiato da `catalog/SOUL-AUTHORING.md` |
| `catalog/roles.json`, `catalog/templates/` | sì | per `hire.sh` |
| `catalog/souls/` | no | le anime dei ruoli scelti sono già nelle cartelle persona |
| `.claude/commands/` | no | sono scritti per il team di questo repo |
| `.claude/settings.json` | generato | registra gli hook di stato |
| `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` | rigenerati | dal manifest del progetto |
| `tests/`, `docs/`, `examples/` | no | |

`agents/_authoring/SOUL-AUTHORING.md` e `catalog/SOUL-AUTHORING.md` sono lo stesso testo: il primo è il percorso che leggono gli agenti, anche in questo repo; il secondo è la sorgente che `setup.sh` distribuisce. Se ne modifichi uno, allinea l'altro.
