# Test OpenRouter API with Llama vision model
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
                    text = "Analyze this image in detail and provide a comprehensive description that captures the main subjects, visual details, setting, actions, mood, and unique elements. Focus on specific details that would distinguish this image from others."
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
    temperature = 0.4
} | ConvertTo-Json -Depth 5

Write-Host "Testing Llama vision model with image analysis..."
Write-Host "API Key: $($apiKey.Substring(0, 10))..."
Write-Host "Sending vision request..."

try {
    $response = Invoke-RestMethod -Uri $url -Method Post -Headers $headers -Body $body -TimeoutSec 30
    Write-Host "Success! Llama vision model works:"
    Write-Host ($response | ConvertTo-Json -Depth 3)
} catch {
    Write-Host "Error with Llama vision model: $($_.Exception.Message)"
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $reader.ReadToEnd()
        Write-Host "Response body: $responseBody"
    }
}