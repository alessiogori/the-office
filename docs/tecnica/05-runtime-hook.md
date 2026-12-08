# 05 — Runtime: avvio, sessioni, iTerm2 e hook

## Avvio di un agente: `agents/launch.sh`

```
launch.sh [--dry-run] <id>
   ├─ nessun id → elenca il team (team_ids + label)          launch.sh:23
   ├─ team_validate                                           launch.sh:33
   ├─ costruisce il prompt                                    launch.sh:39-43
   │     "Sei <Nome>, <Label>. Leggi <folder>/SOUL.md e IDENTITY.md.
   │      Se SOUL.md non esiste, scrivilo seguendo SOUL-AUTHORING.md e ROLE-BRIEF.md.
   │      Poi un unico messaggio di ready e nient'altro."
   ├─ --dry-run → stampa il prompt ed esce                    launch.sh:45
   ├─ runtime_pid: già in esecuzione → exit 1                 launch.sh:50
   ├─ runtime_claim <id> $$                                   launch.sh:58
   ├─ export OFFICE_AGENT=<id>                                launch.sh:59
   └─ exec claude --model "${OFFICE_MODEL:-sonnet}" "<prompt>"
```

Con `exec` il pid registrato diventa quello della sessione claude.

## Una sessione per agente: `agents/lib/runtime.sh`

| Funzione | Riga | Cosa fa |
|---|---|---|
| `runtime_dir` | `runtime.sh:15` | `<shared>/run/` (rispetta `OFFICE_SHARED_DIR`) |
| `runtime_pid <id>` | `runtime.sh:20` | Stampa il pid se il pidfile è numerico, il processo è vivo (`kill -0`) **e** il comando contiene `claude` |
| `runtime_is_running <id>` | `runtime.sh:33` | 0 se `runtime_pid` riesce |
| `runtime_claim <id> <pid>` | `runtime.sh:39` | Scrive `run/<id>.pid` via `mktemp` + `mv -f` |

Un pidfile orfano o un pid riusato da un altro processo non bloccano: il controllo guarda il processo, non il titolo della finestra (che la shell può cambiare).

## Finestre iTerm2: `agents/iterm.sh`

| Elemento | Riga | Note |
|---|---|---|
| `darken` | `iterm.sh:26` | Colore del manifest × 0.18 → sfondo leggibile |
| `run_iterm_window` | `iterm.sh:39` | AppleScript con `on run argv`: nome sessione, RGB, comando passati come argomenti |
| `open_window` | `iterm.sh:60` | Colore non valido → grigio `7f8c8d`; agente già in esecuzione → saltato (`iterm.sh:81`) |
| `open_dashboard_window` | `iterm.sh:100` | Finestra con `live-dashboard.sh` |

Il **nome sessione** = `name` del manifest: è ciò che `msg.sh` e `ack.sh` cercano per recapitare i messaggi. Solo macOS con iTerm2.

## Consegna in finestra: `msg.sh` / `ack.sh`

```
msg.sh mitt dest "testo"
   ├─ append SENT su MSG-LOG.jsonl
   ├─ inbox/<dest>/<msg-id>.md
   └─ osascript (on run argv) → sessione iTerm2 con nome = name del destinatario
         └─ saltato se OFFICE_NO_ITERM o osascript assente (msg.sh:87)
            finestra non trovata → exit 1, ma log e inbox sono già scritti
```

## Hook di stato automatico: `agents/claude-hooks/`

| Hook | Evento Claude Code | Effetto |
|---|---|---|
| `pre-tool.sh` | `PreToolUse` | `setstatus.sh $OFFICE_AGENT WORKING "<tool_name>"` (nome tool letto dal JSON su stdin) |
| `stop.sh` | `Stop` | `setstatus.sh $OFFICE_AGENT IDLE` |

Entrambi escono in silenzio senza `OFFICE_AGENT` (`pre-tool.sh:16`, `stop.sh:4`): una sessione Claude Code qualunque nello stesso progetto non li attiva. Output e errori di `setstatus.sh` sono soppressi: un hook non deve mai bloccare il tool.

Registrazione (generata da `setup.sh:673` nei bundle):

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

In **questo** repo gli hook non sono registrati (c'è solo `.claude/settings.local.json`). Una sessione manuale li attiva con `OFFICE_AGENT=<id> claude`. Progetti generati prima della 1.14.3: registrazione a mano.

## Slash command (solo questo repo)

`.claude/commands/`: `startup`, `ceo`, `engineer`, `product`, `marketing`, `uiux`, `tester-agent`, `session`, `wrap-up`. Non vengono esportati nei bundle. Descrizione in `CLAUDE.md` (sezione "Slash Commands").
