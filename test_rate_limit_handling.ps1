# Test Rate Limit Handling and Recovery
# This script tests how the app handles rate limits and implements recovery

Write-Host "🧪 Testing Rate Limit Handling and Recovery..." -ForegroundColor Cyan

# Test 1: Simulate rapid API calls to trigger rate limiting
Write-Host "`n📊 Test 1: Rapid API calls to trigger rate limiting" -ForegroundColor Yellow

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

# Create a simple test image (1x1 red pixel PNG)
$testImageBase64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChAI9jU77zgAAAABJRU5ErkJggg=="

$requestBody = @{
    model = "google/gemini-2.0-flash-exp:free"
    messages = @(
        @{
            role = "user"
            content = @(
                @{
                    type = "text"
                    text = "Describe this image briefly"
                },
                @{
                    type = "image_url"
                    image_url = @{
                        url = "data:image/png;base64,$testImageBase64"
                    }
                }
            )
        }
    )
    max_tokens = 100
    temperature = 0.3
} | ConvertTo-Json -Depth 10

$successCount = 0
$rateLimitCount = 0
$otherErrorCount = 0
$totalRequests = 10

Write-Host "Making $totalRequests rapid API calls..." -ForegroundColor White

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
        
        # Small delay to avoid overwhelming the API
        Start-Sleep -Milliseconds 100
        
    } catch {
        $errorMessage = $_.Exception.Message
        
        if ($errorMessage -match "429|rate.limit|too.many.requests") {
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

# Test 2: Test recovery after rate limiting
if ($rateLimitCount -gt 0) {
    Write-Host "`n📊 Test 2: Testing recovery after rate limiting" -ForegroundColor Yellow
    Write-Host "Waiting 30 seconds before retry..." -ForegroundColor White
    
    Start-Sleep -Seconds 30
    
    try {
        Write-Host "Attempting recovery request..." -NoNewline
        
        $recoveryResponse = Invoke-RestMethod -Uri "https://openrouter.ai/api/v1/chat/completions" `
                                            -Method POST `
                                            -Headers $headers `
                                            -Body $requestBody `
                                            -TimeoutSec 30
        
        Write-Host " ✅ Recovery successful!" -ForegroundColor Green
        Write-Host "Response: $($recoveryResponse.choices[0].message.content)" -ForegroundColor White
        
    } catch {
        Write-Host " ❌ Recovery failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Test 3: Check app's fallback mechanism
Write-Host "`n📊 Test 3: Testing app's fallback mechanism" -ForegroundColor Yellow

# Check if fallback manager is properly configured
$fallbackConfigPath = "g:\Ai Caption\caption_genie\lib\core\services\fallback_manager.dart"
if (Test-Path $fallbackConfigPath) {
    Write-Host "✅ Fallback manager found" -ForegroundColor Green
    
    # Check for rate limit detection
    $fallbackContent = Get-Content $fallbackConfigPath -Raw
    if ($fallbackContent -match "isRateLimitError") {
        Write-Host "✅ Rate limit detection implemented" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Rate limit detection not found" -ForegroundColor Yellow
    }
    
    if ($fallbackContent -match "recordFailure.*isRateLimit") {
        Write-Host "✅ Rate limit failure recording implemented" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Rate limit failure recording not found" -ForegroundColor Yellow
    }
    
} else {
    Write-Host "❌ Fallback manager not found" -ForegroundColor Red
}

Write-Host "`n🎯 Recommendations:" -ForegroundColor Cyan

if ($rateLimitCount -gt 0) {
    Write-Host "• Rate limiting detected - implement exponential backoff" -ForegroundColor Yellow
    Write-Host "• Consider adding request queuing with delays" -ForegroundColor Yellow
    Write-Host "• Implement API key rotation if available" -ForegroundColor Yellow
}

if ($successCount -eq $totalRequests) {
    Write-Host "• No rate limiting detected - current usage is within limits" -ForegroundColor Green
}

Write-Host "• Monitor API usage patterns to optimize request timing" -ForegroundColor White
Write-Host "• Consider caching successful responses to reduce API calls" -ForegroundColor White

Write-Host "`n✅ Rate limit testing completed!" -ForegroundColor Green