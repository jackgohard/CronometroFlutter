# Cronometro
**Autore:** Jacopo Rigo

## Descrizione del progetto
**Cronometro** è un'applicazione Flutter che implementa un cronometro con precisione al decimo di secondo.  
Il progetto utilizza una **pipeline di due Stream** che comunicano tra loro per gestire il flusso temporale.

### Funzionalità principali
- Avvio, stop e reset del cronometro
- Pausa e ripresa del conteggio
- Visualizzazione del tempo in formato **MM:SS.d** (minuti:secondi.decimi)
- Feedback visivo dello stato (PRONTO, IN CORSO, IN PAUSA)

## Controlli dell'app
- **Pulsante verde (START):** Avvia il cronometro da 00:00.0
- **Pulsante rosso (STOP):** Ferma il cronometro
**Pulsante blu (RESET):** Resetta e torna allo stato iniziale
- **Pulsante arancione (PAUSE/RESUME):** Mette in pausa o riprende (attivo solo durante il conteggio)

---

## Scelte di sviluppo e motivazioni
**Architettura con due Stream:**  
primo Stream (tickStream) genera eventi ogni 100 millisecondi per garantire precisione al decimo di secondo; secondo Stream (secStream) riceve i tick, li elabora e comunica i secondi trascorsi, creando una pipeline di comunicazione tra stream.

**Gestione dello stato:**  
utilizzo di `StatefulWidget` per gestire le variabili (`totalSeconds`, `paused`, `buttonState`) che controllano il comportamento del cronometro. Il pulsante principale passa tra tre stati (START → STOP → RESET).

**Struttura del codice:**  
helper methods come `_getStatusColor()`, `_getMainButtonIcon()` e `_buildControlButton()` rendono il codice più leggibile e riutilizzabile, evitando duplicazioni. Tutti gli stream vengono chiusi nel metodo `dispose()` per evitare memory leak.

---

## Note tecniche
### Precisione del cronometro
Il cronometro aggiorna l'interfaccia ogni 100ms.

### Pipeline degli Stream
Anche se l'aggiornamento dell'UI avviene già ad ogni tick, il secondo stream rispetta la consegna di creare una comunicazione tra stream.