# Changelog

Tutte le modifiche rilevanti a the-office, dalla più recente.

Il formato segue [Keep a Changelog](https://keepachangelog.com/it-IT/1.1.0/).
Non esiste una sezione `[Unreleased]`: ogni lavorazione chiusa riceve subito
la sua versione.

## Schema di versione: `X.Y.Z`

| Cifra | Significato | Come cresce |
|-------|-------------|-------------|
| **X** | Versione del software | **A mano**, solo su richiesta esplicita. Quando sale, `Y` e `Z` ripartono da zero |
| **Y** | Giornata di lavoro | Automatica: al primo rilascio di ogni nuova giornata, e azzera `Z` |
| **Z** | Rilascio progressivo nella giornata | Automatica: a ogni rilascio successivo nello stesso giorno |

Esempio: il primo rilascio di una giornata è `1.4.0`, il secondo `1.4.1`, il
terzo `1.4.2`; il giorno dopo si riparte da `1.5.0`.

La data di ogni sezione è quella della giornata di lavoro. Le versioni fino a
`1.14.0` sono state ricostruite a posteriori dalla storia git: un commit è un
rilascio, la giornata è la data del commit, i merge non contano perché i loro
commit sono già elencati. Ogni sezione riporta l'hash del commit
corrispondente.

---

## [1.15.0] — 2026-12-08

### Modificato
- Documentazione riorganizzata nel formato a sezioni: `docs/README.md` e
  `docs/INDEX.md`, analisi tecnica in `docs/tecnica/` (8 capitoli con
  riferimenti `file:linea`), schede d'uso in `docs/funzionale/` (8 schede a
  10 punti), template in `docs/templates/`.
- Il catalogo dei ruoli e il suo generatore passano in `docs/reference/`:
  `python3 docs/reference/genera-catalogo.py > docs/reference/catalogo-ruoli.md`.
- Le guide precedenti sono archiviate, read-only, in `docs/archivio/deprecati/`;
  link di `README.md` e `CLAUDE.md` aggiornati.

---

## [1.14.3] — 2026-09-28

### Aggiunto
- `agents/lib/runtime.sh`: sa quali agenti hanno una sessione Claude Code
  aperta, tramite `shared-context/run/<id>.pid` (fuori da git). Il pidfile
  conta solo se il processo è vivo ed è claude.
- `setup.sh` registra gli hook di stato nel `.claude/settings.json` del
  progetto generato, integrando un file già presente senza duplicare nulla.

### Modificato
- `launch.sh` rifiuta di avviare un agente che ha già una sessione aperta,
  registra il pid e fa `exec claude`, ed esporta `OFFICE_AGENT`: gli hook di
  stato ora funzionano senza configurazione manuale.
- `iterm.sh` non apre una seconda finestra per un agente già in esecuzione;
  con `all` apre solo quelle che mancano.

### Corretto
- Lanciare due volte lo stesso agente apriva due sessioni parallele sulla
  stessa persona, con messaggi recapitati a una finestra a caso.
- `AGENT-STATUS.json` restava in STANDBY anche con gli agenti al lavoro,
  perché gli hook non erano registrati né attivati.

---

## [1.14.2] — 2026-09-28

### Modificato
- `launch.sh` avvia ogni agente con `--model sonnet`: prima ereditava il
  modello di default di Claude Code. `OFFICE_MODEL` lo sostituisce. Vale anche
  per `iterm.sh` e per i progetti generati, che copiano lo script.

---

## [1.14.1] — 2026-09-28

### Aggiunto
- `CHANGELOG.md`, con lo schema di versione e la storia ricostruita di tutti i
  commit precedenti.

## [1.14.0] — 2026-09-28 · `e69713e`

### Corretto
- `msg.sh` e `ack.sh` scrivono gli eventi di `MSG-LOG.jsonl` con `python3`: un
  nome con virgolette produceva righe JSON non valide.
- `ack.sh` legge il log come JSON e confronta l'id per uguaglianza: prima
  `msg-.*` combaciava con qualsiasi messaggio.
- `msg.sh`, `ack.sh` e `iterm.sh` passano nomi, testi e percorsi a `osascript`
  come argomenti invece di inserirli nel sorgente AppleScript.
- `ack.sh` suggerisce l'id reale del mittente, non il suo nome in minuscolo.
- `live-dashboard.sh` passa i percorsi a python come argomenti: un apice nel
  percorso lo rompeva.
- `setup.sh`: una config senza `project` produceva un traceback python; ora
  esce con un messaggio, e solo `project.name` è obbligatorio.
- `setup.sh`: la conferma interattiva su una `--target` non vuota non veniva
  mai chiesta.
