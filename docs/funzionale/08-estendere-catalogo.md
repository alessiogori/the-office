# 08 — Estendere il catalogo

## 1. Panoramica

Aggiungere una figura è un'operazione sui dati: una voce in `catalog/roles.json`. `setup.sh` e `hire.sh` la vedono subito, senza toccare codice.

## 2. Attori e permessi

| Attore | Cosa fa |
|---|---|
| Manutentore di the-office | Aggiunge o modifica voci del catalogo, scrive anime in `catalog/souls/` |

## 3. Flusso utente

```
1. aggiungi un oggetto all'array "roles" di catalog/roles.json
2. ./tests/run.sh tests/catalog.bats
3. python3 docs/reference/genera-catalogo.py > docs/reference/catalogo-ruoli.md
4. (opzionale) catalog/souls/<slug>.md per un'anima fissa
```

Esempio di voce:

```json
{
  "slug": "localization", "label": "Localization Manager", "category": "Operations",
  "coordinator": false,
  "mission": "Traduzioni e adattamento culturale.",
  "can": ["Leggere e scrivere file di traduzione e glossari"],
  "cannot": ["Cambiare il microcopy originale: è dell'UX Writer"],
  "collaborates": ["ux-writer", "frontend", "product"],
  "log": "L10N-LOG.md", "logTemplate": "generic",
  "tension": "Blocca le stringhe concatenate a runtime"
}
```

## 4. Stati e transizioni

Non applicabile.

## 5. Comandi principali

| Comando | Effetto |
|---|---|
| `./tests/run.sh tests/catalog.bats` | Valida il catalogo |
| `python3 docs/reference/genera-catalogo.py > docs/reference/catalogo-ruoli.md` | Rigenera la reference |

## 6. Schermate e output

La nuova figura compare nel filtro del wizard sotto la sua `category` e in [reference/catalogo-ruoli.md](../reference/catalogo-ruoli.md).

## 7. Dati

Schema dei campi in [tecnica/02](../tecnica/02-catalogo-manifest.md#schema-di-una-voce). Template di log disponibili: `build-log`, `backlog`, `calendar`, `review-log`, `bug-log`, `generic` (nuovi template: usare i segnaposto `__AGENT_NAME__`, `__ROLE_LABEL__`).

## 8. Configurazione

Nessuna. `coordinator: true` solo per chi organizza il lavoro altrui.

## 9. Notifiche e log

Nessuna.

## 10. Edge case e regole di business

- `can`: 2-4 voci; `cannot`: 1-3 voci, almeno una verso un altro ruolo ("Non modificare il backend: è del Backend Engineer").
- `tension` deve dire **contro chi** e **su cosa**: un ruolo senza attrito approva tutto.
- `collaborates` solo con slug esistenti, `logTemplate` solo con file esistenti: altrimenti `catalog.bats` fallisce indicando slug e campo.
- I test richiedono ≥34 ruoli, ≥5 coordinatori e la presenza dei sei ruoli storici.
- Non rinominare uno slug: rompe i `TEAM.json` dei progetti generati. Aggiungere la nuova voce e lasciare la vecchia.
- L'anima non è necessaria: senza `catalog/souls/<slug>.md` viene scritta al primo avvio ([tecnica/07](../tecnica/07-anime-identita.md)).
