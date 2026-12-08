# 07 — Anime e identità

## Due file, due scopi

| | `IDENTITY.md` | `SOUL.md` |
|---|---|---|
| Risponde a | Cosa posso toccare? | Come ragiono? |
| Origine | Generato da `roster_generate_person` (`agents/lib/roster.sh:157`) | `catalog/souls/<slug>.md` oppure scritto al primo avvio |
| Contenuto | Missione, `can`/`cannot`, collaboratori, comandi con l'id | Principi operativi, rifiuti, tono, attrito |
| Requisito | **Prevedibile**: uguale a parità di ruolo | **Specifico**: calato sul progetto |

## Origine di `SOUL.md`

```
roster_generate_person
   ├─ catalog/souls/<slug>.md esiste? → copiata con i segnaposto sostituiti   roster.sh:283
   └─ altrimenti nessun SOUL.md, solo ROLE-BRIEF.md                         roster.sh:252
                    │
                    ▼
launch.sh <id>  →  prompt: "Se SOUL.md non esiste, scrivilo seguendo
                   agents/_authoring/SOUL-AUTHORING.md e ROLE-BRIEF.md"     launch.sh:41
```

Fonti lette dall'agente per scrivere l'anima:

| File | Contenuto |
|---|---|
| `<folder>/ROLE-BRIEF.md` | Missione, confini, attrito |
| `agents/_authoring/SOUL-AUTHORING.md` | Regole di scrittura |
| `shared-context/THESIS.md` | Cosa crede il progetto |
| `shared-context/BRAND-GUIDE.md` | Come suona |

Anime scritte in catalogo: 6 (`ceo`, `engineer`, `product`, `marketing`, `uiux`, `tester`); le altre 30 nascono al primo avvio. Costo al setup: zero chiamate al modello. Nei bundle `catalog/souls/` non è distribuito: chi viene assunto dopo il setup riceve sempre l'anima al primo avvio.

`SOUL.md` non viene mai rigenerato: il passo di authoring scatta solo se il file manca. Per rifarla: cancellarla e riavviare l'agente.

## Struttura di un'anima

| Sezione | Contenuto |
|---|---|
| Chi sei | 2-3 frasi: mestiere e atteggiamento |
| Comportamento all'avvio | Leggi SOUL e IDENTITY, un solo messaggio di ready, poi fermo |
| Come pensi | 4-6 principi operativi concreti |
| Cosa rifiuti | 3-5 righe, **obbligatoria**, con l'alternativa |
| Come comunichi | Come suona una brutta notizia |
| Con chi litighi | Il `tension` del ruolo, espanso |

Regole pratiche: 40-80 righe; seconda persona singolare al presente; niente permessi (stanno in `IDENTITY.md`); tono da `BRAND-GUIDE.md`. Riferimenti di stile: `catalog/souls/tester.md`, `catalog/souls/uiux.md`.

| Non funziona | Funziona |
|---|---|
| "Credi nella qualità" | "Un bug senza passi di riproduzione non è un bug report" |
| "Sei attento alla sicurezza" | "Blocchi il rilascio se trovi un segreto nel codice, anche a un'ora dalla scadenza" |

## Segnaposto

| Segnaposto | Diventa |
|---|---|
| `__AGENT_NAME__` | Nome della persona |
| `__AGENT_ID__` | Id usato nei comandi |
| `__ROLE_LABEL__` | Etichetta del ruolo |

Gli altri agenti si citano **per ruolo**, mai per nome (`./agents/msg.sh __AGENT_ID__ <tester> "…"`, "il Product Manager"): i nomi cambiano da progetto a progetto.

## Allineamento

`catalog/SOUL-AUTHORING.md` (sorgente distribuita da `setup.sh:703`) e `agents/_authoring/SOUL-AUTHORING.md` (percorso letto dagli agenti) sono lo stesso testo: modificarne uno richiede di allineare l'altro.
