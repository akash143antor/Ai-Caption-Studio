# Test Gemma Vision Model with OpenRouter API
# This script tests the google/gemma-3-27b-it:free model for vision tasks

# Load environment variables
$envFile = ".env"
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match "^([^#][^=]+)=(.*)$") {
            $name = $matches[1].Trim()
            $value = $matches[2].Trim()
            [Environment]::SetEnvironmentVariable($name, $value, "Process")
        }
    }
}

$apiKey = $env:OPENROUTER_API_KEY
if (-not $apiKey) {
    Write-Host "Error: OPENROUTER_API_KEY not found in environment variables" -ForegroundColor Red
    exit 1
}

Write-Host "Testing Gemma Vision Model..." -ForegroundColor Green
Write-Host "API Key loaded: $($apiKey.Substring(0, 10))..." -ForegroundColor Yellow

# Create a simple test image (base64 encoded 1x1 yellow pixel PNG)
$testImageBase64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg=="

# Prepare the API request
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

$body = @{
    model = "google/gemma-3-27b-it:free"
    messages = @(
        @{
            role = "user"
            content = @(
                @{
                    type = "text"
                    text = "Describe this image in detail."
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
    max_tokens = 150
    temperature = 0.7
} | ConvertTo-Json -Depth 10

Write-Host "Making API request to OpenRouter..." -ForegroundColor Cyan

try {
    $response = Invoke-RestMethod -Uri "https://openrouter.ai/api/v1/chat/completions" -Method POST -Headers $headers -Body $body
    
    Write-Host "Success! Response received:" -ForegroundColor Green
    Write-Host "Model: $($response.model)" -ForegroundColor Yellow
    Write-Host "Content: $($response.choices[0].message.content)" -ForegroundColor White
    
    if ($response.usage) {
        Write-Host "Tokens used: $($response.usage.total_tokens)" -ForegroundColor Cyan
    }
    
} catch {
    Write-Host "Error occurred:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    
    if ($_.Exception.Response) {
        $errorResponse = $_.Exception.Response.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($errorResponse)
        $errorContent = $reader.ReadToEnd()
        Write-Host "Error details: $errorContent" -ForegroundColor Red
    }
    exit 1
}

Write-Host "Test completed successfully!" -ForegroundColor Green