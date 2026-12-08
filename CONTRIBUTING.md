# Linee guida per la contribuzione — JPetStore 6 (`jpetstore-6_AR`)

Questo documento definisce il flusso di lavoro e le regole di collaborazione adottate dal gruppo (Rocco Cione, Aniello Giamundo, Simone Petti) per il progetto di *Sustainable Software Engineering*.

## 1. Strategia dei Branch

Il repository adotta una separazione netta tra stato iniziale, branch tematici di sviluppo e ramo di integrazione finale:

- **`master`**: contiene il codice sorgente originale del repository upstream (`mybatis/jpetstore-6`).
- **`baseline`**: fotografa la versione di riferimento del progetto e gli artefatti di misura iniziali (piani JMeter, script EnergiBridge, microbenchmark JMH, analisi statiche e GUIDO). **Questo branch è congelato e non deve mai essere modificato.**
- **`sse-improvements`**: ramo di integrazione principale in cui confluiscono tramite Pull Request tutte le ottimizzazioni validate.
- **Branch di lavoro tematici**: ogni area di intervento viene sviluppata su un branch dedicato (staccato da `baseline` e sottoposto a merge verso `sse-improvements`), secondo l'organizzazione adottata dal team:
  - `tech+web-sustainability`: ottimizzazioni di sostenibilità tecnica e web (refactoring statico Creedengo, prestazioni JMeter/JMH, ottimizzazione pagine JSP e punteggio EcoIndex — *Goal G1, G2, G3*)
  - `env-sustainability-web`: ottimizzazioni di sostenibilità ambientale e riduzione del consumo energetico e dell'impronta carbonica (*Goal G3, G4*)
  - `upgrade-spring`: aggiornamento delle dipendenze, compatibilità del framework e gestione licenze/vulnerabilità (*Goal G5*)
  - `social-sustainability`: governance socio-tecnica, mitigazione dei community smell e standardizzazione dei flussi di revisione (*Goal G6*)

*(Eventuali nuovi branch di lavoro devono seguire la convenzione `<dimensione>-sustainability` oppure `<azione>-<ambito>`.)*

## 2. Convenzioni per i Commit

I messaggi di commit devono essere chiari, atomici e riferiti all'obiettivo di sostenibilità (`G1`–`G6`):

```text
<tipo>(<goal>): <descrizione sintetica al presente>
```

## 3. Flusso di Pull Request e Code Review

Per garantire la tracciabilità degli interventi e mitigare i *community smell* (in particolare *Organizational Silo* e *Truck Factor*):

1. Ogni modifica deve essere integrata in **`sse-improvements`** esclusivamente tramite **Pull Request (PR)** dai branch tematici (sono vietati i push diretti su `baseline` e `master`).
2. All'apertura della PR, l'autore compila tutte le sezioni del template (`.github/PULL_REQUEST_TEMPLATE.md`), collegando la relativa Issue e riportando i valori misurati *before* (`baseline`) e *after* (`sse-improvements`).
3. GitHub assegna automaticamente i revisori in base al file `.github/CODEOWNERS`.
4. Ogni PR richiede l'**approvazione esplicita di almeno un altro membro del team** prima del merge, verificando sia la correttezza tecnica del codice sia la coerenza delle metriche riportate.

## 4. Definition of Done (DoD)

Un intervento di ottimizzazione si considera completato e pronto per il merge in `sse-improvements` solo quando soddisfa tutti i seguenti requisiti:

- [ ] Il progetto compila senza errori e tutti i test esistenti passano (`mvn clean test`).
- [ ] L'intervento non introduce regressioni funzionali sulle operazioni principali di JPetStore (navigazione catalogo, carrello, checkout).
- [ ] Le misurazioni post-intervento sono state eseguite nelle stesse condizioni sperimentali della `baseline` e i relativi file grezzi sono salvati in `sse-reports/sse-improvements/`.
- [ ] Il template della Pull Request è compilato in ogni sua parte, inclusa la tabella comparativa (`Baseline` vs `SSE-improvements` e variazione `Δ`).
- [ ] La Pull Request ha ricevuto almeno una review positiva da un collega assegnato tramite `CODEOWNERS`.