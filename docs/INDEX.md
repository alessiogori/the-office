# Indice documentazione the-office

| Directory | Contenuto | Uso |
|---|---|---|
| [`tecnica/`](tecnica/README.md) | Architettura, catalogo e manifest, stato condiviso, setup, runtime, script, anime, testing | Modificare il sistema, debug |
| [`funzionale/`](funzionale/README.md) | Una scheda per modulo d'uso: comporre, integrare, assumere, avviare, comunicare, monitorare, estendere | Usare il sistema, scrivere test |
| [`reference/`](reference/README.md) | Catalogo dei 36 ruoli generato da `catalog/roles.json` (rigenerato il 2026-12-08) | Scegliere i ruoli |

## Accesso rapido

### Per ruolo

- **Chi usa il sistema per la prima volta** → [`funzionale/01-composizione-team.md`](funzionale/01-composizione-team.md) → [`02-integrazione-bundle.md`](funzionale/02-integrazione-bundle.md) → [`04-avvio-agenti.md`](funzionale/04-avvio-agenti.md).
- **Coordinatore di un team** → [`funzionale/05-messaggistica.md`](funzionale/05-messaggistica.md), [`06-stato-code.md`](funzionale/06-stato-code.md), [`07-dashboard.md`](funzionale/07-dashboard.md).
- **Contributor degli script** → [`tecnica/01-architettura.md`](tecnica/01-architettura.md) → [`03-stato-condiviso.md`](tecnica/03-stato-condiviso.md) → [`06-script-agenti.md`](tecnica/06-script-agenti.md) → [`08-testing.md`](tecnica/08-testing.md).
- **Curatore del catalogo** → [`funzionale/08-estendere-catalogo.md`](funzionale/08-estendere-catalogo.md) + [`tecnica/07-anime-identita.md`](tecnica/07-anime-identita.md).

### Per attività

| Voglio… | Vedi |
|---|---|
| Comporre un team ed esportarlo | [`funzionale/01-composizione-team.md`](funzionale/01-composizione-team.md) + [`tecnica/04-setup-export.md`](tecnica/04-setup-export.md) |
| Aggiungere una persona | [`funzionale/03-assunzione.md`](funzionale/03-assunzione.md) |
| Capire un file in `shared-context/` | [`tecnica/03-stato-condiviso.md`](tecnica/03-stato-condiviso.md) |
| Capire perché un messaggio non arriva in finestra | [`funzionale/05-messaggistica.md`](funzionale/05-messaggistica.md) + [`tecnica/05-runtime-hook.md`](tecnica/05-runtime-hook.md) |
| Capire perché la dashboard non si aggiorna | [`tecnica/05-runtime-hook.md`](tecnica/05-runtime-hook.md#hook-di-stato-automatico-agentsclaude-hooks) |
| Aggiungere uno script | [`tecnica/01-architettura.md`](tecnica/01-architettura.md#punti-di-estensione) + [`tecnica/08-testing.md`](tecnica/08-testing.md) |
| Aggiungere una figura al catalogo | [`funzionale/08-estendere-catalogo.md`](funzionale/08-estendere-catalogo.md) |
| Scrivere un'anima | [`tecnica/07-anime-identita.md`](tecnica/07-anime-identita.md) |
| Interpretare un codice di uscita | [`tecnica/06-script-agenti.md`](tecnica/06-script-agenti.md#codici-di-uscita) |

## Aggiornamento

### Automatica

```bash
python3 docs/reference/genera-catalogo.py > docs/reference/catalogo-ruoli.md
```

Dopo ogni modifica a `catalog/roles.json`.

### Manuale

`tecnica/` e `funzionale/` si aggiornano nello stesso commit che modifica il codice.

## Convenzioni

- Lingua: italiano.
- Stile: tabelle, blocchi codice, diagrammi ASCII. Niente prosa lunga.
- Riferimenti codice: `file:linea` (es. `agents/lib/team.sh:77`).
- Riferimenti incrociati: link relativi (`../tecnica/03-stato-condiviso.md`).

## Archivio storico

7 documenti del formato precedente in [`archivio/deprecati/`](archivio/deprecati/). Read-only. Mappa in [`archivio/README.md`](archivio/README.md).

## Fuori struttura

- [`superpowers/`](superpowers/) — piani e spec del setup e del wizard TUI, gestiti da superpowers.
- `sessions/` — file di sessione giornalieri scritti dagli agenti a runtime.
