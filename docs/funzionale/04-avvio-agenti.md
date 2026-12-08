# 04 — Avvio degli agenti

## 1. Panoramica

Ogni persona del team diventa una sessione Claude Code con il proprio prompt di ruolo, nel terminale corrente o in una finestra iTerm2 dedicata e colorata.

## 2. Attori e permessi

| Attore | Cosa fa |
|---|---|
| Operatore umano | Avvia uno o tutti gli agenti |
| Agente | All'avvio legge `SOUL.md` e `IDENTITY.md`, scrive `SOUL.md` se manca, risponde con un solo messaggio di ready e aspetta un ordine |

## 3. Flusso utente

```
./agents/launch.sh                 elenca il team
./agents/launch.sh giulia          avvia Giulia nel terminale corrente
./agents/iterm.sh all              una finestra per persona + dashboard live
./agents/iterm.sh giulia           una sola finestra
./agents/iterm.sh dashboard        solo la dashboard
        │
        ▼
claude --model sonnet "<prompt di ruolo>"
   └─ "Giulia pronta. In attesa del via."
```

Dentro una sessione già aperta (solo questo repo): slash command `/startup [agente]`, `/ceo`, `/engineer`, ecc.

## 4. Stati e transizioni

Con gli hook attivi la sessione passa automaticamente a `WORKING` a ogni tool e a `IDLE` a fine turno ([06](06-stato-code.md)).

## 5. Comandi principali

| Comando | Effetto |
|---|---|
| `./agents/launch.sh <id>` | Avvia la sessione |
| `./agents/launch.sh --dry-run <id>` | Stampa il prompt senza avviare |
| `OFFICE_MODEL=<m> ./agents/launch.sh <id>` | Modello diverso da Sonnet (vale anche per `iterm.sh`) |
| `./agents/iterm.sh [--dry-run] <id\|all\|dashboard>` | Finestre iTerm2 |

## 6. Schermate e output

Finestre iTerm2 con nome di sessione = nome della persona e sfondo derivato dal colore del manifest. `--dry-run` di `iterm.sh` elenca cosa aprirebbe.

## 7. Dati

`shared-context/run/<id>.pid` registra la sessione aperta. Prompt e meccanismo in [tecnica/05](../tecnica/05-runtime-hook.md).

## 8. Configurazione

`OFFICE_MODEL` (default `sonnet`). Hook di stato registrati in `.claude/settings.json` dai bundle; attivi solo con `OFFICE_AGENT`, esportata da `launch.sh`.

## 9. Notifiche e log

Nessuna notifica. L'anima scritta al primo avvio viene dichiarata nel messaggio di ready.

## 10. Edge case e regole di business

- Una persona con una sessione aperta non si avvia una seconda volta: `launch.sh` esce con 1 (`<Nome> è già in esecuzione`), `iterm.sh` la salta.
- Un pidfile di una sessione chiusa o un pid riusato non bloccano.
- `iterm.sh` funziona solo su macOS con iTerm2.
- Un colore del manifest non valido diventa grigio, senza errori.
- Una finestra aperta a mano non ha il nome di sessione: `msg.sh` non la trova ([05](05-messaggistica.md)).