- `setup.sh`: il controllo su un `TEAM.json` esistente avviene prima di
  qualsiasi scrittura, non dopo aver già sovrascritto `shared-context/`.
- Il wizard con `--target` non rifiuta più un nome per via di un export
  omonimo, e nella conferma mostra la destinazione giusta.

### Aggiunto
- Gli hook `agents/claude-hooks/` vengono copiati in ogni bundle.
- `live-dashboard.sh --once`: un solo disegno, poi esce.
- `tests/applescript.bats` e un `osascript` finto per verificare cosa verrebbe
  mandato a iTerm2. La suite passa da 138 a 145 test.
- Un test che verifica che le due copie di `SOUL-AUTHORING.md` restino
  identiche.

### Rimosso
- `_roster_render` in `roster.sh`, mai usata.

### Documentazione
- README, `CLAUDE.md` e `docs/` allineati su wizard, bundle, hook, formato
  degli id dei messaggi, codici di uscita e numeri della suite.
- `/wrap-up` non presuppone più il team di questo repo.

## [1.13.3] — 2026-08-16 · `042bff2`

### Prestazioni
- La suite passa da 196 a 45 secondi senza togliere test: fixture condivise in
  `setup-wizard.bats` e un solo processo python in `roster_generate_person`
  invece di quindici.
- `team_require_manifest` verifica il manifest una volta per processo.

### Modificato
- Rimosso il quinto parametro di `roster_generate_person`, non più usato.

### Documentazione
- Sezione sulle prestazioni in `docs/testing.md` e requisiti aggiornati dopo la
  rimozione dell'overlay.

## [1.13.2] — 2026-08-16 · `6b1d864`

### Rimosso
- `office-overlay`, l'app Tauri che mostrava gli agenti come stanza
  pixel-art: aveva sei agenti cablati e non funzionava con team diversi. Il
  repo non richiede più Rust, Cargo, Bun né Xcode CLT.

## [1.13.1] — 2026-08-16 · `943018d`

### Aggiunto
- Test del wizard interattivo con `gum`, pilotato via pseudo-terminale da
  `tests/helpers/drive-wizard.exp`. Opt-in con `OFFICE_TUI_TESTS=1`.

## [1.13.0] — 2026-08-16 · `c514f04`

### Aggiunto
- Wizard TUI (`setup.sh`, con `gum`) che compone un team di dimensione
  variabile da un catalogo di 36 figure, con un ruolo di coordinamento
  obbligatorio in prima posizione.
