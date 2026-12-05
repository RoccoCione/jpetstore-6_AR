# Misura del consumo energetico (EnergiBridge)

Strumenti per ripetere la misura energetica del backend durante il load test JMeter.
I risultati non sono qui: stanno in `sse-reports/<versione>/energibridge/`.

## File
- **`run_load.bat`**: avvia un test JMeter in non-GUI. Argomenti: numero della corsa, versione (default `baseline`)
  e file `.jmx` (default `load_test_jpetstore.jmx`). Scrive `results<N>.jtl` e `jmeter.log` in
  `<RESULTS_DIR>\<versione>-run<N>`. I percorsi si cambiano con le variabili d'ambiente `JMETER_BAT`, `TEST_DIR`,
  `RESULTS_DIR`, senza modificare il file.
- **`measure_energy.ps1`**: sessione di misura completa per una versione: warm-up non misurato, poi per ogni corsa
  una misura a vuoto (`<versione>-idle<N>.csv`), la misura sotto carico (`<versione>-run<N>.csv`) e una pausa di
  raffreddamento. Scrive anche `<versione>-runs_log.csv` e `<versione>-metadata_auto.txt`.
- **`analyze_energy.py`**: legge i CSV di una versione e scrive `summary_runs_energia.csv` e
  `summary_aggregato_energia.csv` (media, deviazione standard, CV, mediana, IC 95%, corse anomale, energia netta
  se ci sono le misure a vuoto). Con `--confronta` aggiunge il confronto con un'altra versione (variazione %,
  test t di Welch, Mann-Whitney, d di Cohen). Solo libreria standard di Python 3.

## Perche' warm-up, misura a vuoto e piu' corse
Nella baseline la prima corsa (a freddo) ha consumato 1284 J contro una media di 1075 J delle altre quattro: con il
warm-up il CV dell'energia del package passa dal 9,5% al 5,3% sugli stessi dati. Il package consuma diversi watt
anche senza carico, quindi senza misura a vuoto una differenza tra versioni viene diluita nel consumo di fondo:
l'energia netta (energia - potenza a vuoto x durata) isola la parte dovuta al carico. Con 5 corse e CV del 5-10%
si distinguono solo differenze molto grandi: 10 corse per versione rendono il confronto statistico sensato.

## Prerequisiti
- Windows, PowerShell avviato **come amministratore**.
- EnergiBridge (binario per Windows dalle release di https://github.com/tdurieux/EnergiBridge). Non incluso nel repository.
- Driver `LibreHardwareMonitor.sys` (dallo stesso repository), registrato una volta da PowerShell amministratore:
  ```
  sc.exe create rapl type=kernel binPath="<percorso>\LibreHardwareMonitor.sys"
  sc.exe start rapl
  ```
- Apache JMeter 5.6.3, Python 3 per l'analisi, backend avviato in locale.

## Protocollo consigliato
1. Portatile in carica, stesso piano energetico per tutte le versioni, programmi in background chiusi.
2. Avviare il backend della versione da misurare (`.\mvnw.cmd cargo:run -P tomcat9`) e attendere l'avvio.
3. Da PowerShell amministratore, nella cartella `EnergieBridge`:
   ```
   .\measure_energy.ps1 -EnergiBridge <percorso>\energibridge.exe -RunLoad .\run_load.bat `
       -OutDir ..\sse-reports\<versione>\energiebridge -Versione <versione>
   ```
   Prova veloce prima della sessione vera: `-Runs 2 -IdleSec 10 -PausaSec 10 -OutDir C:\temp\prova`.
4. Ripetere con l'altra versione nella stessa giornata e nelle stesse condizioni.
5. Analisi e confronto:
   ```
   python analyze_energy.py ..\sse-reports\tech-sustainability\energiebridge --versione tech-sustainability `
       --confronta ..\sse-reports\baseline\energiebridge:baseline
   ```
   Per i dati gia' raccolti senza warm-up si puo' scartare la prima corsa con `--scarta-prime 1`.
