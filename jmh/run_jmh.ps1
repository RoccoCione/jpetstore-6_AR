<#
.SYNOPSIS
  Esegue un benchmark JMH e salva risultati, log e metadati (equivalente di run_jmh.sh per Windows).

.DESCRIPTION
  1. Se serve, compila i benchmark e genera il classpath con Maven (profilo jmh).
  2. Lancia org.openjdk.jmh.Main sulla classe indicata.
  3. Salva in <OutputDir>\<BenchmarkClass>\ :
       - results.json  (risultati strutturati)
       - jmh.log       (output completo e tabella riepilogativa)
       - metadata.txt  (hardware, OS, Java, branch git, comando usato)

.EXAMPLE
  .\jmh\run_jmh.ps1 CartBenchmark sse-reports\baseline\jmh

.EXAMPLE
  # prova veloce (prova di fumo), non per il report
  .\jmh\run_jmh.ps1 CartBenchmark sse-reports\prova -JmhArgs "-f","1","-wi","1","-i","2"

.EXAMPLE
  # forza la ricompilazione
  .\jmh\run_jmh.ps1 CartBenchmark sse-reports\baseline\jmh -Rebuild
#>
param(
    [Parameter(Mandatory = $true, Position = 0)][string]$BenchmarkClass,
    [Parameter(Mandatory = $true, Position = 1)][string]$OutputDir,
    [string[]]$JmhArgs = @(),
    [switch]$Rebuild
)

# 'Continue' (non 'Stop'): in Windows PowerShell 5.1 l'output su stderr dei comandi nativi (es. "java -version")
# verrebbe trattato come errore fatale. Gli errori reali vengono comunque intercettati con $LASTEXITCODE.
$ErrorActionPreference = 'Continue'

# --- Percorsi
# La root del progetto e' la prima cartella (risalendo da quella dello script) che contiene pom.xml
$ProjectRoot = $PSScriptRoot
while ($ProjectRoot -and -not (Test-Path (Join-Path $ProjectRoot 'pom.xml'))) {
    $ProjectRoot = Split-Path -Parent $ProjectRoot
}
if (-not $ProjectRoot) { throw "pom.xml non trovato risalendo da $PSScriptRoot" }
Set-Location $ProjectRoot
$CpFile = Join-Path $ProjectRoot 'target\cp.txt'
$BenchList = Join-Path $ProjectRoot 'target\test-classes\META-INF\BenchmarkList'

$BenchName = Split-Path -Leaf $BenchmarkClass
if (-not [System.IO.Path]::IsPathRooted($OutputDir)) {
    $OutputDir = Join-Path $ProjectRoot $OutputDir
}
$OutDir = Join-Path $OutputDir $BenchName
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$ResultsFile = Join-Path $OutDir 'results.json'
$LogFile = Join-Path $OutDir 'jmh.log'
$MetaFile = Join-Path $OutDir 'metadata.txt'

# --- Versione di Java (deve essere la stessa per baseline e sse-improvements)
$JavaVersionLines = cmd /c "java -version 2>&1"
$JavaVersion = ($JavaVersionLines | Where-Object { $_ -match 'version' } | Select-Object -First 1)
Write-Host "Java in uso: $JavaVersion"
if ($JavaVersion -notmatch '"21\.') {
    Write-Warning "Non stai usando il JDK 21. Per confrontare baseline e sse-improvements usa sempre lo stesso JDK."
}

# --- Compilazione e classpath (solo se necessario)
if ($Rebuild -or -not (Test-Path $CpFile) -or -not (Test-Path $BenchList)) {
    Write-Host "Compilo i benchmark e genero il classpath (profilo jmh)..."
    & "$ProjectRoot\mvnw.cmd" test-compile -P 'jmh,tomcat9' '-Dlicense.skip=true'
    if ($LASTEXITCODE -ne 0) { throw "Compilazione Maven fallita (exit $LASTEXITCODE)." }
    & "$ProjectRoot\mvnw.cmd" 'org.apache.maven.plugins:maven-dependency-plugin:3.8.1:build-classpath' '-Dmdep.outputFile=target\cp.txt' -P 'jmh,tomcat9' '-Dlicense.skip=true'
    if ($LASTEXITCODE -ne 0) { throw "Generazione classpath fallita (exit $LASTEXITCODE)." }
}
if (-not (Test-Path $BenchList)) {
    throw "Manca target\test-classes\META-INF\BenchmarkList: l'annotation processor JMH non e' stato eseguito (profilo jmh attivo?)."
}

$Cp = (Get-Content $CpFile -Raw).Trim()
$ClassPath = "$ProjectRoot\target\test-classes;$ProjectRoot\target\classes;$Cp"

# --- Esecuzione
$JmhCommandArgs = @($BenchmarkClass, '-rf', 'json', '-rff', $ResultsFile, '-o', $LogFile) + $JmhArgs
$StartTime = Get-Date
Write-Host "Avvio JMH ($BenchmarkClass). L'output completo va in: $LogFile"
& java -cp $ClassPath org.openjdk.jmh.Main @JmhCommandArgs
$ExitCode = $LASTEXITCODE
$EndTime = Get-Date
if ($ExitCode -ne 0) { throw "JMH terminato con errore (exit $ExitCode). Vedi $LogFile" }

# --- Metadati
$Cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$Os = Get-CimInstance Win32_OperatingSystem
$Mem = Get-CimInstance Win32_ComputerSystem
$MemGb = [math]::Round($Mem.TotalPhysicalMemory / 1GB, 1)

$GitBranch = (& git rev-parse --abbrev-ref HEAD 2>$null)
$GitCommit = (& git rev-parse --short HEAD 2>$null)
$PowerPlan = (& powercfg /getactivescheme 2>$null)

$Meta = @(
    ''
    'System Metadata'
    '-------------------------'
    "CPU Model:      $($Cpu.Name.Trim())"
    "CPU Cores:      $($Cpu.NumberOfCores) fisici / $($Cpu.NumberOfLogicalProcessors) logici"
    "Total Memory:   $MemGb GB"
    "OS:             $($Os.Caption) $($Os.Version)"
    "Java Version:   $JavaVersion"
    "JAVA_HOME:      $env:JAVA_HOME"
    "Power plan:     $PowerPlan"
    ''
    'JMH Benchmark Metadata'
    '-------------------------'
    "Benchmark class: $BenchmarkClass"
    "JMH args extra:  $($JmhArgs -join ' ')"
    "Git branch:      $GitBranch"
    "Git commit:      $GitCommit"
    "Output folder:   $OutDir"
    "Start time:      $($StartTime.ToString('yyyy-MM-dd HH:mm:ss'))"
    "End time:        $($EndTime.ToString('yyyy-MM-dd HH:mm:ss'))"
    "Results file:    $ResultsFile"
    "Log file:        $LogFile"
)
$Meta | Out-File -FilePath $MetaFile -Encoding utf8

Write-Host "JMH completato. Risultati salvati in: $OutDir"
