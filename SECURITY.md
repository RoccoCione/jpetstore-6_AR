# Sicurezza e licenze

Questo documento riassume i risultati dell'analisi **FOSSA** (obiettivo G5 del progetto SSE) sulla parte di sicurezza e di licenze delle dipendenze. Gli screenshot completi si trovano in [`sse-reports/baseline/fossa`](sse-reports/baseline/fossa) e [`sse-reports/sse-improvements/fossa`](sse-reports/sse-improvements/fossa). L'elenco completo delle dipendenze, anche indirette, con le relative licenze è in [`THIRD-PARTY.txt`](THIRD-PARTY.txt).

## Vulnerabilità note (rischio accettato)

L'analisi FOSSA (*Quick Import* da GitHub) segnala **21 vulnerabilità**, tutte nel framework **Spring 5.3.39**, una linea che non è più mantenuta:

| Libreria | Versione | Vulnerabilità |
| --- | --- | --- |
| Spring Web MVC | 5.3.39 | 16 |
| Spring Web | 5.3.39 | 3 |
| Spring Context | 5.3.39 | 2 |

Le severità vanno da *Low* a *Critical*.

**Come si correggono.** FOSSA indica come correzione il passaggio a Spring 7.0.9 (Web e Web MVC) o a 6.1.20 (Context). Spring 6/7 richiede **Java 17**, **Tomcat 11** e la migrazione da `javax.*` a **Jakarta EE**. Questa strada è stata **verificata** nel branch [`upgrade-spring`](https://github.com/RoccoCione/jpetstore-6_AR/tree/upgrade-spring), dove FOSSA non segnala più vulnerabilità.

**Perché non è stata integrata.** La migrazione cambia piattaforma, runtime e librerie dell'intera applicazione. Integrarla in `sse-improvements` renderebbe **non confrontabili** le misure *before/after* (EnergiBridge, JMeter, JMH, analisi del frontend), che sono state fatte tutte sullo stesso stack.

**Decisione.** Su FOSSA le 21 vulnerabilità sono marcate come *ignored* (per questo la dashboard di `sse-improvements` mostra 0 issue). Restano documentate qui come **rischio accettato / limite noto** del progetto. L'applicazione è un'app dimostrativa usata per le misure del corso e non va esposta in produzione così com'è.

## Segnalazioni di licenza

FOSSA segnala anche **6 problemi di licenza** (tutti di tipo *Flagged*, nessuno *Denied*), su 4 dipendenze dirette:

| Dipendenza | Licenze segnalate | Perché non è un problema per il progetto |
| --- | --- | --- |
| Jakarta Servlet API 4.0.4 | EPL-2.0, GPL-2.0 con classpath exception | Scope `provided`: la fornisce il contenitore (Tomcat), non è distribuita con l'applicazione. |
| Jakarta Pages API 2.3.6 | EPL-1.0 | Scope `provided`, come sopra. |
| JUnit Jupiter Engine 6.1.3 | EPL-2.0 | Scope `test`: usata solo per i test, non finisce nel pacchetto distribuito. |
| MyBatis 3.5.19 | MPL-1.1, LGPL-2.1-or-later | Derivano dalla copia interna di Javassist, che ha licenza multipla: è possibile scegliere una delle licenze alternative (tra cui Apache-2.0). |

## Come segnalare un problema

Per segnalare un problema di sicurezza o di licenza, apri una **issue** sul repository: <https://github.com/RoccoCione/jpetstore-6_AR/issues>.
