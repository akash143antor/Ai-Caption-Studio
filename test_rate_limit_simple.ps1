# Simple Rate Limit Test
Write-Host "🧪 Testing Rate Limit Handling..." -ForegroundColor Cyan

$apiKey = $env:OPENROUTER_API_KEY
if (-not $apiKey) {
    Write-Host "❌ OPENROUTER_API_KEY environment variable not set" -ForegroundColor Red
    exit 1
}

$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
    "HTTP-Referer" = "https://caption-genie.app"
    "X-Title" = "Caption Genie"
}

# Simple text request to test rate limiting
$requestBody = @{
    model = "google/gemini-2.0-flash-exp:free"
    messages = @(
        @{
            role = "user"
            content = "Hello, how are you?"
        }
    )
    max_tokens = 50
} | ConvertTo-Json -Depth 5

$successCount = 0
$rateLimitCount = 0
$otherErrorCount = 0
$totalRequests = 5

Write-Host "Making $totalRequests API calls..." -ForegroundColor White

for ($i = 1; $i -le $totalRequests; $i++) {
    try {
        Write-Host "Request $i/$totalRequests..." -NoNewline
        
        $response = Invoke-RestMethod -Uri "https://openrouter.ai/api/v1/chat/completions" `
                                    -Method POST `
                                    -Headers $headers `
                                    -Body $requestBody `
                                    -TimeoutSec 30
        
        $successCount++
        Write-Host " ✅ Success" -ForegroundColor Green
        
        # Small delay between requests
        Start-Sleep -Milliseconds 500
        
    } catch {
        $errorMessage = $_.Exception.Message
        
        if ($errorMessage -match "429|rate.*limit|too.*many.*requests") {
            $rateLimitCount++
            Write-Host " 🚫 Rate Limited" -ForegroundColor Yellow
        } else {
            $otherErrorCount++
            Write-Host " ❌ Error: $errorMessage" -ForegroundColor Red
        }
    }
}

Write-Host "`n📈 Results Summary:" -ForegroundColor Cyan
Write-Host "✅ Successful requests: $successCount" -ForegroundColor Green
Write-Host "🚫 Rate limited requests: $rateLimitCount" -ForegroundColor Yellow
Write-Host "❌ Other errors: $otherErrorCount" -ForegroundColor Red

# Check fallback manager
$fallbackPath = "lib\core\services\fallback_manager.dart"
if (Test-Path $fallbackPath) {
    Write-Host "`n✅ Fallback manager exists" -ForegroundColor Green
} else {
    Write-Host "`n❌ Fallback manager not found" -ForegroundColor Red
}

Write-Host "`n🎯 Analysis:" -ForegroundColor Cyan
if ($rateLimitCount -gt 0) {
    Write-Host "• Rate limiting detected - app should handle this gracefully" -ForegroundColor Yellow
} else {
    Write-Host "• No rate limiting detected in this test" -ForegroundColor Green
}

Write-Host "`nTest completed!" -ForegroundColor Green