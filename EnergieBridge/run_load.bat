@echo off
setlocal
rem Avvia un test JMeter in modalita' non-GUI (usato da EnergiBridge e da measure_energy.ps1).
rem Uso: run_load.bat <numero corsa> [versione] [file jmx]
rem   es. run_load.bat 3 tech-sustainability
rem I percorsi si possono cambiare senza modificare il file, con le variabili d'ambiente
rem JMETER_BAT, TEST_DIR e RESULTS_DIR (i valori sotto sono quelli di default).

set RUN=%~1
if "%RUN%"=="" set RUN=1
set VERSIONE=%~2
if "%VERSIONE%"=="" set VERSIONE=baseline
set JMX=%~3
if "%JMX%"=="" set JMX=load_test_jpetstore.jmx

if "%JMETER_BAT%"=="" set "JMETER_BAT=C:\Users\Cicci\OneDrive\Desktop\Progetto Susteinable\apache-jmeter-5.6.3\apache-jmeter-5.6.3\bin\jmeter.bat"
if "%TEST_DIR%"=="" set "TEST_DIR=C:\dev\files"
if "%RESULTS_DIR%"=="" set "RESULTS_DIR=C:\dev\jmeter-results\load-test"

cd /d "%TEST_DIR%"

set "OUT_DIR=%RESULTS_DIR%\%VERSIONE%-run%RUN%"
set "OUT_FILE=%OUT_DIR%\results%RUN%.jtl"

if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
del /f /q "%OUT_FILE%" 2>nul

call "%JMETER_BAT%" -n -t "%TEST_DIR%\%JMX%" -l "%OUT_FILE%" -j "%OUT_DIR%\jmeter.log"
exit /b %ERRORLEVEL%
