$ErrorActionPreference = 'Stop'

function Stop-WithError {
    param([Parameter(Mandatory = $true)][string] $Message)

    [Console]::Error.WriteLine("ERROR: $Message")
    exit 1
}

function Invoke-Git {
    param([Parameter(Mandatory = $true)][string[]] $GitArguments)

    $output = @(& git -C $script:RepoRoot @GitArguments 2>&1)
    $exitCode = $LASTEXITCODE
    return [pscustomobject]@{
        ExitCode = $exitCode
        Output   = $output
    }
}

$repoRootOutput = @(& git -C $PSScriptRoot rev-parse --show-toplevel 2>&1)
$gitExitCode = $LASTEXITCODE
if ($gitExitCode -ne 0 -or $repoRootOutput.Count -eq 0) {
    Stop-WithError 'Could not find the Git repository root. Run this script from within a Git repository.'
}
$script:RepoRoot = [IO.Path]::GetFullPath([string]$repoRootOutput[-1])

Write-Host 'Manual pre-commit review gate: this is not AI/code review.'
Write-Host 'Git hooks can be bypassed with: git commit --no-verify'

$stagedCheck = Invoke-Git -GitArguments @('diff', '--cached', '--no-textconv', '--no-ext-diff', '--quiet')
if ($stagedCheck.ExitCode -eq 0) {
    Stop-WithError 'No staged changes found. Stage the intended files with git add, then retry the commit.'
}
if ($stagedCheck.ExitCode -ne 1) {
    Stop-WithError "Could not inspect staged changes (git diff --cached --quiet exited $($stagedCheck.ExitCode))."
}

$whitespaceCheck = Invoke-Git -GitArguments @('diff', '--cached', '--no-textconv', '--no-ext-diff', '--check')
if ($whitespaceCheck.ExitCode -ne 0) {
    foreach ($line in $whitespaceCheck.Output) {
        [Console]::Error.WriteLine([string]$line)
    }
    Stop-WithError 'The staged diff failed git diff --cached --check. Fix the reported whitespace errors and stage the changes again.'
}

$stagedFiles = Invoke-Git -GitArguments @('diff', '--cached', '--no-textconv', '--no-ext-diff', '--name-only')
if ($stagedFiles.ExitCode -ne 0) {
    Stop-WithError "Could not list staged files (git diff --cached --name-only exited $($stagedFiles.ExitCode))."
}

$stagedDiff = Invoke-Git -GitArguments @('diff', '--cached', '--no-textconv', '--no-ext-diff', '--')
if ($stagedDiff.ExitCode -ne 0) {
    Stop-WithError "Could not display the staged diff (git diff --cached exited $($stagedDiff.ExitCode))."
}

Write-Host ''
Write-Host 'Staged files:'
foreach ($file in $stagedFiles.Output) {
    Write-Output ([string]$file)
}

Write-Host ''
Write-Host 'Staged diff:'
foreach ($line in $stagedDiff.Output) {
    Write-Output ([string]$line)
}

if ([Console]::IsInputRedirected) {
    Stop-WithError 'Interactive confirmation is unavailable because standard input is redirected. Run the commit in an interactive terminal.'
}

Write-Host ''
Write-Host "Review the staged diff above. Type exactly 'yes' to confirm and continue."
try {
    $confirmation = Read-Host 'Confirm staged changes'
}
catch {
    Stop-WithError 'Could not read an interactive confirmation. Run the commit in an interactive terminal.'
}

if (-not [string]::Equals($confirmation, 'yes', [StringComparison]::Ordinal)) {
    Stop-WithError "Confirmation was not exactly 'yes'; the commit was declined."
}

Write-Host 'Review confirmed.'
