# Windows: builds the editor with Qt + MinGW (see bin\env.ps1) into
# build\app\release\gt1-editor.exe. Linux and macOS: bin/build.
. (Join-Path $PSScriptRoot 'env.ps1')

Invoke-Gt1Build 'app' (Join-Path $Root 'gt1-editor.pro')
Write-Host "Built $Root\build\app\release\gt1-editor.exe (start it with bin\run.ps1)"
