param([string]$VersionPath)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
$courseRoot = Join-Path $repoRoot '1 курс\1 семестр\Деловой английский'
if (-not $VersionPath) {
    $versionDir = Get-ChildItem -LiteralPath (Join-Path $courseRoot 'черновики') -Directory | Sort-Object @{Expression = { $_.Name -replace '_\d+$', '' }}, @{Expression = { [int]($_.Name -replace '^.*_', '') }} | Select-Object -Last 1
    if (-not $versionDir) { throw 'No draft version found.' }
    $VersionPath = $versionDir.FullName
}
if (-not [IO.Path]::IsPathRooted($VersionPath)) { $VersionPath = Join-Path $repoRoot $VersionPath }
$versionFolder = (Resolve-Path -LiteralPath $VersionPath).Path
if (-not $versionFolder.StartsWith($courseRoot + '\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Version must be inside the English course.' }
$python = if ($env:ARTICLE_PYTHON) { $env:ARTICLE_PYTHON } else { 'python' }
& $python (Join-Path $PSScriptRoot 'sync_article.py') $versionFolder
if ($LASTEXITCODE -ne 0) { throw 'Markdown conversion failed.' }
$tectonic = if ($env:TECTONIC_PATH) { $env:TECTONIC_PATH } elseif (Test-Path -LiteralPath (Join-Path $repoRoot '.tools\tectonic.exe')) { Join-Path $repoRoot '.tools\tectonic.exe' } else { 'tectonic' }
Push-Location -LiteralPath $versionFolder
try {
    & $tectonic --keep-logs main.tex
    if ($LASTEXITCODE -ne 0) { throw 'LaTeX compilation failed.' }
    Copy-Item -LiteralPath 'main.pdf' -Destination 'article.pdf' -Force
    Remove-Item -LiteralPath 'main.pdf'
    Get-Item -LiteralPath 'article.pdf' | Select-Object FullName, Length
} finally { Pop-Location }
