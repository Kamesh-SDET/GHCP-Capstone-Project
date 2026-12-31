# Automated pre-commit checks. Called by .git/hooks/pre-commit.
# Findings name the file and line only, so credentials are never printed.
$ErrorActionPreference = 'Stop'
$root = (& git -C $PSScriptRoot rev-parse --show-toplevel)
if ($LASTEXITCODE -ne 0) { Write-Host 'ERROR: not in a Git repository.'; exit 1 }
Set-Location $root
$problems = New-Object System.Collections.Generic.List[string]

# 1. Branch
$branch = (& git branch --show-current)
if ($branch -eq 'main') { $problems.Add('Commits directly on main are not allowed. Use a feature branch.') }

# 2. Something is staged
$files = @(& git -c core.quotepath=off diff --cached --name-only --diff-filter=ACMR)
$all = @(& git -c core.quotepath=off diff --cached --name-only)
if ($all.Count -eq 0) { Write-Host 'ERROR: no staged changes.'; exit 1 }

# 3. Whitespace errors and conflict markers
$check = @(& git diff --cached --check)
if ($LASTEXITCODE -ne 0) { $problems.Add("Whitespace errors or conflict markers:`n    " + ($check -join "`n    ")) }

# 4. Files that must not be committed
foreach ($f in $files) {
    if ($f -match '(^|/)\.env($|\.(?!example$))|\.token$|\.pem$|\.local\.json$|(^|/)\.secrets/') {
        $problems.Add("${f}: private file must not be committed.")
    }
}

# 5. Credentials and internal addresses in added lines
$secret = '(?i)(token|secret|password|passwd|api_?key)["'']?\s*[:=]\s*["'']?(?!\$\{)[A-Za-z0-9+/_=.\-]{16,}'
$known = 'gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|ATATT[A-Za-z0-9_\-]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY'
$internal = '(?i)[a-z0-9\-]+\.epam\.com'
$file = ''; $line = 0
foreach ($l in @(& git -c core.quotepath=off diff --cached -U0 --no-color --no-ext-diff --no-textconv)) {
    if ($l -match '^\+\+\+ (?:b/)?(.+)$') { $file = $Matches[1]; continue }
    if ($l -match '^@@ -\S+ \+(\d+)') { $line = [int]$Matches[1]; continue }
    if ($l.StartsWith('+')) {
        if ($l -match $secret -or $l -cmatch $known) { $problems.Add("${file}:${line}: possible credential.") }
        if ($l -match $internal) { $problems.Add("${file}:${line}: internal address in a public repository.") }
        $line++
    }
}

# 6. JSON syntax, checked on the staged version
foreach ($f in $files | Where-Object { $_ -like '*.json' }) {
    try { $null = ((& git show ":$f") -join "`n") | ConvertFrom-Json }
    catch { $problems.Add("${f}: invalid JSON.") }
}

# 7. Backend tests, only when the backend changed and nothing cheaper failed
if ($problems.Count -eq 0 -and ($all | Where-Object { $_ -like 'backend/*' })) {
    if (& git diff --name-only -- backend) {
        $problems.Add('backend/ has unstaged changes, so the tests would not match the commit. Stage or stash them.')
    }
    elseif (-not (Get-Command mvn -ErrorAction SilentlyContinue)) {
        $problems.Add('Maven is not on PATH, so the backend tests cannot run.')
    }
    else {
        Write-Host 'Running backend tests...'
        $log = @(& mvn -B -f backend/pom.xml verify)
        $code = $LASTEXITCODE
        $log | Select-String 'Tests run:.*Skipped: \d+$|BUILD|^\[ERROR\]' | Select-Object -First 25 | ForEach-Object { Write-Host "  $_" }
        if ($code -ne 0) { $problems.Add('Backend verification failed.') }
    }
}

if ($problems.Count -gt 0) {
    Write-Host 'Pre-commit checks FAILED:'
    $problems | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host "Pre-commit checks passed ($($all.Count) files)."
exit 0
