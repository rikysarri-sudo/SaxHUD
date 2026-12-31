$scanScript = Join-Path $PSScriptRoot "scan.ps1"
$rainmeterExe = Join-Path $env:ProgramFiles "Rainmeter\Rainmeter.exe"
$skinConfig = "SaxHUD\Disk"

# Esegue una scansione iniziale all'avvio del watcher
& $scanScript

$query = "SELECT * FROM Win32_VolumeChangeEvent WHERE EventType = 2 OR EventType = 3"
$watcher = New-Object System.Management.ManagementEventWatcher $query
$watcher.TimeOut = 5000

try {
    while ($true) {
        $ev = $null
        try {
            $ev = $watcher.WaitForNextEvent()
        } catch [System.Management.ManagementException] {
            # Timeout normale ogni 5s: continua l'ascolto
            continue
        }

        if ($ev) {
            Start-Sleep -Seconds 2
            & $scanScript
            if (Test-Path $rainmeterExe) {
                Start-Process -FilePath $rainmeterExe -ArgumentList "[!Refresh `"$skinConfig`"]" -WindowStyle Hidden
            }
        }
    }
} finally {
    $watcher.Stop()
    $watcher.Dispose()
}