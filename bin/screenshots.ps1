# Windows: renders the README screenshots in every language into
# docs\screenshots\<lang>\, like bin/screenshots does on Linux.
# Uses the editor built by bin\build.ps1.
. (Join-Path $PSScriptRoot 'env.ps1')

$exe = Join-Path $Root 'build\app\release\gt1-editor.exe'
if (-not (Test-Path $exe)) { throw "Not built yet: run bin\build.ps1" }
# Offscreen rendering has no fonts of its own: the check marks and arrows
# come from the system's.
$env:QT_QPA_FONTDIR = Join-Path $env:WINDIR 'Fonts'

$presets = (Get-Content (Join-Path $Root 'src\data\presets.json') -Raw -Encoding UTF8 | ConvertFrom-Json).presets
$world = @($presets | Where-Object { $_.region -eq 'world' } | Select-Object -First 6 | ForEach-Object { $_.id })

foreach ($lang in 'pt-BR', 'en', 'fr', 'de', 'es', 'it') {
    $region = switch ($lang) { 'pt-BR' { 'br' } 'en' { 'world' } default { $lang } }
    $local = @($presets | Where-Object { $_.region -eq $region -and $world -notcontains $_.id } | Select-Object -First 6 | ForEach-Object { $_.id })
    $ids = @()
    for ($i = 0; $i -lt [Math]::Min($world.Count, $local.Count); $i++) { $ids += $world[$i]; $ids += $local[$i] }
    $dir = Join-Path $Root "docs\screenshots\$lang"
    New-Item -ItemType Directory -Force $dir | Out-Null
    $shots = [ordered]@{
        '01-editor.png'          = @('--select', 'preamp')
        '02-editor-delay.png'    = @('--select', 'delay')
        '03-presets.png'         = @('--tab', 'presets')
        '04-presets-filter.png'  = @('--dialog', "filter:$region,rock")
        '05-setlist.png'         = @('--tab', 'setlist')
        '06-setlist-write.png'   = @('--dialog', 'setlist')
        '07-help.png'            = @('--dialog', 'help:accel_fx,Ring Mod')
        '08-my-presets.png'      = @('--dialog', 'mypresets')
    }
    foreach ($name in $shots.Keys) {
        $file = Join-Path $dir $name
        $shotArgs = @('--offline', '--language', $lang, '--setlist', ($ids -join ','), '--screenshot', $file) + $shots[$name]
        $p = Start-Process $exe -ArgumentList ($shotArgs | ForEach-Object { if ($_ -match '\s') { "`"$_`"" } else { $_ } }) -PassThru -WindowStyle Hidden
        if (-not $p.WaitForExit(60000)) { $p.Kill(); Write-Host "fail $lang $name" }
        elseif (-not (Test-Path $file)) { Write-Host "fail $lang $name" }
    }
    Write-Host "$lang done"
}
