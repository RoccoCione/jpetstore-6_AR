<#
 Ripete la misura energetica: per ogni corsa EnergiBridge esegue run_load.bat (cioe' il load test JMeter)
 e salva un CSV. Tra una corsa e l'altra aspetta qualche minuto senza carico.

 Prima di lanciarlo: PowerShell avviato come amministratore, driver installato, backend gia' avviato.

 Esempio:
   .\measure_energy.ps1 -EnergiBridge <percorso>\energibridge.exe -RunLoad <percorso>\run_load.bat -OutDir <cartella_csv> -Versione baseline
#>
param(
  [Parameter(Mandatory = $true)][string]$EnergiBridge,   # percorso di energibridge.exe
  [Parameter(Mandatory = $true)][string]$RunLoad,        # percorso di run_load.bat (riceve il numero della corsa)
  [Parameter(Mandatory = $true)][string]$OutDir,         # cartella dove salvare i CSV
  [string]$Versione = "baseline",                        # usata nel nome dei CSV: <versione>-run<N>.csv
  [int]$Runs = 5,
  [int]$PausaSec = 180,
  [string]$Url = "http://localhost:8080/jpetstore/"      # controllo che il backend risponda
)

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { Write-Host "ERRORE: avvia PowerShell come amministratore."; exit 1 }
foreach ($p in @($EnergiBridge, $RunLoad)) {
  if (-not (Test-Path $p)) { Write-Host "ERRORE: file non trovato: $p"; exit 1 }
}
try { Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 10 | Out-Null }
catch { Write-Host "ERRORE: $Url non risponde. Avvia il backend e riprova."; exit 1 }

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

for ($i = 1; $i -le $Runs; $i++) {
  $csv = Join-Path $OutDir "$Versione-run$i.csv"
  if (Test-Path $csv) { Write-Host "ERRORE: $csv esiste gia'. Non lo sovrascrivo."; exit 1 }
  Write-Host "=== Corsa $i di $Runs - $(Get-Date -Format 'HH:mm:ss') ==="
  & $EnergiBridge --summary -o $csv -- $RunLoad $i
  if ($i -lt $Runs) {
    Write-Host "Pausa di $PausaSec s senza carico..."
    Start-Sleep -Seconds $PausaSec
  }
}
Write-Host "Fatto. CSV in: $OutDir"
