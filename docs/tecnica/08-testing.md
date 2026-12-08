# 08 — Testing

Suite [bats-core](https://github.com/bats-core/bats-core), inclusa come submodule in `tests/bats/` (bats-core, bats-support, bats-assert).

```bash
git submodule update --init --recursive   # una volta
./tests/run.sh                            # tutta la suite: 159 test, ~45 s
./tests/run.sh tests/team-lib.bats        # un file
OFFICE_TUI_TESTS=1 ./tests/run.sh tests/tui-interactive.bats   # wizard gum, da terminale vero
```

## File di test

| File | Test | Copre |
|---|---|---|
| `smoke.bats` | 3 | L'infrastruttura di test |
| `catalog.bats` | 12 | `catalog/roles.json`: JSON valido, ≥34 ruoli, ≥5 coordinatori, campi obbligatori, slug univoci, `collaborates` e `logTemplate` esistenti, sei ruoli storici |
| `team-lib.bats` | 14 | `agents/lib/team.sh` |
| `roster-lib.bats` | 19 | `agents/lib/roster.sh` e generazione delle cartelle |
| `runtime.bats` | 6 | `agents/lib/runtime.sh`: pidfile, processo vivo, una sessione per agente |
| `tui-lib.bats` | 6 | `agents/lib/tui.sh` e preflight gum |
| `scripts.bats` | 25 | setstatus, qtask, launch, iterm, dashboard, live-dashboard `--once` |
| `messaging.bats` | 16 | msg e ack, confronto letterale degli id |
| `applescript.bats` | 5 | Nomi con virgolette: JSON valido, valori a `osascript` come argomenti |
| `setup-wizard.bats` | 34 | Generazione end-to-end via `--config`, validazione, protezione della destinazione |
| `hire.bats` | 14 | Assunzione, rollback incluso |
| `tui-interactive.bats` | 5 | Wizard vero via pty con `expect`; opt-in, altrimenti saltati |
| **Totale** | **159** | |

## Helper e fixture

| File | Contenuto |
|---|---|
| `tests/run.sh` | Lancia bats dal submodule |
| `tests/helpers/setup.bash` | `setup_office_test` / `teardown_office_test`, `use_manifest`, `use_manifest_with_quotes`, `stub_osascript`, `stub_claude`, `fake_running_agent` |
| `tests/helpers/drive-wizard.exp` | Pilota il wizard gum in uno pseudo-terminale |
| `tests/fixtures/team-valid.json` | 3 persone, un coordinatore |
| `tests/fixtures/team-duplicates.json` | Due persone sullo stesso ruolo |
| `tests/fixtures/team-corrupt.json` | JSON troncato |

## Isolamento

```bash
setup() {
  setup_office_test          # TMPDIR isolata, OFFICE_SHARED_DIR esportata
  use_manifest team-valid.json
}
teardown() { teardown_office_test; }
```

Nessun test scrive nella `shared-context/` reale. Ogni nuovo script che scrive stato **deve** rispettare `OFFICE_SHARED_DIR`.

## Velocità

| Scelta | Effetto |
|---|---|
| Fixture condivise in `setup-wizard.bats` (`setup_file()` genera un'installazione `$T` e un export `$B`) | Da 145 s di generazioni a due sole; chi muta lo stato è marcato `# genera il proprio` |
| `roster_generate_person` in un solo processo python | Una generazione da 7,4 a 2,0 s |
| `team_require_manifest` una volta per processo | Meno parsing del manifest |

Risultato: suite da 196 a 45 secondi senza togliere test.

## Codice interattivo

| Problema | Soluzione |
|---|---|
| `gum` non pilotabile in un test normale | Forma ad argomenti equivalente (`setup.sh --config`, `hire.sh <ruolo> "<Nome>"`) |
| Assenza di gum | `OFFICE_ASSUME_NO_GUM=1` |
| iTerm2 | `OFFICE_NO_ITERM=1`; `stub_osascript` registra script e argomenti in `$OFFICE_TEST_DIR` |
| `expect` sotto bats (stdin `/dev/null`) si appende | `tui-interactive.bats` opt-in e solo con tty |
| pty senza dimensioni → panico di `gum textinput` | `stty rows 40 columns 120` nello script expect |
| Campi con default | Svuotarli con backspace prima di scrivere |

## Prima di una PR

```bash
./tests/run.sh
bash -n <script modificato>
python3 docs/reference/genera-catalogo.py > docs/reference/catalogo-ruoli.md   # se è cambiato il catalogo
```

Utile: `refute_output --partial "Traceback"` verifica che un errore sia un messaggio e non un crash di python; `[ "$status" -eq 2 ]` per un codice specifico.
