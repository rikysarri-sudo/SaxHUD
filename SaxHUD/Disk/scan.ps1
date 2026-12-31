$ini = Join-Path $PSScriptRoot "Disk.ini"
$rainmeterExe = Join-Path $env:ProgramFiles "Rainmeter\Rainmeter.exe"
$skinConfig = "SaxHUD\Disk"
$drives = @("D:", "E:", "F:", "G:", "H:")
$found = $null

foreach ($d in $drives) {
    try {
        $info = New-Object System.IO.DriveInfo($d)
        if ($info.IsReady -and $info.TotalSize -gt 0 -and (Test-Path "$d\")) {
            $found = $d
            break
        }
    } catch {
        continue
    }
}

$content = Get-Content $ini -Raw
if ($found) {
    $newShow = "1"
    $newDrive = $found
    $newH = "158"
} else {
    $newShow = "0"
    $newDrive = "E:"
    $newH = "118"
}

$updated = $content -replace '(?m)^showExtra=.*', "showExtra=$newShow"
$updated = $updated -replace '(?m)^extraDrive=.*', "extraDrive=$newDrive"
$updated = $updated -replace '(?m)^panelActiveH=.*', "panelActiveH=$newH"

Set-Content -Path $ini -Value $updated -Encoding UTF8 -NoNewline

if (Test-Path $rainmeterExe) {
    Start-Process -FilePath $rainmeterExe -ArgumentList "[!Refresh `"$skinConfig`"]" -WindowStyle Hidden
}