# Test OpenRouter API with vision model
$apiKey = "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"
$url = "https://openrouter.ai/api/v1/chat/completions"

$headers = @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer $apiKey"
}

# Create a simple test image (1x1 red pixel in base64)
$testImageBase64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg=="

$body = @{
    model = "google/gemma-3-27b-it:free"
    messages = @(
        @{
            role = "user"
            content = @(
                @{
                    type = "text"
                    text = "Describe this image briefly."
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
    temperature = 0.7
} | ConvertTo-Json -Depth 5

Write-Host "Testing Gemma model with vision input..."
Write-Host "API Key: $($apiKey.Substring(0, 10))..."
Write-Host "Sending vision request..."

try {
    $response = Invoke-RestMethod -Uri $url -Method Post -Headers $headers -Body $body -TimeoutSec 30
    Write-Host "Success! Vision model works:"
    Write-Host ($response | ConvertTo-Json -Depth 3)
} catch {
    Write-Host "Error with vision model: $($_.Exception.Message)"
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $reader.ReadToEnd()
        Write-Host "Response body: $responseBody"
    }
}