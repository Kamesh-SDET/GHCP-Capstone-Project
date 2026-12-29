param(
    [string]$BaseUrl = "http://localhost:8080"
)

$ErrorActionPreference = "Stop"
$base = $BaseUrl.TrimEnd("/")

try {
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
    Write-Error "FAIL: Library API smoke checks: $($_.Exception.Message)"
    exit 1
}
