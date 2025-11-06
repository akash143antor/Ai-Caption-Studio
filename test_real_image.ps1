# Test Vision Model with a More Complex Image
# This script tests with a more detailed test image to verify vision capabilities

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

Write-Host "Testing Vision Model with Complex Image..." -ForegroundColor Green
Write-Host "API Key loaded: $($apiKey.Substring(0, 10))..." -ForegroundColor Yellow

# Create a more complex test image (10x10 pixel pattern with different colors)
# This is a base64 encoded PNG with a simple pattern
$testImageBase64 = "iVBORw0KGgoAAAANSUhEUgAAAAoAAAAKCAYAAACNMs+9AAAABHNCSVQICAgIfAhkiAAAAAlwSFlzAAAAdgAAAHYBTnsmCAAAABl0RVh0U29mdHdhcmUAd3d3Lmlua3NjYXBlLm9yZ5vuPBoAAABYSURBVBiVY2AYBaNgFIyCUTAKRsEoGAWjYBSMglEwCkbBKBgFo2AUjIJRMApGwSgYBaNgFIyCUTAKRsEoGAWjYBSMglEwCkbBKBgFo2AUjIJRMApGwSgYBQAAA8gAAfQ7lUwAAAAASUVORK5CYII="

# Prepare the API request
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

$body = @{
    model = "google/gemini-2.0-flash-exp:free"
    messages = @(
        @{
            role = "user"
            content = @(
                @{
                    type = "text"
                    text = "Analyze this image carefully and describe exactly what you see. Focus on:
1. Colors present in the image
2. Any patterns or shapes
3. The overall composition
4. Any specific details you can identify

Be very specific about what you observe in this particular image."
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
    max_tokens = 300
    temperature = 0.1
} | ConvertTo-Json -Depth 10

Write-Host "Making API request to OpenRouter..." -ForegroundColor Cyan

try {
    $response = Invoke-RestMethod -Uri "https://openrouter.ai/api/v1/chat/completions" -Method POST -Headers $headers -Body $body
    
    Write-Host "Success! Response received:" -ForegroundColor Green
    Write-Host "Model: $($response.model)" -ForegroundColor Yellow
    Write-Host "Content: $($response.choices[0].message.content)" -ForegroundColor White
    
    # Analyze the response quality
    $content = $response.choices[0].message.content.ToLower()
    
    Write-Host "`nResponse Analysis:" -ForegroundColor Cyan
    if ($content -match "color|pattern|shape|pixel|composition") {
        Write-Host "✓ Response contains visual analysis terms" -ForegroundColor Green
    } else {
        Write-Host "✗ Response lacks specific visual analysis" -ForegroundColor Red
    }
    
    if ($content -match "generic|cannot see|unable to|don`'t see|no image|unavailable") {
        Write-Host "✗ Response contains generic/error phrases" -ForegroundColor Red
    } else {
        Write-Host "✓ Response appears to be image-specific" -ForegroundColor Green
    }
    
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

Write-Host "`nTest completed!" -ForegroundColor Green