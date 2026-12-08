# 04 — `setup.sh`: composizione ed export del team

`setup.sh` (744 righe) compone un team dal catalogo e produce un bundle autonomo. Il wizard non è un percorso separato: scrive un config temporaneo e da lì in poi il flusso è identico a `--config`.

## Flusso

```
./setup.sh [--config f] [--target d] [--export-dir d] [--save-config f] [--force]
   │
   ├─ parsing argomenti                          setup.sh:23
   ├─ nessun --config? → wizard_collect_interactive   setup.sh:338
   │      gum: progetto → dimensione (1-12) → coordinatore → ruoli → nomi → conferma
   │      → config temporaneo (rimosso da cleanup_tmp, setup.sh:53)
   ├─ validate_config                            setup.sh:61
   ├─ raccolta campi progetto (project_field)    setup.sh:463
   ├─ destinazione                               setup.sh:471
   │      default: exports/<slug>/  (deve non esistere)
   │      --target: vuota, oppure --force / conferma nel wizard
   │      TEAM.json già presente → serve sempre --force   setup.sh:519
   ├─ struttura + THESIS/ROADMAP/BRAND-GUIDE     setup.sh:526
   ├─ persone e manifest (roster_generate_person) setup.sh:614
   ├─ script, librerie, hook, catalogo           setup.sh:653
   │      + registrazione hook in .claude/settings.json   setup.sh:671
   ├─ CLAUDE.md / AGENTS.md / GEMINI.md          setup.sh:714 → generate_agent_docs (setup.sh:140)
   ├─ --save-config                              setup.sh:718
   └─ export? → INTEGRAZIONE.md                  setup.sh:724 → generate_integration_guide (setup.sh:240)
```

## Opzioni

| Opzione | Effetto |
|---|---|
| `--config <file>` | Team da JSON, nessuna schermata |
| `--target <dir>` | Installa in `<dir>` invece di esportare (anche `project.target` nel config) |
| `--export-dir <dir>` | Radice degli export (default `./exports`) |
| `--save-config <file>` | Copia la configurazione usata |
| `--force` | Scrive in una `--target` non vuota o rigenera un team esistente |

## Config

```json
{
  "project": { "name": "acme-shop", "description": "…", "stack": "Laravel, Vue, MySQL",
               "brand": "Acme", "target": "~/Code/acme-shop" },
  "team": [ { "role": "pm", "name": "Giulia" }, { "role": "backend", "name": "Marco" } ]
}
```

Solo `project.name` è obbligatorio; gli altri campi diventano stringhe vuote.

## Validazione (`validate_config`, `setup.sh:61`)

Tutte prima di scrivere qualsiasi file; ogni violazione esce con codice 2.

| Regola |
|---|
| Oggetto `project` con `name` |
| Team non vuoto |
| Prima persona con ruolo di coordinamento |
| Ogni `role` esiste nel catalogo |
| Ogni nome produce un id valido; nessun id duplicato |
| Nome progetto → slug valido (`roster_slugify`) |
| L'export di destinazione non esiste già |
| `--target` non vuota → `--force` (o conferma nel wizard) |
| `--target` con `shared-context/TEAM.json` → sempre `--force` |

## TUI: `agents/lib/tui.sh`

| Funzione | Riga | Cosa fa |
|---|---|---|
| `tui_suggest_name` | `tui.sh:8` | Nome proposto per uno slot |
| `tui_gum_available` | `tui.sh:20` | Rispetta `OFFICE_ASSUME_NO_GUM` |
| `tui_install_hint` | `tui.sh:24` | Comando d'installazione per il gestore di pacchetti rilevato |
| `tui_require_gum` | `tui.sh:36` | Preflight: propone l'installazione, uscita 2 se rifiutata |
| `tui_pick_role` / `tui_pick_coordinator` | `tui.sh:73`, `:81` | `gum filter` su `roster_choices` |
| `tui_ask_name` | `tui.sh:90` | `gum input` del nome |

## Contenuto del bundle

| Percorso | Nel bundle | Note |
|---|---|---|
| `agents/*.sh` (10 script) | sì | lista esplicita in `setup.sh:654` |
| `agents/lib/` (4 librerie) | sì | |
| `agents/claude-hooks/` | sì | registrati in `.claude/settings.json` |
| `agents/_authoring/SOUL-AUTHORING.md` | sì | da `catalog/SOUL-AUTHORING.md` |
| `agents/<id>/` | sì | generate da `roster_generate_person` |
| `catalog/roles.json`, `catalog/templates/` | sì | per `hire.sh` |
| `catalog/souls/` | no | le anime dei ruoli scelti sono già nelle cartelle persona |
| `.claude/commands/` | no | scritti per il team di questo repo |
| `.claude/settings.json` | generato | integra un file esistente, senza duplicare gli hook |
| `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` | rigenerati | dal manifest |
| `.gitignore` | copiato | sovrascrive senza fondere |
| `shared-context/` | generato | TEAM.json, contesto, `inbox/<id>/`, `queues/<id>.json` |
| `docs/sessions/` | creata vuota | |
| `INTEGRAZIONE.md` | solo export | |
| `tests/`, `docs/` (questa), `examples/` | no | |

## Registrazione degli hook

`setup.sh:673` legge il `.claude/settings.json` esistente (se c'è), aggiunge `PreToolUse` → `agents/claude-hooks/pre-tool.sh` e `Stop` → `agents/claude-hooks/stop.sh` solo se mancano, e riscrive il file. Dettaglio degli hook in [05-runtime-hook.md](05-runtime-hook.md).

## Documenti generati

| Funzione | Produce |
|---|---|
| `_team_roster_markdown` (`setup.sh:121`) | Elenco del team in markdown, riusato nei tre file |
| `generate_agent_docs` (`setup.sh:140`) | `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` dal team reale |
| `generate_integration_guide` (`setup.sh:240`) | `INTEGRAZIONE.md`: progetto nuovo vs progetto con `CLAUDE.md` esistente |

In questo repo i tre file di istruzioni sono scritti a mano: una modifica a ruoli o confini va replicata in tutti e tre.
