# 05 — Messaggistica tra agenti

## 1. Panoramica

Gli agenti si scambiano messaggi tramite file: un log append-only, un'inbox per persona e, se disponibile, la consegna nella finestra iTerm2 del destinatario. La conferma di ricezione (ACK) distingue un messaggio ignorato da uno in lavorazione.

## 2. Attori e permessi

| Attore | Cosa fa |
|---|---|
| Mittente (qualunque persona del team) | `msg.sh` |
| Destinatario | Legge l'inbox, conferma con `ack.sh` **prima** di rispondere |
| Coordinatore | Usa log e ACK per vedere chi ha preso in carico cosa |

Solo il destinatario può confermare un messaggio.

## 3. Flusso utente

```
./agents/msg.sh giulia marco "Progetta lo schema del catalogo ricambi"
   ├─ MSG-LOG.jsonl  ← SENT msg-20260816-120000-giumar
   ├─ inbox/marco/msg-20260816-120000-giumar.md
   └─ finestra iTerm2 "Marco" ← notifica con l'id e il percorso del file

./agents/ack.sh msg-20260816-120000-giumar marco
   ├─ MSG-LOG.jsonl  ← ACK
   ├─ inbox/marco/<msg-id>.md rimosso
   └─ finestra "Giulia" ← notifica di conferma

./agents/msg.sh marco giulia "Schema pronto"
```

## 4. Stati e transizioni

```
SENT ──(ack.sh dal destinatario)──▶ ACK
```

Un messaggio già confermato non genera un secondo ACK.

## 5. Comandi principali

| Comando | Effetto |
|---|---|
| `./agents/msg.sh <mitt> <dest> "<testo>"` | Invia |
| `./agents/ack.sh <msg-id> <id>` | Conferma (id del messaggio scritto per intero) |
| `OFFICE_NO_ITERM=1 ./agents/msg.sh …` | Solo log e inbox |

## 6. Schermate e output

File inbox con intestazione (Da, A, Timestamp, ID), testo e i comandi pronti per rispondere e confermare. Formato in [tecnica/03](../tecnica/03-stato-condiviso.md#inboxidmsg-idmd).

## 7. Dati

`shared-context/MSG-LOG.jsonl` (append-only, mai riscritto), `shared-context/inbox/<id>/`.

## 8. Configurazione

`OFFICE_NO_ITERM` salta la consegna in finestra. La finestra si trova per nome di sessione, impostato da `iterm.sh` dal manifest.

## 9. Notifiche e log

Notifiche nella finestra iTerm2 del destinatario (invio) e del mittente (ACK). Storia completa interrogabile con `grep`/`jq` su `MSG-LOG.jsonl`.

## 10. Edge case e regole di business

- Mittente obbligatorio: un messaggio anonimo non si può confermare.
- Mittente e destinatario non possono coincidere.
- Id fuori dal manifest → codice 1 con l'elenco degli id validi.
- Finestra del destinatario non trovata → codice 1, ma il messaggio è già salvato in log e inbox: nessuna perdita.
- Due invii nello stesso secondo: suffisso `-2`, `-3`…
- L'id in `ack.sh` è confrontato letteralmente, non come pattern.
- Nomi con virgolette o apici non rompono né il JSON né l'AppleScript.
