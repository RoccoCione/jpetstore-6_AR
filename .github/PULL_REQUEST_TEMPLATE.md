## Cosa cambia
Descrivi in modo chiaro le modifiche introdotte nel codice, nella configurazione o nella documentazione.

* **Issue collegata:** Closes #<numero-issue>
* **Area architetturale:** (es. `service`, `web`, `webapp/jsp`, `pom.xml`, `docs`)

## Quale tool e Sustainability Goal
Indica lo strumento di riferimento e l'obiettivo associato:
* **Goal:** `G1` / `G2` / `G3` / `G4` / `G5` / `G6`
* **Tool:** `Creedengo` / `JMeter` / `JMH` / `EnergiBridge` / `GreenIT-Analysis` / `EcoIndex` / `Website Carbon` / `FOSSA` / `GUIDO`

## Misure Before e After
Riporta il confronto sintetico tra `baseline` e `sse-improvements` (oppure l'evidenza qualitativa per G5/G6):

| Metrica / Indicatore | Baseline (`before`) | SSE-improvements (`after`) | Variazione (`Δ`) |
| :--- | :--- | :--- | :--- |
| *Es. Issue Creedengo / Peso pagina / Consumo J* | *valore* | *valore* | *Δ (%)* |

## Checklist di verifica
* [ ] Il branch di destinazione è `sse-improvements` (il branch `baseline` non è stato toccato).
* [ ] Gli artefatti di output sono stati salvati in `sse-reports/sse-improvements/<tool>/`.
* [ ] L'applicazione compila ed esegue correttamente le funzionalità base (Catalogo, Carrello, Account, Ordini).
* [ ] La PR è stata revisionata da almeno un altro `CODEOWNER`.