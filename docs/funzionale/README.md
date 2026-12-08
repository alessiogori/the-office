# Analisi funzionale — the-office

Una scheda per macro-area d'uso: cosa fa l'utente (o l'agente), con quali comandi, quali file produce, quali stati attraversa.

Per il dettaglio tecnico (script, librerie, righe di codice) vedi [`../tecnica`](../tecnica/README.md). Per il catalogo dei ruoli vedi [`../reference/catalogo-ruoli.md`](../reference/catalogo-ruoli.md).

## Indice per modulo

| # | File | Modulo |
|---|---|---|
| 01 | [Composizione del team](01-composizione-team.md) | Wizard `setup.sh` e config JSON: dal catalogo al bundle |
| 02 | [Integrazione del bundle](02-integrazione-bundle.md) | Innestare l'export in un progetto, con o senza `CLAUDE.md` |
| 03 | [Assunzione](03-assunzione.md) | `hire.sh`: aggiungere una persona a un team esistente |
| 04 | [Avvio degli agenti](04-avvio-agenti.md) | `launch.sh`, `iterm.sh`, una sessione per agente |
| 05 | [Messaggistica](05-messaggistica.md) | `msg.sh`, `ack.sh`, inbox e log |
| 06 | [Stato e code](06-stato-code.md) | `setstatus.sh`, `with-status.sh`, `qtask.sh`, hook automatici |
| 07 | [Dashboard](07-dashboard.md) | `dashboard.sh`, `live-dashboard.sh` |
| 08 | [Estendere il catalogo](08-estendere-catalogo.md) | Nuove figure in `catalog/roles.json` |

## Glossario sintetico

| Termine | Significato |
|---|---|
| **Catalogo** | `catalog/roles.json`: le 36 figure possibili |
| **Manifest** | `shared-context/TEAM.json`: chi c'è davvero nel progetto |
| **Ruolo / slug** | Voce del catalogo (`backend`, `tester`, …) |
| **Persona / id** | Membro del team; id = nome normalizzato (`Niccolò` → `niccolo`) |
| **Coordinatore** | Ruolo con `coordinator: true`; sempre la prima persona del team |
| **Bundle** | Export autonomo in `exports/<slug>/` prodotto da `setup.sh` |
| **IDENTITY.md** | Confini dell'agente, generati dal ruolo |
| **SOUL.md** | Modo di pensare dell'agente, scritto (in catalogo o al primo avvio) |
| **Tension** | Contro chi spinge un ruolo e su cosa: l'attrito progettato |
| **ACK** | Conferma di ricezione di un messaggio |
| **Stato** | `WORKING`, `IDLE`, `STANDBY` |

## Convenzioni di scheda

Ogni scheda segue lo schema a 10 punti di flow, adattato a un sistema senza interfaccia web (le "rotte" sono comandi, le "viste" sono schermate e output, le "tabelle DB" sono file in `shared-context/`):

1. **Panoramica** — cosa fa il modulo, perché esiste.
2. **Attori e permessi** — chi lo usa e con quali limiti.
3. **Flusso utente** — passo per passo.
4. **Stati e transizioni** (dove applicabile).
5. **Comandi principali** — script e opzioni.
6. **Schermate e output** — schermate `gum`, finestre, file prodotti.
7. **Dati** — file coinvolti.
8. **Configurazione** — variabili d'ambiente, file di config.
9. **Notifiche e log**.
10. **Edge case e regole di business**.

## Aggiornamento

Quando cambia il comportamento di un comando, aggiornare la scheda relativa. Le guide precedenti restano in [`../archivio/deprecati/`](../archivio/deprecati/) per ricostruire la storia delle decisioni. Per una nuova analisi usare [`../templates/TEMPLATE-analisi-funzionale.md`](../templates/TEMPLATE-analisi-funzionale.md).
