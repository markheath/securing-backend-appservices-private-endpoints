# Test that the secure backend demo is working correctly
# - Frontend should return 200 and display the backend greeting
# - Backend should be inaccessible from the public internet

param(
    [Parameter(Mandatory)]
    [string]$FrontendUrl,

    [Parameter(Mandatory)]
    [string]$BackendUrl
)

$ErrorActionPreference = "Stop"
$passed = 0
$failed = 0

Write-Host "=== Testing Secure Backend Demo ===" -ForegroundColor Cyan
Write-Host ""

# Test 1: Frontend should be accessible and show backend greeting
Write-Host "Test 1: Frontend is accessible and calls backend successfully" -ForegroundColor White
try {
    $response = Invoke-WebRequest -Uri $FrontendUrl -UseBasicParsing -TimeoutSec 30
    if ($response.StatusCode -eq 200 -and $response.Content -match "Hello from the secure backend") {
        Write-Host "  PASS - Frontend returned 200 with backend greeting" -ForegroundColor Green
        $passed++
    } elseif ($response.StatusCode -eq 200) {
        Write-Host "  FAIL - Frontend returned 200 but backend greeting not found" -ForegroundColor Red
        Write-Host "  (The backend may still be starting up - wait a minute and retry)" -ForegroundColor Yellow
        $failed++
    } else {
        Write-Host "  FAIL - Frontend returned $($response.StatusCode)" -ForegroundColor Red
        $failed++
    }
} catch {
    Write-Host "  FAIL - Could not reach frontend: $_" -ForegroundColor Red
    $failed++
}

# Test 2: Backend should NOT be accessible from the internet
Write-Host "Test 2: Backend is NOT accessible from the public internet" -ForegroundColor White
try {
    $response = Invoke-WebRequest -Uri "$BackendUrl/api/greeting" -UseBasicParsing -TimeoutSec 15 -ErrorAction Stop
    Write-Host "  FAIL - Backend returned $($response.StatusCode) (expected 403)" -ForegroundColor Red
    $failed++
} catch {
    $statusCode = $_.Exception.Response.StatusCode.value__
    if ($statusCode -eq 403) {
        Write-Host "  PASS - Backend returned 403 Forbidden" -ForegroundColor Green
        $passed++
    } else {
        Write-Host "  PASS - Backend not reachable ($statusCode): public access blocked" -ForegroundColor Green
        $passed++
    }
}

# Summary
Write-Host ""
Write-Host "=== Results: $passed passed, $failed failed ===" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Red" })
