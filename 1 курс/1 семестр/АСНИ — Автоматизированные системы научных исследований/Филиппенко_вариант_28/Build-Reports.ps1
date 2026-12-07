[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$engine = (Get-Command xelatex -CommandType Application).Source
$tasks = Get-ChildItem -LiteralPath $PSScriptRoot -Directory | Where-Object Name -Match '_0[1-4]$'

foreach ($task in $tasks) {
    $number = [int]($task.Name -split '_')[-1]
    $variant = if ($number -eq 4) { 3 } else { 14 }
    $jobName = "Филиппенко_Задание_${number}_Вариант_$variant"
    $versions = Get-ChildItem -LiteralPath $task.FullName -Directory | Where-Object {
        Test-Path -LiteralPath (Join-Path $_.FullName 'report.tex') -PathType Leaf
    }
    foreach ($version in $versions) {
        Push-Location -LiteralPath $version.FullName
        try {
            $output = & $engine -interaction=nonstopmode -halt-on-error -file-line-error -no-shell-escape "-job-name=$jobName" report.tex 2>&1
            if ($LASTEXITCODE -ne 0) {
                $output | Select-Object -Last 35 | Out-Host
                throw "XeLaTeX failed in $($version.FullName)"
            }
            if ($output -match 'Overfull \\[hv]box|Missing character') {
                Write-Warning "Check the layout in $($version.FullName)\$jobName.log"
                $output | Select-String 'Overfull \\[hv]box|Missing character' | Out-Host
            }
            else {
                Remove-Item -LiteralPath "$jobName.aux","$jobName.log" -ErrorAction SilentlyContinue
            }
            Write-Output (Join-Path $version.FullName "$jobName.pdf")
        }
        finally {
            Pop-Location
        }
    }
}
