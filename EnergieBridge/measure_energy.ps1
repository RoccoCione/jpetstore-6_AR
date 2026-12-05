<#
 Misura energetica ripetibile con EnergiBridge.

 Per ogni versione (baseline, tech-sustainability, ...) esegue, con il backend gia' avviato:
   1. warm-up: $WarmupRuns corse di run_load.bat NON misurate, per scaldare JIT, cache MyBatis e pool di Tomcat
      (nella baseline la prima corsa misurata, fatta a freddo, consumava circa il 20% in piu' delle altre);
   2. per ogni corsa N (1..$Runs):
        a. misura a vuoto: EnergiBridge registra $IdleSec secondi di sistema fermo (backend avviato, nessun carico)
           -> <versione>-idle<N>.csv. Serve a calcolare l'energia netta dovuta al carico;
        b. misura sotto carico: EnergiBridge esegue run_load.bat <N> <versione> -> <versione>-run<N>.csv;
        c. pausa di raffreddamento di $PausaSec secondi;
   3. scrive <versione>-runs_log.csv (orari, durata, alimentazione) e <versione>-metadata_auto.txt.

 Poi l'analisi: python analyze_energy.py <OutDir> --versione <versione> [--confronta <cartella>:baseline]

 Prima di lanciarlo: PowerShell come amministratore, driver RAPL avviato, backend gia' avviato,
 portatile collegato alla corrente, stessa modalita' di risparmio energetico per tutte le versioni,
 programmi in background chiusi (browser, OneDrive in pausa, IDE).

 Esempio:
   .\measure_energy.ps1 -EnergiBridge C:\tools\energibridge.exe -RunLoad .\run_load.bat `
       -OutDir ..\sse-reports\tech-sustainability\energiebridge -Versione tech-sustainability
#>
param(
  [Parameter(Mandatory = $true)][string]$EnergiBridge,   # percorso di energibridge.exe
  [Parameter(Mandatory = $true)][string]$RunLoad,        # percorso di run_load.bat (argomenti: corsa, versione)
  [Parameter(Mandatory = $true)][string]$OutDir,         # cartella dove salvare i CSV
  [string]$Versione = "baseline",                        # usata nei nomi: <versione>-run<N>.csv
  [int]$Runs = 10,                                       # corse misurate (consigliate almeno 10)
  [int]$WarmupRuns = 1,                                  # corse di riscaldamento non misurate
  [int]$IdleSec = 60,                                    # durata della misura a vuoto prima di ogni corsa (0 = niente)
  [int]$PausaSec = 120,                                  # raffreddamento dopo ogni corsa
  [string]$Url = "http://localhost:8080/jpetstore/"      # controllo che il backend risponda
)

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { Write-Host "ERRORE: avvia PowerShell come amministratore."; exit 1 }
foreach ($p in @($EnergiBridge, $RunLoad)) {
  if (-not (Test-Path $p)) { Write-Host "ERRORE: file non trovato: $p"; exit 1 }
}
$RunLoad = (Resolve-Path $RunLoad).Path
try { Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 10 | Out-Null }
catch { Write-Host "ERRORE: $Url non risponde. Avvia il backend e riprova."; exit 1 }

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$log = Join-Path $OutDir "$Versione-runs_log.csv"
foreach ($i in 1..$Runs) {
  $csv = Join-Path $OutDir "$Versione-run$i.csv"
  if (Test-Path $csv) { Write-Host "ERRORE: $csv esiste gia'. Non lo sovrascrivo."; exit 1 }
}

function Get-Alimentazione {
  $b = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $b) { return "rete (nessuna batteria)" }
  if ($b.BatteryStatus -eq 2) { return "rete" } else { return "BATTERIA" }
}

# --- metadati dell'ambiente, scritti una volta per sessione di misura
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$os = Get-CimInstance Win32_OperatingSystem
$java = (cmd /c "java -version 2>&1" | Select-Object -First 1)
@(
  "Versione:        $Versione"
  "Data:            $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
  "CPU:             $($cpu.Name.Trim()) ($($cpu.NumberOfCores) core / $($cpu.NumberOfLogicalProcessors) thread)"
  "OS:              $($os.Caption) $($os.Version)"
  "Java (PATH):     $java"
  "Power plan:      $(powercfg /getactivescheme)"
  "Alimentazione:   $(Get-Alimentazione)"
  "EnergiBridge:    $EnergiBridge"
  "Corse:           $Runs misurate, $WarmupRuns di warm-up, idle $IdleSec s, pausa $PausaSec s"
) | Out-File -FilePath (Join-Path $OutDir "$Versione-metadata_auto.txt") -Encoding utf8

if ((Get-Alimentazione) -eq "BATTERIA") { Write-Warning "Il portatile e' a batteria: collegalo alla corrente." }

# --- 1. warm-up non misurato
for ($w = 1; $w -le $WarmupRuns; $w++) {
  Write-Host "=== Warm-up $w di $WarmupRuns (non misurato) - $(Get-Date -Format 'HH:mm:ss') ==="
  & $RunLoad $w "warmup-$Versione" | Out-Null
  Start-Sleep -Seconds $PausaSec
}

if (-not (Test-Path $log)) { "run,inizio,fine,durata_s,idle_csv,run_csv,alimentazione" | Out-File $log -Encoding utf8 }

# --- 2. corse misurate
for ($i = 1; $i -le $Runs; $i++) {
  $idleCsv = ""
  if ($IdleSec -gt 0) {
    $idleCsv = Join-Path $OutDir "$Versione-idle$i.csv"
    Write-Host "--- Corsa $i di ${Runs}: misura a vuoto ($IdleSec s)"
    & $EnergiBridge -o $idleCsv -- powershell -NoProfile -Command "Start-Sleep -Seconds $IdleSec" | Out-Null
  }
  $csv = Join-Path $OutDir "$Versione-run$i.csv"
  $inizio = Get-Date
  Write-Host "=== Corsa $i di $Runs - $($inizio.ToString('HH:mm:ss')) ==="
  & $EnergiBridge --summary -o $csv -- $RunLoad $i $Versione
  $fine = Get-Date
  "$i,$($inizio.ToString('yyyy-MM-dd HH:mm:ss')),$($fine.ToString('yyyy-MM-dd HH:mm:ss')),$([math]::Round(($fine - $inizio).TotalSeconds, 1)),$(Split-Path -Leaf $idleCsv),$(Split-Path -Leaf $csv),$(Get-Alimentazione)" |
    Out-File $log -Append -Encoding utf8
  if ($i -lt $Runs) {
    Write-Host "Pausa di $PausaSec s senza carico..."
    Start-Sleep -Seconds $PausaSec
  }
}
Write-Host "Fatto. CSV in: $OutDir"
Write-Host "Analisi: python analyze_energy.py `"$OutDir`" --versione $Versione"