- Export di un bundle autonomo in `exports/<progetto>/` con `INTEGRAZIONE.md`.
- `catalog/roles.json` (il possibile) e `shared-context/TEAM.json` (l'attuale):
  sostituiscono gli elenchi di agenti cablati in otto script.
- `agents/hire.sh` per aggiungere una persona a un team esistente.
- Librerie `agents/lib/team.sh`, `roster.sh`, `tui.sh`.
- Suite di test bats: 129 test.

### Corretto
- Id dei messaggi e dei task che collidevano nello stesso secondo in `msg.sh` e
  `qtask.sh`.
- Id degli agenti validati come regex invece che come testo.
- Un ACK inviato da un terzo impediva al destinatario di confermare.
- Rollback incompleto in `hire.sh`.
- Sovrascrittura silenziosa di progetti esistenti da parte di `setup.sh`.
- Sintassi bash 4 che non funzionava sul bash 3.2 di macOS.

## [1.12.5] — 2026-05-03 · `4e08731`

### Modificato
- Overlay: sprite procedurali in stile overworld Pokémon al posto degli sprite
  Kenney, rimossi.

## [1.12.4] — 2026-05-03 · `f678d38`

### Aggiunto
- Overlay: notifica a comparsa dei messaggi e lampeggio degli sprite di
  mittente e destinatario, letti da `MSG-LOG.jsonl`.
- Hook `PreToolUse` e `Stop` per segnare in automatico WORKING e IDLE.
- `with-status.sh` per eseguire un comando con lo stato gestito in automatico.

## [1.12.3] — 2026-05-03 · `3ac443c`

### Aggiunto
- Overlay: gli agenti in IDLE girano per l'ufficio, badge per tipo di task,
  sedie, ufficio più grande e nuove decorazioni.

## [1.12.2] — 2026-05-03 · `6d5b170`

### Aggiunto
- Overlay: sprite degli agenti dal pack Kenney Tiny Dungeon (CC0).

## [1.12.1] — 2026-05-03 · `9481751`

### Aggiunto
- Overlay: ciclo giorno/notte sull'ora reale, menu contestuale, posizione della
  finestra persistente, orologio.

## [1.12.0] — 2026-05-03 · `8bf81fc`

### Modificato
- Overlay: grafica della stanza e degli sprite migliorata, animazioni più
  visibili.

### Corretto
- Overlay: il watcher trova `AGENT-STATUS.json` risalendo dalla directory
  corrente.

## [1.11.0] — 2026-05-02 · `9614567`

### Aggiunto
- `office-overlay`: finestra trasparente sempre in primo piano (Tauri +
  Pixi.js) che mostra gli agenti in una stanza pixel-art, animati secondo lo
  stato.

## [1.10.0] — 2026-04-16 · `487823b`

### Documentazione
- Gli agenti usano `playwright-cli` al posto dell'MCP disinstallato.

## [1.9.6] — 2026-04-15 · `f9564f2`

### Modificato
- Ruoli ampliati: Veronica unisce marketing e documentazione (con
  `DOC-QUEUE.md`); Stefano prende DevOps e sicurezza; Walter analytics e test
  A/B; Alessandra il design system e l'accessibilità; Marwen prestazioni,
  sicurezza e accessibilità; Alessio decision log e revisione OKR.

### Corretto
- `iterm.sh`: errore di sintassi AppleScript su macOS Ventura e successivi.

## [1.9.5] — 2026-04-15 · `511fec4`

### Modificato
- I file generati a runtime (`queues/`, `inbox/`, `MSG-LOG.jsonl`,
  `AGENT-STATUS.json`) escono dal repo e vanno in `.gitignore`.

## [1.9.4] — 2026-04-15 · `8281361`

### Aggiunto
- `live-dashboard.sh`: dashboard a colori con aggiornamento automatico.
- `iterm.sh dashboard` e `iterm.sh all` aprono anche la finestra della
  dashboard.

## [1.9.3] — 2026-04-15 · `7b5eaab`

### Aggiunto
- `qtask.sh`: coda di lavoro per agente (`add`, `done`, `list`).

### Corretto
- La colonna CODA della dashboard conta i task accodati, non i messaggi in
  inbox.

## [1.9.2] — 2026-04-15 · `9bf46ea`

### Aggiunto
- `setstatus.sh` e `AGENT-STATUS.json`: stato WORKING, IDLE o STANDBY per
  agente, con il task corrente.
- `dashboard.sh`: tabella con stato, coda e task di ogni agente.

### Corretto
- Esempi di `msg.sh` senza mittente nelle anime di Walter, Veronica e Stefano.

## [1.9.1] — 2026-04-15 · `1259065`

### Modificato
- Avvio degli agenti: il prompt di `launch.sh` non contiene più istruzioni
  operative, e ogni anima impone un solo messaggio di ready seguito
  dall'attesa del primo comando.

## [1.9.0] — 2026-04-15 · `21c0ab0`

### Modificato
- `iterm.sh` apre una finestra per agente, non un tab, e ne imposta il nome
  sessione.
- `msg.sh` e `ack.sh` cercano la finestra per nome sessione, nome del profilo
  e nome della finestra.
- Ogni `IDENTITY.md` riporta i comandi di messaggistica già compilati.

### Corretto
- `msg.sh` rifiuta i messaggi a sé stessi, crea `shared-context/` se manca e
  applica l'escaping JSON al testo.
- `ack.sh` rimuove il messaggio dall'inbox dopo la conferma.

## [1.8.0] — 2026-04-14 · `44bb066`

### Modificato
- Script e anime allineati al progetto maelstrom: ricerca delle finestre più
  robusta, mittente obbligatorio in ogni esempio di `msg.sh`, pattern di
  static review per il tester.

## [1.7.2] — 2026-04-13 · `e06c0d6`

### Modificato
- Al primo avvio della sessione gli agenti aspettano un comando esplicito
  invece di partire da soli.

## [1.7.1] — 2026-04-13 · `1ff8a4d`

### Aggiunto
- `agents/iterm.sh` per aprire le sessioni iTerm2 con colori distinti.

### Modificato
- Alessandra passa da revisore a implementatrice del frontend.
- Marwen diventa l'unico responsabile dei test, su tre livelli: unit, static
  review ed e2e.
- Tutte le anime notificano Alessio quando la loro coda è vuota.

## [1.7.0] — 2026-04-13 · `871c0f9`

### Aggiunto
- Inbox su file: ogni messaggio viene salvato in
  `shared-context/inbox/<destinatario>/`.

### Modificato
- In iTerm2 arriva una notifica di una sola riga, inviata in automatico.

## [1.6.2] — 2026-04-12 · `bad21e4`

### Documentazione
- README aggiornato con messaggistica, `ack.sh`, `launch.sh` e `setup.sh`.

## [1.6.1] — 2026-04-12 · `68e7201`

### Aggiunto
- `agents/launch.sh` per avviare la sessione di un agente.

## [1.6.0] — 2026-04-12 · `e425a39`

### Aggiunto
- `ack.sh` per confermare la ricezione di un messaggio.
- `MSG-LOG.jsonl`: log append-only con eventi `SENT` e `ACK`.

### Modificato
- `msg.sh` richiede il mittente e aggiunge a ogni messaggio intestazione, id e
  istruzioni per rispondere e confermare.

## [1.5.13] — 2026-04-10 · `823282e`

### Aggiunto
- `setup.sh`: riepilogo finale e prossimi passi.

### Corretto
- `setup.sh`: compatibilità con il bash 3.2 di macOS.

## [1.5.12] — 2026-04-10 · `41570c2`

### Aggiunto
- `setup.sh` copia HEARTBEAT, log di ruolo ed esempi.

## [1.5.11] — 2026-04-10 · `952a23f`

### Aggiunto
- `setup.sh` copia `SOUL.md` e `IDENTITY.md` adattandoli ai nomi scelti.

## [1.5.10] — 2026-04-10 · `6e3c60d`

### Aggiunto
- `setup.sh` genera `msg.sh` con i nomi degli agenti del progetto.

## [1.5.9] — 2026-04-10 · `4e96bce`

### Aggiunto
- `setup.sh` genera `CLAUDE.md`, `AGENTS.md`, `GEMINI.md` e `.gitignore`.

## [1.5.8] — 2026-04-10 · `42a2f39`

### Aggiunto
- `setup.sh` genera `shared-context/` con i dati del progetto.

## [1.5.7] — 2026-04-10 · `3a2bf29`

### Aggiunto
- `setup.sh`: validazione dell'input e creazione della directory di
  destinazione.

## [1.5.6] — 2026-04-10 · `7a98d9c`

### Aggiunto
- `setup.sh`: struttura dello script e raccolta dell'input.

## [1.5.5] — 2026-04-10 · `e7954de`

### Documentazione
- Piano di implementazione di `setup.sh`.

## [1.5.4] — 2026-04-10 · `63fe0fb`

### Documentazione
- Spec di design di `setup.sh`.

## [1.5.3] — 2026-04-10 · `c1eac2c`

### Aggiunto
- `msg.sh`: messaggi tra agenti recapitati nelle finestre iTerm2.
- Ogni anima spiega come delegare lavoro ai colleghi.

## [1.5.2] — 2026-04-10 · `fe68608`

### Aggiunto
- `.gitignore` con i pattern comuni.

## [1.5.1] — 2026-04-10 · `9cff580`

### Documentazione
- README riscritto in italiano, con i nomi degli agenti. Rimosso lo
  screenshot.

## [1.5.0] — 2026-04-10 · `9052880`

### Aggiunto
- Alessandra, UI/UX Specialist, tra Engineer e Tester: verifica le pagine con
  Playwright headless e le confronta con gli standard di mercato.

### Modificato
- Ogni agente ha un nome: Alessio (CEO), Stefano (Engineer), Walter
  (Product), Veronica (Marketing), Marwen (Tester).

## [1.4.1] — 2026-04-07 · `cf4d8ca`

### Documentazione
- README: passi di installazione semplificati per chi non è tecnico.

## [1.4.0] — 2026-04-07 · `4c4722d`

### Documentazione
- README: due percorsi di installazione (innesto in un progetto esistente o
  clone per un progetto nuovo) e struttura completa dei file.

### Corretto
- Percorso sbagliato di `.claude/agents` nel README.

## [1.3.0] — 2026-04-02 · `a7c7d72`

### Rimosso
- Workflow delle statistiche di traffico, spostato in un repo privato.

## [1.2.2] — 2026-04-01 · `662d3bb`

### Aggiunto
- Snapshot giornaliera del traffico del 2026-04-01.

## [1.2.1] — 2026-04-01 · `12dad0d`

### Documentazione
- Invito a lasciare una stella nel README.

## [1.2.0] — 2026-04-01 · `bc5a00f`

### Aggiunto
- Workflow per la snapshot giornaliera del traffico del repo.

## [1.1.2] — 2026-03-28 · `a75db59`

### Documentazione
- Screenshot aggiornato.

## [1.1.1] — 2026-03-28 · `6cea43e`

### Documentazione
- Screenshot dei cinque agenti e README rifinito.

## [1.1.0] — 2026-03-28 · `4616e0a`

### Documentazione
- README aggiornato.

## [1.0.0] — 2026-03-27 · `3880b8d`

### Aggiunto
- Prima versione: sistema a cinque agenti per AI coding tool (CEO, Engineer,
  Product, Marketing, Tester), ognuno con `SOUL.md`, `IDENTITY.md` e
  `HEARTBEAT.md`, più le configurazioni per Claude Code, Cursor, Copilot,
  Windsurf e Gemini CLI.
