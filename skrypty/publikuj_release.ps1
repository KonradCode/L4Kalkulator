param(
    [switch]$NoBump,
    [switch]$Draft,
    [string]$Tag,
    [string]$Title,
    [string]$Notes
)

$ErrorActionPreference = "Stop"
$rootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$lpiPath = Join-Path $rootDir "project1.lpi"
$budujPath = Join-Path $rootDir "buduj.ps1"
$exe32 = Join-Path $rootDir "L4Kalkulator.exe"
$exe64 = Join-Path $rootDir "L4Kalkulator64.exe"

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    throw "Nie znaleziono GitHub CLI (gh). Zainstaluj gh i zaloguj sie poleceniem: gh auth login"
}

& gh auth status | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "GitHub CLI nie jest zalogowane. Uruchom: gh auth login"
}

if ($NoBump) {
    & $budujPath -NoBump
}
else {
    & $budujPath
}
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if (-not (Test-Path $exe32) -or -not (Test-Path $exe64)) {
    throw "Brak skompilowanych plikow L4Kalkulator.exe / L4Kalkulator64.exe"
}

[xml]$lpiXml = Get-Content -Path $lpiPath -Encoding UTF8
$verNode = $lpiXml.CONFIG.ProjectOptions.VersionInfo
$major = if ($verNode.MajorVersionNr.Value) { $verNode.MajorVersionNr.Value } else { "0" }
$minor = if ($verNode.MinorVersionNr.Value) { $verNode.MinorVersionNr.Value } else { "0" }
$rev   = if ($verNode.RevisionNr.Value)     { $verNode.RevisionNr.Value }     else { "0" }
$build = if ($verNode.BuildNr.Value)        { $verNode.BuildNr.Value }        else { "0" }
$version = "$major.$minor.$rev.$build"

if (-not $Tag) { $Tag = $version }
if (-not $Title) { $Title = "Wersja $version" }

$ghArgs = @("release", "create", $Tag, $exe32, $exe64, "--title", $Title)
if ($Notes) {
    $ghArgs += @("--notes", $Notes)
}
else {
    $ghArgs += "--generate-notes"
}
if ($Draft) {
    $ghArgs += "--draft"
}

Write-Host "Tworzenie wydania na GitHub: tag=$Tag, title=$Title" -ForegroundColor Cyan
& gh @ghArgs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Opublikowano wydanie $Tag na GitHubie." -ForegroundColor Green
