# Windows: builds and runs the tests offscreen (see bin\env.ps1).
# Linux and macOS: bin/test.
. (Join-Path $PSScriptRoot 'env.ps1')

Invoke-Gt1Build 'tests' (Join-Path $Root 'tests\gt1-editor_tests.pro')

$dir = Join-Path $Root 'build\tests'
$env:QT_QPA_PLATFORM = 'offscreen'
# The console output of the test program does not reach the terminal on
# Windows: write the results to a file and print it (as the CI does).
$results = Join-Path $dir 'results.txt'
& (Join-Path $dir 'release\gt1-editor_tests.exe') -o "$results,txt"
$code = $LASTEXITCODE
Get-Content $results
exit $code
