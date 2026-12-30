$ErrorActionPreference = 'Stop'

$managedMarker = '# managed by library-review-gate: pre-commit-v1'

function ConvertTo-ShellSingleQuotedString {
    param([Parameter(Mandatory = $true)][string] $Value)

    $singleQuote = [string][char]39
    $replacement = $singleQuote + '"' + $singleQuote + '"' + $singleQuote
    return $singleQuote + $Value.Replace($singleQuote, $replacement) + $singleQuote
}

function Stop-WithError {
    param([Parameter(Mandatory = $true)][string] $Message)

    [Console]::Error.WriteLine("ERROR: $Message")
    exit 1
}

$repoRootOutput = @(& git -C $PSScriptRoot rev-parse --show-toplevel 2>&1)
$gitExitCode = $LASTEXITCODE
if ($gitExitCode -ne 0 -or $repoRootOutput.Count -eq 0) {
    Stop-WithError 'Could not find the Git repository root from the installer location.'
}

$repoRoot = [IO.Path]::GetFullPath([string]$repoRootOutput[-1])
$hooksPathOutput = @(& git -C $repoRoot rev-parse --git-path hooks 2>&1)
$gitExitCode = $LASTEXITCODE
if ($gitExitCode -ne 0 -or $hooksPathOutput.Count -eq 0) {
    Stop-WithError 'Could not determine Git''s effective hooks directory.'
}

$hooksPath = [string]$hooksPathOutput[-1]
if (-not [IO.Path]::IsPathRooted($hooksPath)) {
    $hooksPath = Join-Path $repoRoot $hooksPath
}
$hooksPath = [IO.Path]::GetFullPath($hooksPath)
$hookPath = Join-Path $hooksPath 'pre-commit'
$reviewScriptPath = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot 'hooks\review-before-commit.ps1'))

# Git runs hooks through a POSIX shell. Forward slashes and POSIX single-quote
# escaping keep paths safe even when they contain spaces or apostrophes.
$reviewScriptShellPath = $reviewScriptPath -replace '\\', '/'
$quotedReviewScriptPath = ConvertTo-ShellSingleQuotedString $reviewScriptShellPath
$shimContents = @(
    '#!/bin/sh'
    $managedMarker
    "exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File $quotedReviewScriptPath"
    ''
) -join "`n"

if (Test-Path -LiteralPath $hookPath -PathType Leaf) {
    $existingContents = [IO.File]::ReadAllText($hookPath)
    if (-not $existingContents.Contains($managedMarker)) {
        Stop-WithError "Refusing to overwrite the existing unrelated pre-commit hook at '$hookPath'."
    }

    if ($existingContents -ceq $shimContents) {
        Write-Host "The managed pre-commit hook is already installed at '$hookPath'."
        Write-Host 'This is a manual review gate plus a whitespace check, not AI/code review; git commit --no-verify bypasses hooks.'
        exit 0
    }
}
else {
    if (-not (Test-Path -LiteralPath $hooksPath -PathType Container)) {
        New-Item -ItemType Directory -Path $hooksPath -Force | Out-Null
    }
}

# Deliberately do not set or modify core.hooksPath.
[IO.File]::WriteAllText($hookPath, $shimContents, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Installed the managed pre-commit hook at '$hookPath'."
Write-Host 'This is a manual review gate plus a whitespace check, not AI/code review; git commit --no-verify bypasses hooks.'
