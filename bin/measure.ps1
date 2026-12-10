# Windows: measures the editor's CPU and memory in a few situations, to compare
# before and after a change (each round's numbers are in docs\PROGRESSO.md).
# Uses the editor built by bin\build.ps1 and takes about two minutes.
#
# The idle figure is the median of three windows, so one burst (the mouse over
# the window, another program) does not count. Still, use the computer as
# little as you can while it runs.
#
# Close the editor first: only one copy runs at a time. Windows open and close
# by themselves while it runs; leave them alone, and keep them in view (a
# covered window may be drawn less often).
. (Join-Path $PSScriptRoot 'env.ps1')

$exe = Join-Path $Root 'build\app\release\gt1-editor.exe'
if (-not (Test-Path $exe)) { throw "Not built yet: run bin\build.ps1" }
if (Get-Process gt1-editor -ErrorAction SilentlyContinue) { throw "Close the editor first: only one copy runs at a time." }

Add-Type -Namespace Gt1 -Name Win -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr window, int command);'

$startSeconds = 10   # the start-up, and time to settle
$idleSeconds = 5     # each of the three windows

function Measure-Scenario([string]$Label, [string[]]$Arguments, [switch]$Minimized) {
    $p = if ($Arguments) { Start-Process $exe -ArgumentList $Arguments -PassThru } else { Start-Process $exe -PassThru }
    try {
        Start-Sleep $startSeconds
        $p.Refresh()
        if ($p.HasExited) { throw "The editor closed by itself ($Label): start it with bin\run.ps1 to see why." }
        $start = $p.TotalProcessorTime.TotalMilliseconds
        if ($Minimized) {
            [Gt1.Win]::ShowWindow($p.MainWindowHandle, 6) | Out-Null   # SW_MINIMIZE
            Start-Sleep 2
            $p.Refresh()
        }
        $windows = foreach ($n in 1..3) {
            $before = $p.TotalProcessorTime.TotalMilliseconds
            Start-Sleep $idleSeconds
            $p.Refresh()
            $p.TotalProcessorTime.TotalMilliseconds - $before
        }
        $idle = ($windows | Sort-Object)[1]
        [pscustomobject]@{
            Scenario           = $Label
            'Start CPU (ms)'   = [math]::Round($start)
            'Idle (% of core)' = [math]::Round($idle / ($idleSeconds * 10), 1)
            'Memory (MB)'      = [math]::Round($p.PrivateMemorySize64 / 1MB)
        }
    } finally {
        if (-not $p.HasExited) { $p | Stop-Process -Force }
        Start-Sleep 1
    }
}

$rows = @(
    Measure-Scenario 'As started (looks for the GT-1; connects if it is plugged in)' @()
    Measure-Scenario 'Offline (no MIDI)' @('--offline')
    Measure-Scenario 'Delay on and shown' @('--offline', '--select', 'delay', '--on', 'delay')
    Measure-Scenario 'Minimized' @('--offline') -Minimized
)
$rows | Format-Table -AutoSize
"Start CPU: processor time in the first $startSeconds s. Idle: share of one core, median of three windows of $idleSeconds s. Memory: private bytes."
