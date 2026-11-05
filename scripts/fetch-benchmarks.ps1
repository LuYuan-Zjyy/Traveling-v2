# Fetch the TravelPlanner and TripTailor benchmark repositories used by
# `python -m orchestrator.export_eval`.
#
# They are not vendored in this repository: together they are ~300 MB of data
# that most users never touch. Run this script only if you want to reproduce
# the benchmark export.

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$Dest = Join-Path $Root "third_party"
New-Item -ItemType Directory -Force -Path $Dest | Out-Null

function Clone-IfMissing {
    param([string]$Name, [string]$Url)
    $target = Join-Path $Dest $Name
    if (Test-Path (Join-Path $target ".git")) {
        Write-Host "[skip] $Name already present"
    } else {
        Write-Host "[clone] $Name"
        git clone --depth 1 $Url $target
    }
}

Clone-IfMissing "TravelPlanner" "https://github.com/OSU-NLP-Group/TravelPlanner.git"
Clone-IfMissing "TripTailor"   "https://github.com/swxkfm/TripTailor.git"

Write-Host ""
Write-Host "Done. Benchmarks live in $Dest"
Write-Host "TravelPlanner needs its database download - see third_party/TravelPlanner/README.md"
