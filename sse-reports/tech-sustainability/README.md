# Branch tech-sustainability: interventi di sostenibilita' tecnica

Branch creato da `baseline`. Vincoli rispettati: Java 8 (`release 8`), Tomcat 9, `javax`, nessuna modifica al `pom.xml`.
Le misure per il report (Creedengo, JMH, JMeter, EnergiBridge) vanno rifatte su questo branch con gli stessi
parametri e lo stesso JDK della baseline e salvate qui, in sottocartelle con gli stessi nomi di `sse-reports/baseline`.

## Interventi sul codice

| # | Intervento | File | Strumento che lo misura |
|---|------------|------|-------------------------|
| 1 | Cache MyBatis `readOnly="true"` per Category, Product e Item: un hit restituisce l'oggetto in cache invece di deserializzarne una copia | `CategoryMapper.xml`, `ProductMapper.xml`, `ItemMapper.xml` | JMeter (pagine del catalogo nel load test), EnergiBridge |
| 2 | `OrderService.getOrder`: tolta la query `getInventoryQuantity` per ogni riga d'ordine (la quantita' arriva gia' da `getItem`) | `OrderService.java` | nessuno strumento comune: i piani JMeter della baseline non arrivano al dettaglio ordine (query in meno, motivata dal codice) |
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
- Strumenti identici alla baseline: stessi piani JMeter (`jmeter/*.jmx`), stessi benchmark JMH (`src/jmh`),
  stessi script EnergiBridge (`EnergieBridge/measure_energy.ps1` e `run_load.bat`). JMeter ed EnergiBridge restano
  su `http://localhost:8080` (i `.jmx` della baseline puntano li'); per gli strumenti dal browser si puo' usare
  anche `https://localhost:8443/jpetstore` (HTTP/2, certificato autofirmato da accettare nel browser; con il tunnel
  Cloudflare verso 8443 serve `--no-tls-verify`).
  Le misure originali in `sse-reports/baseline` restano invariate.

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

Comando per le misure vere (Windows, stesso JDK 21 della baseline):
```
.\jmh\run_jmh.ps1 CartBenchmark sse-reports\tech-sustainability\jmh -Rebuild
.\jmh\run_jmh.ps1 CartItemBenchmark sse-reports\tech-sustainability\jmh
.\jmh\run_jmh.ps1 OrderBenchmark sse-reports\tech-sustainability\jmh
```
Dopo una compilazione con il profilo `jmh`, per lanciare i test normali serve `mvnw clean test`
(altrimenti surefire trova le classi generate da JMH e fallisce).

## JMeter
Si usano gli stessi quattro piani della baseline (`load`, `stress`, `spike`, `soak`), senza modifiche, su `localhost:8080`.
I piani non inviano `Accept-Encoding`, quindi la compressione gzip non entra nei tempi JMeter: il suo effetto si vede
negli strumenti basati sul browser (GreenIT-Analysis, EcoIndex, Website Carbon).

## EnergiBridge
Stesso protocollo della baseline: `EnergieBridge/measure_energy.ps1` (5 corse, pausa di 180 s) con `run_load.bat`
(load test JMeter), vedi `EnergieBridge/README.md`. Per i CSV si passa `-Versione tech-sustainability` e
`-OutDir sse-reports\tech-sustainability\energiebridge`; i `.jtl` di `run_load.bat` finiscono comunque in
`C:\dev\jmeter-results\load-test\baseline-run<N>` (percorso fisso nello script della baseline).
`EnergieBridge/analyze_energy.py` calcola solo le statistiche dai CSV gia' raccolti, con lo stesso calcolo per
baseline e branch: non cambia il modo di misurare.
