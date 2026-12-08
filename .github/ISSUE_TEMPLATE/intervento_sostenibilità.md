---
name: Intervento di Sostenibilità (G1–G6)
about: Proponi o traccia una modifica legata a un obiettivo di sostenibilità
title: "[G<numero>] Breve descrizione dell'intervento"
labels: enhancement
assignees: ''
---

## Obiettivo di Sostenibilità coinvolto
* [ ] **G1** — Tecnica: Pattern di codice inefficienti (Creedengo / SonarQube)
* [ ] **G2** — Tecnica: Prestazioni di sistema e componenti (JMeter / JMH)
* [ ] **G3** — Ambientale: Impatto delle pagine web (GreenIT / EcoIndex / Website Carbon)
* [ ] **G4** — Ambientale: Consumo energetico lato server (EnergiBridge)
* [ ] **G5** — Economica: Conformità licenze e dipendenze (FOSSA)
* [ ] **G6** — Sociale: Governance e collaborazioni (GUIDO)

## Problema rilevato nella Baseline
Descrivi la criticità emersa dall'analisi sul branch `baseline` (es. regola Creedengo violata, pagina JSP pesante, dipendenza flagged, community smell).

## Intervento proposto
Spiega cosa verrà modificato e quali file/cartelle del repository saranno coinvolti.

## Criteri di accettazione
* [ ] Modifica implementata su branch dedicato staccato da `sse-improvements`
* [ ] Nessuna regressione sulle funzionalità principali (Catalogo, Carrello, Account, Ordini)
* [ ] Misurazione *after* eseguita e archiviata in `sse-reports/sse-improvements/<tool>/`