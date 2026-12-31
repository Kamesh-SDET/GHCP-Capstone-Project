# Smoke test for the Library API.
# Uses the API at BaseUrl if one is running. Otherwise, for a local address,
# starts it with Maven and stops it again afterwards.
param(
    [string]$BaseUrl = "http://localhost:8080",
    [int]$StartupTimeoutSeconds = 90
)

$ErrorActionPreference = "Stop"
$base = $BaseUrl.TrimEnd("/")
$uri = [Uri]$base
$server = $null
$log = $null
$exitCode = 0

function Test-Listening {
    $client = New-Object Net.Sockets.TcpClient
    try { $client.Connect($uri.Host, $uri.Port); return $true }
    catch { return $false }
    finally { $client.Dispose() }
}

function Start-Api {
    if (-not $uri.IsLoopback) {
        throw "Nothing is running at $base, and only a local API can be started automatically."
    }
    $mvn = Get-Command mvn.cmd -ErrorAction SilentlyContinue
    if (-not $mvn) {
        throw "The API is not running and Maven is not on PATH. Reopen VS Code if you have just installed Maven, or start the API yourself."
    }
    $pom = Join-Path (Split-Path $PSScriptRoot -Parent) "backend\pom.xml"
    $script:log = [IO.Path]::GetTempFileName()
    Write-Host "API is not running. Starting it on port $($uri.Port)..."
    $script:server = Start-Process -FilePath $mvn.Source -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput $script:log -RedirectStandardError "$($script:log).err" `
        -ArgumentList "-B", "-f", "`"$pom`"", "spring-boot:run", "-Dspring-boot.run.arguments=--server.port=$($uri.Port)"

    $deadline = (Get-Date).AddSeconds($StartupTimeoutSeconds)
    while (-not (Test-Listening)) {
        if ($script:server.HasExited -or (Get-Date) -gt $deadline) {
            $reason = if ($script:server.HasExited) { "stopped during startup" } else { "did not start within $StartupTimeoutSeconds seconds" }
            Get-Content $script:log -Tail 20 | Write-Host
            throw "The API $reason. The last log lines are shown above."
        }
        Start-Sleep -Milliseconds 500
    }
}

try {
    if (Test-Listening) { Write-Host "Using the API already running at $base." }
    else { Start-Api }

    Invoke-WebRequest -Method Get -Uri "$base/api/books" -UseBasicParsing | Out-Null

    $body = @{
        title = "Smoke Test Book"
        author = "Capstone QA"
    } | ConvertTo-Json

    $created = Invoke-RestMethod -Method Post -Uri "$base/api/books" `
        -ContentType "application/json" -Body $body
    if ($created.id -le 0 -or -not $created.available) {
        throw "POST /api/books did not return a new available book."
    }

    $checkedOut = Invoke-RestMethod -Method Post -Uri "$base/api/books/$($created.id)/checkout"
    if ($checkedOut.available) {
        throw "Checkout did not change the book to unavailable."
    }

    $returned = Invoke-RestMethod -Method Post -Uri "$base/api/books/$($created.id)/return"
    if (-not $returned.available) {
        throw "Return did not change the book to available."
    }

    Write-Output "PASS: list, add, checkout, and return API checks"
}
catch {
    Write-Host "FAIL: Library API smoke checks: $($_.Exception.Message)" -ForegroundColor Red
    $exitCode = 1
}
finally {
    if ($server) {
        # /T also stops the Java process that Maven started
        if (-not $server.HasExited) {
            $ErrorActionPreference = "Continue"
            & taskkill.exe /PID $server.Id /T /F 2>&1 | Out-Null
            $server.WaitForExit(10000) | Out-Null
        }
        Write-Host "Stopped the API that this test started."
        Start-Sleep -Milliseconds 300
        Remove-Item $log, "$log.err" -ErrorAction SilentlyContinue
    }
}
exit $exitCode
