# Test Current Vision Model Configuration (Gemini 2.0 Flash Exp)
# This script tests the google/gemini-2.0-flash-exp:free model currently used by the app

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

Write-Host "Testing Current Vision Model (Gemini 2.0 Flash Exp)..." -ForegroundColor Green
Write-Host "API Key loaded: $($apiKey.Substring(0, 10))..." -ForegroundColor Yellow

# Create a test image with more content (simple colored square)
$testImageBase64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg=="

# Prepare the API request using the exact same format as the app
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
                    text = "IMPORTANT: Carefully analyze the UPLOADED IMAGE and describe exactly what you see in it.

Provide a detailed, accurate description in 3-5 sentences covering:

1. Main subjects: Who or what is in the image? What are they doing?
2. Setting: Where is this taking place? Indoor/outdoor? Specific location?
3. Visual details: Colors, objects, composition, lighting, atmosphere
4. Text or symbols: Any visible text, signs, or important details
5. Mood: The emotional tone or story the image conveys

Be SPECIFIC to THIS image - don't give generic descriptions. Describe exactly what you SEE in the uploaded photo. This description will be used to generate social media captions, so accuracy is critical."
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
    max_tokens = 400
    temperature = 0.3
} | ConvertTo-Json -Depth 10

Write-Host "Making API request to OpenRouter..." -ForegroundColor Cyan

try {
    $response = Invoke-RestMethod -Uri "https://openrouter.ai/api/v1/chat/completions" -Method POST -Headers $headers -Body $body
    
    Write-Host "Success! Response received:" -ForegroundColor Green
    Write-Host "Model: $($response.model)" -ForegroundColor Yellow
    Write-Host "Content: $($response.choices[0].message.content)" -ForegroundColor White
    
    # Check if response is generic
    $content = $response.choices[0].message.content
    if ($content -match "generic|unavailable|cannot see|unable to analyze|I don't see|no image") {
        Write-Host "WARNING: Response appears generic - vision may not be working!" -ForegroundColor Red
    } else {
        Write-Host "Response appears to contain actual image analysis." -ForegroundColor Green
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

Write-Host "Test completed!" -ForegroundColor Green