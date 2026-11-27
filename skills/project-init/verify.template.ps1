# Single verification entry. Usage: scripts/verify.ps1 quick|full
# Exit code 0 = pass.
#
# Notes for Windows PowerShell 5.1:
# - Keep this file ASCII only. 5.1 reads BOM-less files as ANSI, so non-ASCII
#   text in the script breaks. Put non-ASCII patterns in a helper script
#   (node/python) and call it from here.
# - OutputEncoding is set to UTF-8 below so output of child processes is
#   decoded correctly before it is matched.
# - Check $LASTEXITCODE after every native command.
# - Capture output with "| Out-String" before -match / -notmatch; on an array
#   those operators filter instead of returning true/false.
param([Parameter(Position = 0)][ValidateSet('quick', 'full')][string]$Mode = 'quick')

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$root = Split-Path -Parent $PSScriptRoot

function Invoke-Check([string]$Name, [scriptblock]$Body) {
    & $Body
    if ($LASTEXITCODE -ne 0) {
        Write-Host ('verify FAILED: ' + $Name)
        exit 1
    }
    Write-Host ('ok: ' + $Name)
}

Push-Location $root
try {
    # ---- quick: static checks that finish in seconds ----
    # Invoke-Check 'static checks' { node scripts/check-static.mjs }

    if ($Mode -eq 'full') {
        # ---- full: quick + all tests + smoke tests of the main entry points ----
        # Invoke-Check 'unit tests' { node --test }
        # Invoke-Check 'smoke: main entry' { node src/cli.js 8 200 | Out-Null }
    }

    Write-Host ('verify ' + $Mode + ': PASS')
    exit 0
}
finally { Pop-Location }
