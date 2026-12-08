# Documentazione the-office

Un sistema multi-agente in cui componi il team che ti serve da un catalogo di 36 figure: ogni agente ha confini di accesso reali e un attrito dichiarato verso i colleghi. Per l'indice operativo vedi [`INDEX.md`](INDEX.md).

## Struttura

```
docs/
├── README.md                questo file
├── INDEX.md                 navigazione per ruolo e attività
├── tecnica/                 analisi tecnica (8 capitoli)
├── funzionale/              analisi funzionale per modulo (8 schede)
├── reference/               catalogo dei ruoli generato da catalog/roles.json
├── templates/               TEMPLATE-analisi-funzionale.md, TEMPLATE-TODO.md
├── archivio/                documentazione storica, read-only
│   └── deprecati/    (7)    guide del formato precedente
├── superpowers/             piani e spec gestiti da superpowers (non toccare)
└── sessions/                (runtime) file di sessione giornalieri degli agenti
```

## Convenzioni

- **Lingua:** italiano.
- **Stile:** tabelle, blocchi codice, diagrammi ASCII; riferimenti `file:linea`; niente prosa lunga.
- **Nuove analisi:** in `funzionale/` numerate `NN-<modulo>.md`, oppure `analisi-<nome>.md` partendo da [`templates/TEMPLATE-analisi-funzionale.md`](templates/TEMPLATE-analisi-funzionale.md).
- **TODO:** formato in [`templates/TEMPLATE-TODO.md`](templates/TEMPLATE-TODO.md); a lavoro chiuso vanno in `archivio/piani/`.
- **`docs/sessions/`:** riservata ai file `YYYY-MM-DD-session.md` scritti dagli agenti (vedi `CLAUDE.md`), non è documentazione.

## Quick start

```bash
git clone --recurse-submodules https://github.com/alessiogori/the-office.git
cd the-office
./setup.sh                    # wizard: esporta il team in exports/<progetto>/
```

| Voglio… | Vedi |
|---|---|
| Comporre un team | [`funzionale/01-composizione-team.md`](funzionale/01-composizione-team.md) |
| Innestare il bundle in un progetto | [`funzionale/02-integrazione-bundle.md`](funzionale/02-integrazione-bundle.md) |
| Scegliere i ruoli | [`reference/catalogo-ruoli.md`](reference/catalogo-ruoli.md) |
| Avviare gli agenti | [`funzionale/04-avvio-agenti.md`](funzionale/04-avvio-agenti.md) |
| Capire l'architettura | [`tecnica/01-architettura.md`](tecnica/01-architettura.md) |
| Reference di tutti gli script | [`tecnica/06-script-agenti.md`](tecnica/06-script-agenti.md) |
| Scrivere un `SOUL.md` | [`tecnica/07-anime-identita.md`](tecnica/07-anime-identita.md) |
| Contribuire (test) | [`tecnica/08-testing.md`](tecnica/08-testing.md) |

### Requisiti

| Cosa | Obbligatorio |
|---|---|
| `bash` 3.2+, `python3` | sì |
| `gum` | solo per wizard e `hire.sh` interattivo |
| iTerm2 (macOS) | no: consegna dei messaggi in finestra |
| `git` con submodule | solo per i test |

## Aggiornamento

- **`tecnica/` e `funzionale/`** — manuali: aggiornare quando cambia comportamento o architettura, nello stesso commit del codice.
- **`reference/`** — automatica:
  ```bash
  python3 docs/reference/genera-catalogo.py > docs/reference/catalogo-ruoli.md
  ```
- **`archivio/`** — read-only.
- **`superpowers/`** — gestita da superpowers, fuori da questa struttura.

## Changelog

`/CHANGELOG.md` (root), versioni `X.Y.Z` secondo le convenzioni in `/CLAUDE.md`.
