param([ValidateSet('vanilla','baseline','cpu','experimental')][string]$Profile='experimental',[string]$PresentMon='PresentMon.exe',[int]$StabilizationSeconds=30,[int]$CaptureSeconds=120,[switch]$AttachOnly)
$root=Split-Path -Parent $PSScriptRoot; $launcher=Join-Path $root 'builds\experimental\TKOM-Rebirth.exe'; $out=Join-Path $root 'builds\experimental\benchmarks'; New-Item -ItemType Directory -Force $out|Out-Null
$args=switch($Profile){'vanilla'{'--safe'}'baseline'{'--baseline'}'cpu'{'--multicore --physics'}'experimental'{''}}
$stamp=Get-Date -Format 'yyyyMMdd-HHmmss';$csv=Join-Path $out "$Profile-$stamp-presentmon.csv";$log=Join-Path $out "$Profile-$stamp-launch.log";$err=Join-Path $out "$Profile-$stamp-launch.err"
if(!(Test-Path $launcher)){throw "Launcher absent: $launcher"}; if(!(Get-Command $PresentMon -ErrorAction SilentlyContinue)){throw 'PresentMon introuvable dans PATH.'}
$games=@(Get-Process -Name TKOM -ErrorAction SilentlyContinue)
if($games.Count -gt 1){throw ('Plusieurs instances TKOM.exe détectées: ' + (($games|% Id) -join ', ') + '. Relancez avec une seule instance.')}
if($games.Count -eq 1){$gameProcessId=$games[0].Id;Write-Output "Attachement à TKOM.exe PID $gameProcessId"}
elseif($AttachOnly){throw "AttachOnly demandé, mais aucune instance TKOM.exe n’est en cours."}
else{throw 'Aucune instance TKOM.exe détectée. Lancez le jeu avant le benchmark.'}
Start-Sleep -Seconds $StabilizationSeconds
$pm=Start-Process -FilePath $PresentMon -ArgumentList "-process_id $gameProcessId -output_file `"$csv`" -timed $CaptureSeconds -no_csv_summary" -PassThru -Wait
if($pm.ExitCode -ne 0){throw "PresentMon a échoué ($($pm.ExitCode))."}
@("# Rebirth benchmark - $Profile","","Launcher: $launcher","Stabilisation: ${StabilizationSeconds}s","Capture: ${CaptureSeconds}s","PresentMon CSV: $csv",'', 'Les métriques CPU ETW doivent être corrélées avec cette capture PresentMon sans déduire le GPU des échantillons CPU.')|Set-Content (Join-Path $out "$Profile-$stamp-report.md")
Write-Output $csv

