README.md
# Archivio Report Sperimentali (`sse-reports`)

Questa directory raccoglie tutti gli artefatti prodotti dagli strumenti di analisi della sostenibilità nelle due fasi sperimentali del progetto `jpetstore-6_AR`:

* **`baseline/`**: misurazioni eseguite sullo stato iniziale del sistema (branch `baseline`).
* **`sse-improvements/`**: misurazioni ripetute nelle stesse condizioni dopo gli interventi correttivi (branch `sse-improvements`).

## Mappa dei Tool, Script e Output

| Goal | Tool | Dove si trovano script / configurazioni | Come si avvia | Cartella output in `sse-reports/<versione>/` |
| :--- | :--- | :--- | :--- | :--- |
| **G1** | **Creedengo** | Istanza locale SonarQube (profilo Java) | Analisi statica Maven (`mvn sonar:sonar`) su `src/main/java` | `creedengo/` (screenshot dashboard + export CSV) |
| **G2** | **JMeter** | `/jmeter/*.jmx` e `test_data_jpetstore.csv` | Apache JMeter 5.6.3 su app avviata in locale (`localhost:8080`) | `jmeter/` (report HTML compressi + `summary_aggregato.csv`) |
| **G2** | **JMH** | `/src/jmh/` e `/jmh/run_jmh.ps1` | Esecuzione script PowerShell `jmh/run_jmh.ps1` con Java 21 | `jmh/<BenchmarkClass>/` (`jmh.log`, `results.json`, `metadata.txt`) |
| **G3** | **GreenIT-Analysis** | Estensione browser (DevTools, *Disable cache* attivo) | Scansione manuale delle 11 viste applicative su `localhost:8080/jpetstore` | `greenIT-Analysis/` (screenshot report EcoIndex e best practice) |
| **G3** | **EcoIndex** | Servizio web EcoIndex + tunnel Cloudflare | Esposizione temporanea via `trycloudflare.com` delle 7 viste pubbliche | `ecoIndex/` (screenshot punteggio, DOM, richieste, impronta) |
| **G3** | **Website Carbon** | Servizio web Website Carbon + tunnel Cloudflare | Scansione delle 7 viste pubbliche tramite URL tunnel HTTPS | `websiteCarbon/` (screenshot classe energetica e $gCO_2$ per visita) |
| **G4** | **EnergiBridge** | `/EnergieBridge/measure_energy.ps1` e `run_load.bat` | PowerShell come Amministratore (servizio `rapl` attivo) + rete elettrica | `energiebridge/` (`run1..5.csv`, `metadata.txt`, `summary_*.csv`) |
| **G5** | **FOSSA** | Integrazione GitHub App / CLI su `pom.xml` | Scansione automatica delle dipendenze dirette e transitive (Apache 2.0) | `fossa/` (screenshot dashboard compliance e stato licenze) |
| **G6** | **GUIDO** | Container Docker locali (`3000`, `5001`, `5004`, `5005`) | Analisi storica su `mybatis/jpetstore-6` + *Culture Inspector* | `guido/` (screenshot Chatbot/Inspector, `results_0.csv`, `alberi.txt`, `percorsi.txt`) |

## Note sulla riproducibilità

* Tutte le misure prestazionali ed energetiche sono state acquisite sulla medesima postazione collegata alla rete elettrica (Intel Core i5-11400H, 15,6 GiB RAM, Windows 11, Java 21 Temurin) con database HSQLDB in memoria inizializzato ad ogni avvio.