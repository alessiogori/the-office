# 01 — Composizione del team

## 1. Panoramica

L'utente sceglie quante persone servono, chi coordina e che ruolo ha ciascuno, pescando dalle 36 figure del catalogo. Il risultato è un bundle autonomo in `exports/<slug>/` (default) o un'installazione diretta in una directory.

## 2. Attori e permessi

| Attore | Cosa fa |
|---|---|
| Operatore umano | Lancia `setup.sh`, compila il wizard o fornisce un config JSON |
| Coordinatore (prima persona) | Obbligatorio: una delle 5 figure di coordinamento (CEO, Project Manager, Tech Lead, Delivery Lead, Chief of Staff) |

Nessun permesso applicativo: serve accesso in scrittura alla destinazione.

## 3. Flusso utente

```
./setup.sh
  1. Progetto     nome (→ slug), descrizione, stack, brand
                  export già esistente con quello slug → scegli un altro nome
  2. Dimensione   1-12 persone (default 4)
  3. Coordinatore gum filter sui ruoli di coordinamento → sempre la persona 1
  4. Ruoli        uno slot alla volta, ricerca sulle 36 figure; ruoli ripetibili
  5. Nomi         nome proposto modificabile → id normalizzato (Niccolò → niccolo)
                  id duplicato o non ricavabile → richiesto di nuovo
  6. Conferma     riepilogo del team → gum confirm. Prima del sì non si scrive nulla
        │
        ▼
  exports/<slug>/  +  INTEGRAZIONE.md
```

Senza wizard: `./setup.sh --config team.json` (stesso risultato, nessuna schermata). Per riusare le scelte: `--save-config <file>`.

## 4. Stati e transizioni

Non applicabile. Ogni persona creata parte in `STANDBY` (vedi [06-stato-code.md](06-stato-code.md)).

## 5. Comandi principali

| Comando | Effetto |
|---|---|
| `./setup.sh` | Wizard, export in `exports/<slug>/` |
| `./setup.sh --config <f>` | Non interattivo, export |
| `./setup.sh --config <f> --target <dir>` | Installazione diretta |
| `./setup.sh --target <dir>` | Wizard + installazione diretta |
| `./setup.sh --export-dir <dir>` | Radice export diversa |
| `./setup.sh --save-config <f>` | Salva il config usato |
| `./setup.sh --force` | Sovrascrive una `--target` non vuota / un team esistente |

## 6. Schermate e output

Schermate `gum` in `setup.sh:338` (`wizard_collect_interactive`). A fine esecuzione: riepilogo `✓ N persone create`, `✓ Script, librerie e catalogo copiati`, `✓ CLAUDE.md, AGENTS.md e GEMINI.md generati`, percorso del bundle e comando per innestarlo.

## 7. Dati

| Prodotto | Contenuto |
|---|---|
| `shared-context/TEAM.json` | Il team (id, nome, ruolo, cartella, log, colore, coordinatore) |
| `agents/<id>/` | `IDENTITY.md`, `HEARTBEAT.md`, `ROLE-BRIEF.md`, log di ruolo, `SOUL.md` se in catalogo |
| `shared-context/inbox/<id>/`, `queues/<id>.json` | Vuoti |
| `THESIS.md`, `ROADMAP.md`, `BRAND-GUIDE.md` | Con segnaposto |

Contenuto completo del bundle: [tecnica/04](../tecnica/04-setup-export.md#contenuto-del-bundle).

## 8. Configurazione

```json
{
  "project": { "name": "acme-shop", "description": "…", "stack": "…", "brand": "…", "target": "…" },
  "team": [ { "role": "pm", "name": "Giulia" }, { "role": "backend", "name": "Marco" } ]
}
```

Solo `project.name` è obbligatorio. Requisiti: `bash`, `python3`; `gum` solo per il wizard (se manca, viene proposto il comando d'installazione).

## 9. Notifiche e log

Nessuna notifica. Messaggi d'errore in italiano su stderr, codice 2.

## 10. Edge case e regole di business

- La prima persona deve essere un coordinatore.
- Due nomi che producono lo stesso id sono rifiutati; due persone con lo stesso ruolo no.
- Un export esistente non si sovrascrive mai.
- `--target` non vuota: il wizard chiede conferma, `--config` richiede `--force`.
- `--target` con un `TEAM.json` esistente richiede sempre `--force`: per aggiungere persone si usa `hire.sh` ([03](03-assunzione.md)).
- Il setup sovrascrive `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, `.gitignore` e `shared-context/` senza fonderli: su un progetto vivo usare l'export.
- Il tetto di 12 persone corrisponde a 12 terminali aperti.
