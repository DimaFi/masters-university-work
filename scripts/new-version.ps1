param([string]$SourceVersion, [ValidateSet('draft','final')][string]$Status = 'draft')
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
$courseRoot = Join-Path $repoRoot '1 курс\1 семестр\Деловой английский'
$saratovNow = [DateTimeOffset]::UtcNow.ToOffset([TimeSpan]::FromHours(4))
$day = $saratovNow.ToString('yyyy-MM-dd')
$all = @('черновики','финальные версии') | ForEach-Object { Get-ChildItem -LiteralPath (Join-Path $courseRoot $_) -Directory -ErrorAction SilentlyContinue }
$numbers = @($all | Where-Object { $_.Name -match ('^' + $day + '_\d{2}-\d{2}_(\d+)$') } | ForEach-Object { [int]($_.Name -replace '^.*_', '') })
$number = if ($numbers.Count) { ($numbers | Measure-Object -Maximum).Maximum + 1 } else { 1 }
$versionName = $saratovNow.ToString('yyyy-MM-dd_HH-mm') + '_' + $number
if (-not $SourceVersion) { $SourceVersion = ($all | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'article.md') } | Sort-Object @{Expression = { $_.Name -replace '_\d+$', '' }}, @{Expression = { [int]($_.Name -replace '^.*_', '') }} | Select-Object -Last 1).FullName }
if (-not $SourceVersion) { throw 'No source article version found.' }
if (-not [IO.Path]::IsPathRooted($SourceVersion)) { $SourceVersion = Join-Path $repoRoot $SourceVersion }
$sourceFolder = (Resolve-Path -LiteralPath $SourceVersion).Path
if (-not $sourceFolder.StartsWith($courseRoot + '\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Source must be inside the English course.' }
$targetCategory = if ($Status -eq 'final') { 'финальные версии' } else { 'черновики' }
$targetFolder = Join-Path (Join-Path $courseRoot $targetCategory) $versionName
if (Test-Path -LiteralPath $targetFolder) { throw 'Version already exists; nothing overwritten.' }
New-Item -ItemType Directory -Path $targetFolder | Out-Null
Get-ChildItem -LiteralPath $sourceFolder -Force | Where-Object { $_.Name -notmatch '\.(pdf|aux|log|out|bbl|blg)$' -and $_.Name -ne 'README.md' -and $_.Name -ne '.build' } | Copy-Item -Destination $targetFolder -Recurse
@"
# Версия статьи $versionName

Категория: $Status. Скопировано из $($sourceFolder | Split-Path -Leaf).
Основной текст: article.md. После правок соберите PDF через scripts/build-article.ps1.
Финальная категория используется только по указанию владельца.
"@ | Set-Content -LiteralPath (Join-Path $targetFolder 'README.md') -Encoding utf8
Write-Output $targetFolder
