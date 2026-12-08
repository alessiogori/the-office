# Analisi tecnica — the-office

Documentazione tecnica del sistema: script bash, dati JSON, stato condiviso su filesystem. Per il punto di vista d'uso (cosa fa l'utente, passo per passo) vedi [`../funzionale`](../funzionale/README.md). Per il catalogo dei ruoli completo vedi [`../reference/catalogo-ruoli.md`](../reference/catalogo-ruoli.md).

## Indice

| # | File | Argomento |
|---|---|---|
| 01 | [Architettura](01-architettura.md) | Stack, pattern, layout, ciclo di vita di un agente, variabili d'ambiente, vincoli bash 3.2, codici di uscita |
| 02 | [Catalogo, manifest e librerie](02-catalogo-manifest.md) | `catalog/roles.json`, `TEAM.json`, `team.sh`, `roster.sh`, file della cartella persona |
| 03 | [Stato condiviso](03-stato-condiviso.md) | `shared-context/`: file, formati, invarianti di scrittura |
| 04 | [Setup ed export](04-setup-export.md) | `setup.sh`: wizard, validazione, contenuto del bundle, `tui.sh`, documenti generati |
| 05 | [Runtime e hook](05-runtime-hook.md) | `launch.sh`, `runtime.sh`, iTerm2/AppleScript, hook di stato automatico |
| 06 | [Script operativi](06-script-agenti.md) | Reference tecnica dei 10 script in `agents/` |
| 07 | [Anime e identità](07-anime-identita.md) | `IDENTITY.md` generato, `SOUL.md` scritto, segnaposto |
| 08 | [Testing](08-testing.md) | bats, isolamento, fixture, test interattivi |

## Convenzioni di lettura

- I path sono relativi alla root del progetto `/Users/wayne/Code/the-office`.
- Citazioni di codice in formato `file:linea` (es. `agents/lib/team.sh:77`).
- I nomi di funzioni e variabili sono quelli reali (case-sensitive).
- Riferimenti incrociati: `[testo](../funzionale/NN-xxx.md)`.

## Stato di aggiornamento

Generato il **2026-12-08** (OVERHAUL dal formato precedente: `docs/*.md` piatti, ora in [`../archivio/deprecati/`](../archivio/deprecati/)). Allineato al codice della versione 1.14.3 (commit `8dfbb38`).

Conteggi al 2026-12-08: 36 ruoli in catalogo (5 di coordinamento, 6 anime scritte), 7 template (6 di log + heartbeat), 10 script operativi, 4 librerie, 2 hook, `setup.sh` di 744 righe, 12 file di test con 159 test.

La parte narrativa (questi 8 capitoli) va aggiornata a mano quando cambia l'architettura; [`../reference/catalogo-ruoli.md`](../reference/catalogo-ruoli.md) si rigenera con `python3 docs/reference/genera-catalogo.py > docs/reference/catalogo-ruoli.md`.
