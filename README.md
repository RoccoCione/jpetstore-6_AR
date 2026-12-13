# 🌱 JPetStore 6 — versione SSE

## 📌 Panoramica

Questo repository contiene **JPetStore 6**, l'applicazione web di esempio di MyBatis 3 e Spring MVC, estesa nell'ambito del corso di **Sustainable Software Engineering (SSE)** dell'Università di Salerno.

Il progetto nasce come fork del repository originale [mybatis/jpetstore-6](https://github.com/mybatis/jpetstore-6): tutto il merito dell'applicazione va ai suoi autori. Per la descrizione dell'applicazione, le tecnologie usate e le istruzioni complete di avvio si rimanda al **[README originale](https://github.com/mybatis/jpetstore-6/blob/master/README.md)**.

L'obiettivo del nostro lavoro è **valutare e migliorare la sostenibilità** dell'applicazione nelle sue quattro dimensioni (tecnica, ambientale, economica e sociale), con gli strumenti presentati durante il corso e con un approccio **before/after**: si misura la versione originale, si interviene sul codice e si misura di nuovo nelle stesse condizioni.

**Gruppo:** Rocco Cione, Aniello Giamundo, Simone Petti.

---

## 🗂️ Struttura del repository

### Branch

```
├─ master             # codice originale di mybatis/jpetstore-6, al momento del fork
├─ baseline           # versione di riferimento (before): codice originale + strumenti di misura
├─ sse-improvements   # versione migliorata (after): tutti gli interventi di sostenibilità
└─ upgrade-spring     # branch di verifica per le vulnerabilità segnalate da FOSSA (non integrato)
```

- **`master`** resta identico al repository originale al momento del fork, come riferimento.
- **`baseline`** contiene il codice originale insieme agli artefatti necessari alle misure (piani JMeter, benchmark JMH, script EnergiBridge) e ai risultati della prima analisi. È **congelato**: non viene più modificato.
- **`sse-improvements`** raccoglie, tramite Pull Request, le modifiche dei branch di lavoro tematici e i risultati delle analisi ripetute.
- **`upgrade-spring`** porta Spring Framework a 7.0, Java a 17 e Tomcat a 11 per correggere le vulnerabilità segnalate da FOSSA. È stato tenuto separato perché è un cambiamento troppo invasivo per un confronto before/after equo (vedi [FOSSA](#-fossa)).

Le regole di collaborazione (branch, commit, Pull Request, revisione) sono descritte in [`CONTRIBUTING.md`](CONTRIBUTING.md).

### Cartelle aggiunte

```
├─ jmeter/            # piani di test JMeter (.jmx) e dataset di input
├─ src/jmh/           # microbenchmark JMH (Cart, CartItem, Order)
├─ jmh/               # script run_jmh.ps1 per eseguire i benchmark e salvarne i risultati
├─ EnergieBridge/     # script per la misura energetica e per l'analisi dei CSV (vedi il suo README)
└─ sse-reports/       # tutti i risultati delle analisi
   ├─ baseline/
   └─ sse-improvements/
```

Dentro `sse-reports/<versione>/` c'è una sottocartella per ogni strumento (`creedengo`, `jmeter`, `jmh`, `energiebridge`, `greenIT-Analysis`, `ecoIndex`, `websiteCarbon`, `fossa`, `guido`) con screenshot, file CSV, log e report, così che ogni analisi sia **tracciabile e ripetibile**. GUIDO compare solo in `baseline`, perché analizza la storia del repository originale e non prevede un confronto before/after.

---

## 🧰 Strumenti di sostenibilità

Gli strumenti sono ordinati per dimensione di sostenibilità e per obiettivo (G1–G6), come nel report tecnico.

### ⚙️ Sostenibilità tecnica

#### ✅ Creedengo (plugin di SonarQube) — G1

Creedengo è un plugin di **analisi statica** che individua nel codice Java i *pattern* di programmazione **poco efficienti dal punto di vista energetico**, ad esempio:

* variabili mutabili che potrebbero essere `final`;
* uso di collezioni statiche;
* scelte di scrittura ripetitive o poco efficienti nei cicli.

Viene eseguito su un'istanza **locale di SonarQube**. Le segnalazioni vengono classificate come *true positive* (e corrette) o *falsi positivi* (marcati come tali, con una motivazione).

#### 🧪 Apache JMeter — G2 (livello di sistema)

JMeter misura il **comportamento dell'applicazione sotto carico**: tempi di risposta, *throughput*, percentili e percentuale di errori. Sono stati definiti quattro test, ciascuno in un file `.jmx` della cartella `jmeter/`:

* **Load test**: carico sostenuto ma realistico.
* **Stress test**: carico a gradini, da 100 a 1000 thread, fino alla saturazione.
* **Spike test**: aumento improvviso delle richieste, con fasi di base, picco e recupero.
* **Soak test**: carico prolungato, per verificare la stabilità nel tempo.

Ogni test è ripetuto più volte; i report HTML sono archiviati come `.zip` e riassunti in `summary_aggregato.csv`.

#### 🚀 JMH — G2 (livello di componente)

JMH (*Java Microbenchmark Harness*) misura il **costo di singole operazioni**, isolate dal resto dell'applicazione. I benchmark riguardano le classi del percorso d'acquisto (`Cart`, `CartItem`, `Order`) e si trovano in `src/jmh`, separati dal codice dell'applicazione.

```powershell
.\jmh\run_jmh.ps1 CartBenchmark sse-reports\baseline\jmh
```

### 🌍 Sostenibilità ambientale

#### 🍃 GreenIT-Analysis, EcoIndex e Website Carbon — G3

Questi tre strumenti stimano l'**impatto ambientale delle pagine web** viste dall'utente:

* **GreenIT-Analysis**: estensione del browser che calcola il punteggio EcoIndex e verifica le *best practice* di eco-design web. È l'unico dei tre che analizza anche le pagine che richiedono il login.
* **EcoIndex**: piattaforma online che assegna a ogni pagina un punteggio da 0 a 100 (classi da A a G) a partire da peso trasferito, complessità del DOM e numero di richieste.
* **Website Carbon**: stima i grammi di CO₂ emessi per visita e verifica se il dominio usa energia rinnovabile.

EcoIndex e Website Carbon raggiungono l'applicazione locale tramite un tunnel HTTPS temporaneo.

#### ⚡ EnergiBridge — G4

EnergiBridge misura l'**energia consumata dalla CPU** mentre l'applicazione risponde al load test JMeter. Ogni versione viene misurata con **cinque corse**, separate da alcuni minuti di pausa; lo script `EnergieBridge/analyze_energy.py` calcola le statistiche per corsa e il confronto tra le due versioni. Prerequisiti e comandi sono descritti in [`EnergieBridge/README.md`](EnergieBridge/README.md).

### ⚖️ Sostenibilità economica e legale

#### 🔐 FOSSA — G5

FOSSA è una piattaforma di *software composition analysis*: individua le **dipendenze open source** del progetto, ne riconosce le **licenze**, le confronta con una policy e segnala le **vulnerabilità note**. È stata usata nella versione web, importando il repository da GitHub (*Quick Import*).

* Le **segnalazioni di licenza** sono state classificate una per una (scope Maven, licenza dichiarata, file coinvolti) e documentate.
* Le **vulnerabilità** riguardano Spring Framework 5.3, che non è più mantenuto: la correzione richiede il passaggio a Spring 6/7, quindi a Java 17 e Tomcat 11 con la migrazione a Jakarta EE. La correzione è stata verificata nel branch **`upgrade-spring`**, ma non è stata integrata in `sse-improvements`, perché renderebbe non confrontabili le misure di prestazioni ed energia. È quindi documentata come **rischio accettato e limite noto** del progetto.

### 🤝 Sostenibilità sociale

#### 🧭 GUIDO — G6

GUIDO è uno strumento accademico sviluppato all'Università di Salerno per individuare i **community smell**, cioè i *pattern* di collaborazione e comunicazione che nel tempo generano debito sociale. Si compone di:

* **csDetector**, che ricostruisce dalla storia del repository (commit, issue, pull request) le reti di collaborazione e le metriche socio-tecniche;
* un **Chatbot**, che restituisce i *community smell* rilevati;
* il **Culture Inspector**, che descrive la dispersione culturale e geografica del team secondo le dimensioni di Hofstede.

---

## ▶️ Avvio dell'applicazione

Requisiti: **Java 21**. Dalla radice del repository:

```bash
./mvnw clean package
./mvnw cargo:run -P tomcat9
```

L'applicazione è raggiungibile su <http://localhost:8080/jpetstore/>. Su `sse-improvements` Tomcat espone anche un connettore **HTTPS con HTTP/2** sulla porta 8443 (<https://localhost:8443/jpetstore/>), con un certificato *self-signed* di sola prova (`src/test/tomcat/`).

Per le altre modalità di avvio (Docker, altri application server, test di integrazione) si rimanda al [README originale](https://github.com/mybatis/jpetstore-6/blob/master/README.md).

---

## 📄 Report tecnico

Il report tecnico completo del progetto, con metodologia, risultati di tutti gli strumenti e riflessioni sui trade-off, è disponibile nel repository: **[ReportSSE.pdf](ReportSSE.pdf)**.

---

## 👥 Crediti

Applicazione originale: [mybatis/jpetstore-6](https://github.com/mybatis/jpetstore-6), rilasciata con licenza [Apache 2.0](LICENSE).
