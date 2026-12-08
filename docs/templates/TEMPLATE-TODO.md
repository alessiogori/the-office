# TODO: [Nome Implementazione]

**Data Creazione**: [YYYY-MM-DD]
**Ultima Modifica**: [YYYY-MM-DD]
**Stato**: [In Corso / Completato / In Attesa]
**Priorità**: [Alta / Media / Bassa]

---

## Obiettivo dell'Implementazione

Descrizione chiara e concisa di cosa si vuole implementare e perché.

## Contesto

Background e motivazioni per questa implementazione. Perché è necessaria? Quale problema risolve?

## Prerequisiti

- [ ] Prerequisito 1
- [ ] Prerequisito 2
- [ ] Prerequisito 3

## Task List

### Fase 1: Analisi e Planning
- [ ] Analizzare codice esistente
- [ ] Identificare dipendenze
- [ ] Definire struttura database (se necessario)
- [ ] Creare diagramma flusso (se necessario)
- [ ] Identificare test cases

### Fase 2: Implementazione script
- [ ] Creare/Modificare script
  - [ ] `agents/[script].sh` - [Descrizione]
- [ ] Creare/Modificare librerie
  - [ ] `agents/lib/[libreria].sh` - [Descrizione]
- [ ] Aggiornare `setup.sh` (se il bundle cambia)

### Fase 3: Dati e stato condiviso
- [ ] Aggiornare `catalog/roles.json` (se necessario)
- [ ] Definire i file toccati in `shared-context/` (scrittura atomica o append-only)
- [ ] Rispettare `OFFICE_SHARED_DIR`

### Fase 4: Compatibilità
- [ ] Verificare bash 3.2 (niente `declare -A`, `${var^^}`, `mapfile`)
- [ ] Forma ad argomenti equivalente per ogni percorso interattivo
- [ ] Errori in italiano su stderr, codici di uscita 1/2

### Fase 5: Testing
- [ ] Creare test bats
  - [ ] `tests/[file].bats` - [Descrizione test]
- [ ] Eseguire `./tests/run.sh`
- [ ] `bash -n` su ogni script modificato

### Fase 6: Documentazione
- [ ] Aggiornare CHANGELOG.md (versione X.Y.Z, mai `[Unreleased]`)
- [ ] Aggiornare `docs/tecnica/` e `docs/funzionale/`
- [ ] Rigenerare `docs/reference/catalogo-ruoli.md` se cambia il catalogo
- [ ] Allineare `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`

### Fase 7: Code Quality
- [ ] Code review
- [ ] Verificare commenti in italiano

### Fase 8: Finalizzazione
- [ ] Test finale in ambiente locale
- [ ] Preparare commit con tutte le modifiche
- [ ] Attendere approvazione utente per commit

## File da Modificare

### Nuovi File
- `[path/to/file]` - [Descrizione]

### File Esistenti da Modificare
- `[path/to/file]:[line]` - [Cosa modificare]

## Dipendenze

### Strumenti necessari
- **[strumento]**: [Versione e scopo]

### Variabili d'ambiente
- `OFFICE_[VAR]` - [Effetto]

## Stato condiviso

### File nuovi o modificati in `shared-context/`
- **File**: `[nome]`
  - Formato: [JSON / JSONL append-only / markdown]
  - Scrittore: [script]

## Rischi e Considerazioni

- **Rischio 1**: [Descrizione rischio e mitigazione]
- **Rischio 2**: [Descrizione rischio e mitigazione]

## Decisioni Tecniche

### Decisione 1: [Titolo]
- **Problema**: [Descrizione problema]
- **Opzioni considerate**:
  1. [Opzione A] - Pro: [...] / Contro: [...]
  2. [Opzione B] - Pro: [...] / Contro: [...]
- **Decisione**: [Opzione scelta]
- **Motivazione**: [Perché questa scelta]

## Note Implementazione

### [Data] - [Autore]
[Note o osservazioni durante l'implementazione]

### [Data] - [Autore]
[Note o osservazioni durante l'implementazione]

## Blocchi e Problemi Incontrati

### Problema 1
- **Descrizione**: [Cosa è successo]
- **Risoluzione**: [Come è stato risolto]
- **File coinvolti**: `[path]:[line]`

## Test Cases

### Test Case 1: [Descrizione]
- **Precondizioni**: [Setup necessario]
- **Input**: [Dati di test]
- **Expected Output**: [Risultato atteso]
- **Status**: [ ] Pass / [ ] Fail

### Test Case 2: [Descrizione]
- **Precondizioni**: [Setup necessario]
- **Input**: [Dati di test]
- **Expected Output**: [Risultato atteso]
- **Status**: [ ] Pass / [ ] Fail

## Verifica Finale

Prima di considerare completa l'implementazione:

- [ ] Tutti i task completati
- [ ] Tutti i test passano
- [ ] CHANGELOG.md aggiornato
- [ ] Documentazione aggiornata
- [ ] Commenti in italiano
- [ ] Compatibile bash 3.2
- [ ] Nessun warning o errore
- [ ] `OFFICE_SHARED_DIR` rispettata
- [ ] Approvazione utente ricevuta

## Commit Message Proposto

```
[Titolo breve del commit in italiano]

[Descrizione dettagliata delle modifiche]

- Modificato: [file1]
- Aggiunto: [file2]
- Rimosso: [file3]
```

## Post-Implementazione

### Follow-up Necessari
- [ ] [Task di follow-up 1]
- [ ] [Task di follow-up 2]

### Monitoring
- [ ] Monitorare log per errori
- [ ] Verificare la dashboard su un team reale

## Changelog TODO

| Data | Modifica | Autore |
|------|----------|--------|
| [YYYY-MM-DD] | Creazione documento | [Nome] |



