# Qt and MinGW for the Windows scripts (build.ps1, test.ps1, run.ps1).
# Defaults: Qt 6.8.3 MinGW installed with aqtinstall into D:\Qt:
#   python -m pip install aqtinstall
#   python -m aqt install-qt windows desktop 6.8.3 win64_mingw --outputdir D:\Qt
#   python -m aqt install-tool windows desktop tools_mingw1310 qt.tools.win64_mingw1310 --outputdir D:\Qt
# Elsewhere: set GT1_QT_DIR and GT1_MINGW_DIR.

$ErrorActionPreference = 'Stop'

$Root = Split-Path -Parent $PSScriptRoot
$QtDir = if ($env:GT1_QT_DIR) { $env:GT1_QT_DIR } else { 'D:\Qt\6.8.3\mingw_64' }
$MingwDir = if ($env:GT1_MINGW_DIR) { $env:GT1_MINGW_DIR } else { 'D:\Qt\Tools\mingw1310_64' }

foreach ($tool in @("$QtDir\bin\qmake.exe", "$MingwDir\bin\mingw32-make.exe")) {
    if (-not (Test-Path $tool)) {
        throw "Not found: $tool. Install Qt and MinGW (see bin\env.ps1) or set GT1_QT_DIR / GT1_MINGW_DIR."
    }
}

# Qt's DLLs, plugins and QML modules are found from its bin folder.
$env:PATH = "$QtDir\bin;$MingwDir\bin;$env:PATH"
$Jobs = [Math]::Max(1, [Environment]::ProcessorCount)

# qmake + make in build\<name>; stops on the first error.
function Invoke-Gt1Build([string]$Name, [string]$Project) {
    $dir = Join-Path $Root "build\$Name"
    New-Item -ItemType Directory -Force $dir | Out-Null
    Push-Location $dir
    try {
        & qmake.exe $Project
        if ($LASTEXITCODE -ne 0) { throw "qmake failed ($Project)" }
        & mingw32-make.exe "-j$Jobs"
        if ($LASTEXITCODE -ne 0) { throw "build failed ($Project)" }
    } finally {
        Pop-Location
    }
}
