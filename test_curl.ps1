# Test OpenRouter API with curl
$apiKey = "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"
$url = "https://openrouter.ai/api/v1/chat/completions"

$headers = @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer $apiKey"
}

$body = @{
    model = "google/gemma-3-27b-it:free"
    messages = @(
        @{
            role = "user"
            content = "Hello, can you respond with OpenRouter API is working?"
        }
    )
    max_tokens = 50
    temperature = 0.7
} | ConvertTo-Json -Depth 3

Write-Host "Testing OpenRouter API..."
Write-Host "API Key: $($apiKey.Substring(0, 10))..."
Write-Host "Sending request..."

try {
    $response = Invoke-RestMethod -Uri $url -Method Post -Headers $headers -Body $body -TimeoutSec 30
    Write-Host "Success! Response:"
    Write-Host ($response | ConvertTo-Json -Depth 3)
} catch {
    Write-Host "Error: $($_.Exception.Message)"
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $reader.ReadToEnd()
        Write-Host "Response body: $responseBody"
    }
}