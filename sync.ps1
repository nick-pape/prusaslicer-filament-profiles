# Install/update these profiles in PrusaSlicer (Windows).
#
#   .\sync.ps1                 # copy into %APPDATA%\PrusaSlicer\{filament,printer}
#   .\sync.ps1 -DataDir D:\ps  # custom PrusaSlicer data dir
#   .\sync.ps1 -WhatIf         # show what would change
#
# filament/ + hand-built/ go to the filament folder; printer/ goes to the printer folder.
# Profiles this script installed earlier but that are no longer in the repo are
# removed (tracked in a per-folder .filament-profiles-manifest). Your own profiles are never touched.
# Restart PrusaSlicer afterwards.
[CmdletBinding(SupportsShouldProcess)]
param([string]$DataDir = (Join-Path $env:APPDATA "PrusaSlicer"))

$ErrorActionPreference = "Stop"
if (-not (Test-Path $DataDir)) { throw "PrusaSlicer data dir not found: $DataDir (run PrusaSlicer once, or pass -DataDir)" }

function Sync-Folder([string[]]$SrcDirs, [string]$Kind) {
    $dest = Join-Path $DataDir $Kind
    New-Item -ItemType Directory -Force $dest | Out-Null
    $src = @($SrcDirs | ForEach-Object { Join-Path $PSScriptRoot $_ } | Where-Object { Test-Path $_ } |
        ForEach-Object { Get-ChildItem $_ -Filter *.ini })
    $manifest = Join-Path $dest ".filament-profiles-manifest"
    $previous = if (Test-Path $manifest) { @(Get-Content $manifest) } else { @() }

    $added = 0; $updated = 0; $same = 0; $removed = 0
    foreach ($f in $src) {
        $target = Join-Path $dest $f.Name
        if (-not (Test-Path $target)) { $added++ }
        elseif ((Get-FileHash $f.FullName).Hash -eq (Get-FileHash $target).Hash) { $same++; continue }
        else { $updated++ }
        if ($PSCmdlet.ShouldProcess($f.Name, "copy")) { Copy-Item $f.FullName $target -Force }
    }
    $current = @($src.Name)
    foreach ($name in $previous | Where-Object { $_ -and $_ -notin $current }) {
        $target = Join-Path $dest $name
        if ((Test-Path $target) -and $PSCmdlet.ShouldProcess($name, "remove stale profile")) { Remove-Item $target; $removed++ }
    }
    if ($PSCmdlet.ShouldProcess($manifest, "write manifest")) { $current | Sort-Object | Set-Content $manifest }
    Write-Host "PrusaSlicer $Kind dir: $dest -- added $added, updated $updated, unchanged $same, removed $removed"
}

Sync-Folder @("filament", "hand-built") "filament"
Sync-Folder @("printer") "printer"
Write-Host "Restart PrusaSlicer to load them."
