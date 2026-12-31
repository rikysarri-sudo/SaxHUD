param(
    [int]$Count = 32,
    [int]$BarW = 4,
    [int]$Gap = 3,
    [int]$MaxH = 90
)

$bandsOut = @("; Generato automaticamente - NON modificare a mano")
$barsOut  = @("; Generato automaticamente - NON modificare a mano")

for ($i = 0; $i -lt $Count; $i++) {
    $x = $i * ($BarW + $Gap)

    $bandsOut += @"
[Band$i]
Measure=Plugin
Plugin=AudioLevel
Parent=MeasureAudio
Type=Band
BandIdx=$i
"@

    $barsOut += @"
[Bar$i]
Meter=Shape
X=$x
Y=0
DynamicVariables=1
Shape=Rectangle 0,(#maxH# - (#maxH# * [Band$i])),#barW#,(#maxH# * [Band$i]),1,1 | Fill Color #colorBar# | StrokeWidth 0
"@
}

Set-Content -Path (Join-Path $PSScriptRoot "Bands.inc") -Value ($bandsOut -join "`r`n") -Encoding UTF8
Set-Content -Path (Join-Path $PSScriptRoot "Bars.inc") -Value ($barsOut -join "`r`n") -Encoding UTF8