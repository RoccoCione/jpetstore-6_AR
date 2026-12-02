# Misura del consumo energetico (EnergiBridge)

Strumenti per ripetere la misura energetica del backend durante il load test JMeter.
I risultati non sono qui: stanno in `sse-reports/<versione>/energibridge/`.

## File
- **`run_load.bat`**: avvia il load test JMeter (`jmeter/load_test_jpetstore.jmx`, dati in `jmeter/test_data_jpetstore.csv`).
  Riceve come argomento il numero della corsa e scrive il risultato (`results<N>.jtl`) nella cartella indicata
  al suo interno. I percorsi di JMeter, dei file di test e dei risultati vanno adattati al proprio computer.
- **`measure_energy.ps1`**: script facoltativo che esegue `run_load.bat` dentro EnergiBridge per N corse consecutive
  e salva un CSV per corsa (`<versione>-run<N>.csv`), con una pausa tra una corsa e l'altra. Tutti i percorsi sono parametri.

## Prerequisiti
- Windows, PowerShell avviato **come amministratore**.
- EnergiBridge (binario per Windows dalle release di https://github.com/tdurieux/EnergiBridge). Non incluso nel repository.
- Driver `LibreHardwareMonitor.sys` (dallo stesso repository), registrato una volta da PowerShell amministratore:
  ```
  sc.exe create rapl type=kernel binPath="<percorso>\LibreHardwareMonitor.sys"
  sc.exe start rapl
  ```
- Apache JMeter 5.6.3 e backend avviato in locale.

## Avvio rapido
Con il backend gia' avviato, da PowerShell amministratore, una corsa alla volta:
```
<percorso>\energibridge.exe --summary -o <cartella_csv>\baseline-run1.csv -- <percorso>\run_load.bat 1
```
Si ripete con `2`, `3`, ... (e nome CSV corrispondente), lasciando riposare il sistema tra una corsa e l'altra.
Oppure tutte in sequenza:
```
.\measure_energy.ps1 -EnergiBridge <percorso>\energibridge.exe -RunLoad <percorso>\run_load.bat -OutDir <cartella_csv> -Versione baseline
```
