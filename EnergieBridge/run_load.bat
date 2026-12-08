@echo off
cd /d C:\dev\files

set RUN=%1
if "%RUN%"=="" set RUN=1

set OUT_DIR=C:\dev\jmeter-results\load-test\baseline-run%RUN%
set OUT_FILE=%OUT_DIR%\results%RUN%.jtl

if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
del /f /q "%OUT_FILE%" 2>nul

"C:\Users\Cicci\OneDrive\Desktop\Progetto Susteinable\apache-jmeter-5.6.3\apache-jmeter-5.6.3\bin\jmeter.bat" -n -t "C:\dev\files\load_test_jpetstore.jmx" -l "%OUT_FILE%"