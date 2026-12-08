# 02 — Integrazione del bundle in un progetto

## 1. Panoramica

Il bundle esportato non dipende da the-office: si copia nel progetto di destinazione seguendo l'`INTEGRAZIONE.md` generato sul team (`setup.sh:240`).

## 2. Attori e permessi

| Attore | Cosa fa |
|---|---|
| Operatore umano | Copia il bundle, integra `CLAUDE.md` se esiste, adatta `shared-context/` |

## 3. Flusso utente

```
Progetto nuovo o senza CLAUDE.md
   cp -R exports/acme-shop/. ~/Code/acme-shop/

Progetto con CLAUDE.md
   copia tutto tranne i file di configurazione
   → appendi la sezione agenti al CLAUDE.md esistente (comandi esatti in INTEGRAZIONE.md)
   → non sovrascrivere THESIS.md / ROADMAP.md / BRAND-GUIDE.md se il progetto ha già una visione

Poi
   cd ~/Code/acme-shop
   ./agents/dashboard.sh
   ./agents/iterm.sh all
```

## 4. Stati e transizioni

Non applicabile.

## 5. Comandi principali

| Comando | Effetto |
|---|---|
| `cat exports/<slug>/INTEGRAZIONE.md` | Istruzioni scritte sul team |
| `cp -R exports/<slug>/. <progetto>/` | Integrazione su progetto senza `CLAUDE.md` |

## 6. Schermate e output

`INTEGRAZIONE.md`: sezioni "Se il progetto è nuovo o non ha un CLAUDE.md", "Se il progetto ha già un CLAUDE.md", "Cosa stai copiando", "Il team", "Dopo l'integrazione", "Requisiti".

## 7. Dati

```
exports/acme-shop/
├── INTEGRAZIONE.md
├── CLAUDE.md, AGENTS.md, GEMINI.md     generati dal team
├── .claude/settings.json               hook di stato registrati
├── agents/  lib/ _authoring/ claude-hooks/ <id>/ *.sh
├── catalog/ roles.json, templates/
├── shared-context/ TEAM.json, THESIS/ROADMAP/BRAND-GUIDE, inbox/, queues/
└── docs/sessions/
```

## 8. Configurazione

`.claude/settings.json` del progetto: se esiste già viene integrato dal setup (solo in installazione diretta); in caso di copia manuale va fuso a mano con quello del bundle.

## 9. Notifiche e log

Nessuna.

## 10. Edge case e regole di business

- `catalog/souls/` non è nel bundle: chi viene assunto dopo riceve l'anima al primo avvio.
- `.claude/commands/` di questo repo non è nel bundle.
- Progetti generati prima della 1.14.3: gli hook di stato vanno registrati a mano ([tecnica/05](../tecnica/05-runtime-hook.md)).
