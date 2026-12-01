param(
    [switch]$NoBump,
    [string]$LazbuildPath,
    [switch]$RefreshLazbuild
)

$ErrorActionPreference = "Stop"

$rootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$lpiPath = Join-Path $rootDir "project1.lpi"

$findParams = @{}
if ($LazbuildPath) { $findParams["LazbuildPath"] = $LazbuildPath }
if ($RefreshLazbuild) { $findParams["Refresh"] = $true }
$lazbuild = & (Join-Path $rootDir "znajdz_lazarusa.ps1") @findParams
Write-Host "Uzywam lazbuild: $lazbuild" -ForegroundColor DarkGray

if (-not $NoBump) {
    $content = Get-Content -Path $lpiPath -Raw -Encoding UTF8
    $pattern = '(<BuildNr\s+Value=")(\d+)("\s*/>)'
    if ($content -notmatch $pattern) {
        throw "Nie znaleziono elementu <BuildNr Value=""...""/> w pliku: $lpiPath"
    }
    $oldBuild = [int]$Matches[2]
    $newBuild = $oldBuild + 1
    $updated = [regex]::Replace($content, $pattern, { param($m) "$($m.Groups[1].Value)$newBuild$($m.Groups[3].Value)" }, 1)
    [System.IO.File]::WriteAllText($lpiPath, $updated, [System.Text.UTF8Encoding]::new($false))
    Write-Host "Podbijam BuildNr w project1.lpi: $oldBuild -> $newBuild" -ForegroundColor Cyan
}

Push-Location $rootDir
try {
    & $lazbuild -B --bm="Release W32" project1.lpi
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    & $lazbuild -B --bm="Release W64" project1.lpi
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
finally {
    Pop-Location
}

Get-Item (Join-Path $rootDir "L4Kalkulator.exe"), (Join-Path $rootDir "L4Kalkulator64.exe") |
    Select-Object Name, Length, LastWriteTime, @{n='FileVersion';e={$_.VersionInfo.FileVersion}} |
    Format-Table -AutoSize
