# Windows: starts the editor built by bin\build.ps1 with Qt on the PATH.
# Arguments go to the editor, e.g. bin\run.ps1 --language pt-BR
. (Join-Path $PSScriptRoot 'env.ps1')

$exe = Join-Path $Root 'build\app\release\gt1-editor.exe'
if (-not (Test-Path $exe)) { throw "Not built yet: run bin\build.ps1" }
& $exe @args
