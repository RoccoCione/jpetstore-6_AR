# Branch tech-sustainability: interventi di sostenibilita' tecnica

Branch creato da `baseline`. Vincoli rispettati: Java 8 (`release 8`), Tomcat 9, `javax`, nessuna modifica al `pom.xml`.
Le misure per il report (Creedengo, JMH, JMeter, EnergiBridge) vanno rifatte su questo branch con gli stessi
parametri e lo stesso JDK della baseline e salvate qui, in sottocartelle con gli stessi nomi di `sse-reports/baseline`.

## Interventi sul codice

| # | Intervento | File | Strumento che lo misura |
|---|------------|------|-------------------------|
| 1 | Cache MyBatis `readOnly="true"` per Category, Product e Item: un hit restituisce l'oggetto in cache invece di deserializzarne una copia | `CategoryMapper.xml`, `ProductMapper.xml`, `ItemMapper.xml` | JMH `CacheHitBenchmark`, JMeter (pagine del catalogo), EnergiBridge |
| 2 | `OrderService.getOrder`: tolta la query `getInventoryQuantity` per ogni riga d'ordine (la quantita' arriva gia' da `getItem`) | `OrderService.java` | JMeter `checkout_test_jpetstore.jmx` (Dettaglio ordine) |
| 3 | `Cart.getSubTotal` somma i totali gia' calcolati da `CartItem` (niente stream, niente moltiplicazione per riga) | `Cart.java` | JMH `CartBenchmark.subTotal`, `OrderBenchmark.initOrder` |
| 4 | Creedengo GCI82 (`final` su parametri e variabili locali), GCI76 (liste costanti dei controller non piu' static), GCI67 (`++quantity`) | `src/main/java` | Creedengo/SonarQube |
| 5 | Sonar S6813: constructor injection nei controller; `Optional` e lambda sostituiti da null check e cicli nei metodi chiamati a ogni richiesta | controller, `AccountService`, `CartItem`, `LineItem` | Creedengo/SonarQube |
| 6 | Creedengo GCI82 rimasti dopo il punto 4 (4 parametri di `newOrder`, variabile del ciclo di `searchProductList`) | `OrderController.java`, `CatalogService.java` | Creedengo/SonarQube |
| 7 | `CartController.addItemToCart`: tolta la chiamata `isItemInStock` (la disponibilita' si ricava da `item.getQuantity()`, letta da `getItem` con la join su INVENTORY); un itemId inesistente da' la pagina di errore invece di un'eccezione | `CartController.java` | JMeter (`/cart/addItem` e' nel load test), EnergiBridge |
| 8 | Bug: un articolo portato a quantita' 0 restava nella mappa del carrello e, riaggiunto, incrementava un articolo non visibile | `CartController.java` | test (`CartControllerTest`) |
| 9 | Sonar Web sulle JSP (56 issue dell'export Creedengo della baseline): label associate ai campi (43), `<th>` nelle tabelle dei form (7), `<font>` sostituiti da CSS (4), `lang` in `index.html`/`help.html` (2) | `src/main/webapp` | Creedengo/SonarQube |

Atteso su Creedengo/SonarQube: le 189 issue della baseline (`sse-reports/baseline/creedengo/issues-baseline.csv`)
dovrebbero scendere a 0. Da verificare con una nuova analisi, esportata in `creedengo/issues-tech-sustainability.csv`.

## Quando rifare le misure
Solo dopo aver unito su questo branch le modifiche dei colleghi (stesso `pom.xml`, Java 8, Tomcat 9, `javax`):
il confronto before/after va fatto sul codice finale. Checklist:
- JDK: **Temurin 21.0.13** (`C:\Program Files\Eclipse Adoptium\jdk-21.0.13.10002-hotspot`), lo stesso della baseline.
  Controllare `java -version` nella shell: IntelliJ puo' impostare un altro JDK (es. OpenJDK 21.0.2).
- Nei comandi Maven aggiungere `-Dlicense.skip=true`: altrimenti `license:format` aggiunge l'intestazione Apache
  a script e `metadata.txt` (anche a quelli di `sse-reports/baseline`).
- EnergiBridge: registrare e avviare il driver `rapl` da PowerShell amministratore (vedi `EnergieBridge/README.md`).
- Creedengo: avviare Docker/SonarQube.
- La baseline rimisurata con lo stesso protocollo va in `sse-reports/tech-sustainability/baseline-rerun/<strumento>/`;
  le misure originali in `sse-reports/baseline` restano invariate.

Nota su CartItem: una prima versione usava `BigDecimal.valueOf(quantity)`; con JMH risultava piu' lenta
(`incrementQuantity` da ~6,6 a ~11 ns/op), quindi e' stato mantenuto `new BigDecimal(quantity)`. Su CartItem
l'intervento e' solo di qualita' (Creedengo), con prestazioni invariate.

## Prova JMH indicativa (container Linux, JDK 21, `-f 2 -wi 5 -i 5`)
Non sono numeri da report (macchina diversa, iterazioni ridotte): servono solo a confermare la direzione.

| Benchmark | baseline | tech-sustainability |
|-----------|----------|---------------------|
| CartBenchmark.subTotal (1 item) | 0,046 us/op | 0,009 us/op |
| CartBenchmark.subTotal (1000 item) | 13,06 us/op | 7,33 us/op |
| OrderBenchmark.initOrder (10 item) | 0,446 us/op | 0,321 us/op |
| OrderBenchmark.initOrder (100 item) | 2,99 us/op | 2,86 us/op |
| CartItemBenchmark.incrementQuantity | 6,7 ns/op | 6,4 ns/op |
| CacheHitBenchmark, hit lista di 5 Item | readWrite 20,1 us/op | readOnly 0,002 us/op |

Comando per le misure vere (Windows, stesso JDK 21 della baseline):
```
.\jmh\run_jmh.ps1 CartBenchmark sse-reports\tech-sustainability\jmh -Rebuild
.\jmh\run_jmh.ps1 CartItemBenchmark sse-reports\tech-sustainability\jmh
.\jmh\run_jmh.ps1 OrderBenchmark sse-reports\tech-sustainability\jmh
.\jmh\run_jmh.ps1 CacheHitBenchmark sse-reports\tech-sustainability\jmh
```
`CacheHitBenchmark` contiene entrambe le configurazioni, quindi basta eseguirlo una volta.
Dopo una compilazione con il profilo `jmh`, per lanciare i test normali serve `mvnw clean test`
(altrimenti surefire trova le classi generate da JMH e fallisce).

## JMeter: nuovo scenario di checkout
`jmeter/checkout_test_jpetstore.jmx` ripete il percorso del load test e aggiunge l'acquisto completo: form ordine,
dati di pagamento, conferma (con estrazione di `orderId`), dettaglio ordine e lista ordini, con un'asserzione per
ogni pagina. Thread, ramp-up e durata si passano da riga di comando (default 30, 30 s, 120 s):
```
jmeter -n -t checkout_test_jpetstore.jmx -Jthreads=30 -Jrampup=30 -Jduration=120 -l results.jtl
```
Provato su Tomcat 9 con 5 thread per 30 s: 272 richieste, 0 errori. Va eseguito su baseline e su questo branch
riavviando il backend prima di ogni corsa (ogni ordine viene scritto nel database HSQLDB in memoria).

## EnergiBridge
Vedi `EnergieBridge/README.md`: warm-up non misurato, misura a vuoto prima di ogni corsa, 10 corse, log delle corse e
`analyze_energy.py` per statistiche e confronto. Per un confronto corretto anche la baseline va rimisurata con lo
stesso protocollo, nella stessa sessione.
