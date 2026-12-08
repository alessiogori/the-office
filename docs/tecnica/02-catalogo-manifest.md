# 02 — Catalogo, manifest e librerie

## Catalogo: `catalog/roles.json`

36 ruoli in 7 categorie. Resa leggibile e completa: [reference/catalogo-ruoli.md](../reference/catalogo-ruoli.md).

| Categoria | Ruoli |
|---|---|
| Coordinamento | 5 (`coordinator: true`) |
| Prodotto e ricerca | 5 |
| Design | 4 |
| Engineering | 9 |
| Qualità e sicurezza | 4 |
| Go-to-market | 6 |
| Operations | 3 |

### Schema di una voce

| Campo | Obbl. | Uso |
|---|---|---|
| `slug` | sì | Chiave univoca (minuscolo, trattini). Finisce in `TEAM.json → role` |
| `label` | sì | Etichetta mostrata |
| `category` | sì | Raggruppa nel filtro del wizard (`roster_choices`) |
| `coordinator` | sì | `true` = può essere la prima persona del team |
| `mission` | sì | `IDENTITY.md`, `ROLE-BRIEF.md` |
| `can` / `cannot` | sì | Confini in `IDENTITY.md`. `cannot` deve nominare almeno un altro ruolo |
| `collaborates` | sì | Solo slug esistenti (verificato da `tests/catalog.bats`) |
| `log` | sì, può essere `null` | Nome del file di log di ruolo |
| `logTemplate` | sì, può essere `null` | Uno dei file in `catalog/templates/` |
| `tension` | sì | Contro chi spinge e su cosa |

Rinominare uno `slug` rompe i progetti già generati (il loro `TEAM.json` punta al vecchio): aggiungere la nuova voce e lasciare la vecchia.

### File accessori

| Percorso | Contenuto |
|---|---|
| `catalog/souls/<slug>.md` | 6 anime scritte: `ceo`, `engineer`, `product`, `marketing`, `uiux`, `tester` |
| `catalog/templates/` | `build-log`, `backlog`, `calendar`, `review-log`, `bug-log`, `generic`, `heartbeat` |
| `catalog/SOUL-AUTHORING.md` | Regole di scrittura delle anime; identico a `agents/_authoring/SOUL-AUTHORING.md` (allinearli a mano) |

Segnaposto sostituiti alla generazione (`agents/lib/roster.sh:179`): `__AGENT_NAME__`, `__AGENT_ID__`, `__ROLE_LABEL__`.

## Manifest: `shared-context/TEAM.json`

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

| Campo | Note |
|---|---|
| `id` | Nome normalizzato (minuscolo, senza accenti né spazi). Chiave di `AGENT-STATUS.json`, `inbox/`, `queues/`, `run/` |
| `name` | Nome visualizzato e nome della sessione iTerm2 |
| `role` / `label` | Slug e etichetta dal catalogo |
| `folder` | Cartella persona, relativa alla root del progetto |
| `log` | File di log di ruolo o `null` |
| `color` | Sfondo della finestra iTerm2 (scurito da `iterm.sh:26`) |
| `coordinator` | Copiato dal ruolo |

Scrittori: `setup.sh` (`setup.sh:614`) e `hire.sh` (`agents/hire.sh:99`). Nessun altro script lo modifica.

## Librerie

Divise per **frequenza d'uso**, non per argomento.

### `agents/lib/team.sh` — chi c'è (caricata da ogni script)

| Funzione | Riga | Cosa fa |
|---|---|---|
| `team_manifest_path` | `team.sh:12` | Percorso del manifest: `OFFICE_TEAM_FILE` → `OFFICE_SHARED_DIR/TEAM.json` → default |
| `team_require_manifest` | `team.sh:27` | Esce con 2 se manca o è corrotto. Verifica una sola volta per processo |
| `team_ids` | `team.sh:48` | Un id per riga, in ordine di manifest |
| `team_get <id> <campo>` | `team.sh:57` | `name`, `role`, `label`, `folder`, `log`, `color`, `coordinator` |
| `team_validate <id>` | `team.sh:77` | 0/1; in errore stampa gli id validi |
| `team_coordinators` | `team.sh:91` | Id con `coordinator: true` |

### `agents/lib/roster.sh` — chi potrebbe esserci (`setup.sh`, `hire.sh`)

| Funzione | Riga | Cosa fa |
|---|---|---|
| `roster_catalog_path` / `roster_require_catalog` | `roster.sh:9`, `:21` | Catalogo (rispetta `OFFICE_CATALOG_FILE`), uscita 2 se assente |
| `roster_slugs` / `roster_coordinator_slugs` | `roster.sh:34`, `:43` | Slug, tutti o solo coordinamento |
| `roster_role_get <slug> <campo>` | `roster.sh:53` | Un campo; le liste una voce per riga |
| `roster_choices` / `roster_coordinator_choices` | `roster.sh:77`, `:86` | Righe `Categoria · Label<TAB>slug` per `gum filter` |
| `roster_id_from_name <nome>` | `roster.sh:96` | `Niccolò` → `niccolo` |
| `roster_slugify <testo>` | `roster.sh:107` | Come sopra ma conserva i trattini (`acme-shop`) |
| `roster_next_color <team.json>` | `roster.sh:120` | Colore non ancora usato |
| `roster_generate_person <slug> <nome> <id> <dir>` | `roster.sh:157` | Crea la cartella persona in **un solo** processo python |

File creati da `roster_generate_person`:

| File | Origine |
|---|---|
| `IDENTITY.md` | Generato dai dati del ruolo (missione, can/cannot, collaboratori, comandi con l'id) |
| `ROLE-BRIEF.md` | Dati del ruolo leggibili, fonte per scrivere l'anima (`roster.sh:252`) |
| `HEARTBEAT.md` | `catalog/templates/heartbeat.md` |
| `<log>` | `catalog/templates/<logTemplate>.md`, se previsto |
| `SOUL.md` | `catalog/souls/<slug>.md`, solo se esiste (`roster.sh:283`) |

### `agents/lib/runtime.sh` e `agents/lib/tui.sh`

Descritte in [05-runtime-hook.md](05-runtime-hook.md) (runtime) e [04-setup-export.md](04-setup-export.md) (TUI).
