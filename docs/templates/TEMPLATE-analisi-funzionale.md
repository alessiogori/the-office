# Analisi Funzionale: [Nome Funzionalità]

**Data Creazione**: [YYYY-MM-DD]
**Ultima Modifica**: [YYYY-MM-DD]
**Autore**: [Nome o Claude Code]
**Versione**: 1.0

---

## Panoramica

Descrizione breve e concisa della funzionalità (2-3 frasi).

## Obiettivo

Qual è lo scopo principale di questa funzionalità? Quale problema risolve?

## Attori Coinvolti

Quali ruoli/utenti interagiscono con questa funzionalità?

- **Utente umano (operatore)**: [Descrizione interazione: wizard, comandi, dashboard]
- **Agente coordinatore**: [Descrizione interazione]
- **Agente di ruolo** (`<slug>` del catalogo): [Descrizione interazione]
- **Hook Claude Code**: [Se coinvolti: `agents/claude-hooks/`]

## Flusso Funzionale

Descrizione step-by-step del flusso:

1. **Step 1**: [Descrizione]
   - Input: [Dati in ingresso]
   - Output: [Risultato]
   - Validazioni: [Controlli effettuati]

2. **Step 2**: [Descrizione]
   - Input: [Dati in ingresso]
   - Output: [Risultato]
   - Validazioni: [Controlli effettuati]

## Componenti Tecnici

### Script
- `agents/[script].sh:[line]` - [Descrizione]
- `setup.sh:[line]` - [Descrizione]

### Librerie
- `agents/lib/[team|roster|runtime|tui].sh:[line]` - [Funzione e scopo]

### Dati
- `catalog/roles.json` - [Campi del ruolo coinvolti]
- `catalog/templates/[template].md` - [Template usato]

### Hook
- `agents/claude-hooks/[hook].sh:[line]` - [Descrizione]

## Stato condiviso

### File coinvolti in `shared-context/`

**File: `[TEAM.json | AGENT-STATUS.json | MSG-LOG.jsonl | inbox/<id>/ | queues/<id>.json | run/<id>.pid]`**
- **Campi rilevanti**:
  - `[campo]`: [Descrizione e tipo]
- **Scrittura**: [atomica via temporaneo + `os.replace` / append-only]

### Esempio

```json
[Esempio di contenuto]
```

## Validazioni e Business Rules

1. **Regola 1**: [Descrizione]
   - Implementata in: `[file_path]:[line]`

2. **Regola 2**: [Descrizione]
   - Implementata in: `[file_path]:[line]`

## Stati e Transizioni

Se la funzionalità coinvolge stati:

- **Stato iniziale**: [Nome]
- **Stati intermedi**: [Lista]
- **Stato finale**: [Nome]
- **Eventi trigger**: [Lista eventi che causano transizioni]

## Configurazioni

### File di Configurazione
- `[file di config di setup.sh / .claude/settings.json]` - [Parametro e descrizione]

### Variabili Ambiente
- `OFFICE_[VAR]` - [Descrizione e uso]

## Confini e Autorizzazioni

Quali confini di ruolo sono coinvolti?

- **Ruolo**: `[slug]`
  - `can` / `cannot` rilevanti: [Lista]
  - Definito in: `catalog/roles.json`

## Dipendenze

### Strumenti esterni
- **[python3 | gum | osascript/iTerm2 | claude]**: [Come viene utilizzato]

## Testing

### Test bats
- `tests/[file].bats` - [Descrizione test]

### Test Cases Critici
1. [Scenario di test importante]
2. [Scenario di test importante]

## Edge Cases e Limitazioni

- **Edge Case 1**: [Descrizione e gestione]
- **Edge Case 2**: [Descrizione e gestione]
- **Limitazione 1**: [Descrizione]

## Log e Monitoring

Dove vengono loggati gli eventi di questa funzionalità?

- Log in: `[descrizione posizione log]`
- Livelli log: [Error, Warning, Info, etc.]

## Miglioramenti Futuri

Lista di possibili miglioramenti o refactoring:

1. [Miglioramento proposto]
2. [Miglioramento proposto]

## Note Aggiuntive

Qualsiasi altra informazione rilevante che non rientra nelle sezioni precedenti.

## Changelog Documentazione

| Data | Versione | Modifiche |
|------|----------|-----------|
| [YYYY-MM-DD] | 1.0 | Creazione documento iniziale |



