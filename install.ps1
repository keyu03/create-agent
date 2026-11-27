# Installs the dev-* agents and workflow skills from this repo into the user's
# global Claude Code / agents directories. ASCII-only on purpose (PowerShell 5.1
# reads BOM-less scripts as ANSI). Files are byte-copied, so their UTF-8 content
# is preserved.
#
#   powershell -ExecutionPolicy Bypass -File install.ps1            # install
#   powershell -ExecutionPolicy Bypass -File install.ps1 -DryRun    # show only

param([switch]$DryRun)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $MyInvocation.MyCommand.Path

$agentTarget  = Join-Path $env:USERPROFILE '.claude\agents'
$skillTargets = @(
    (Join-Path $env:USERPROFILE '.claude\skills'),
    (Join-Path $env:USERPROFILE '.agents\skills')
)

function Copy-One($source, $dest) {
    $state = 'new'
    if (Test-Path $dest) {
        $a = (Get-FileHash $source).Hash
        $b = (Get-FileHash $dest).Hash
        if ($a -eq $b) { $state = 'same' } else { $state = 'update' }
    }
    Write-Output ("[{0,-6}] {1}" -f $state, $dest)
    if ($DryRun -or $state -eq 'same') { return }
    $dir = Split-Path -Parent $dest
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    Copy-Item -LiteralPath $source -Destination $dest -Force
}

Get-ChildItem (Join-Path $repo 'agents') -Filter '*.md' | ForEach-Object {
    Copy-One $_.FullName (Join-Path $agentTarget $_.Name)
}

Get-ChildItem (Join-Path $repo 'skills') -Directory | ForEach-Object {
    $skill = $_
    Get-ChildItem $skill.FullName -File -Recurse | ForEach-Object {
        $rel = $_.FullName.Substring($skill.FullName.Length + 1)
        foreach ($target in $skillTargets) {
            Copy-One $_.FullName (Join-Path (Join-Path $target $skill.Name) $rel)
        }
    }
}

if ($DryRun) { Write-Output 'Dry run: nothing was copied.' }
