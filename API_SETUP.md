# API Setup Guide for Ai Caption Studio

This app requires API keys from AI providers to generate captions. Follow these steps to set up your API keys:

## Required API Keys

### 1. Google Gemini API (Primary)
- Visit: https://makersuite.google.com/app/apikey
- Create a new API key
- Copy the key (starts with `AIza`)

### 2. OpenRouter API (Fallback)
- Visit: https://openrouter.ai/keys
- Create a new API key
- Copy the key (starts with `sk-or-v1-`)

### 3. OpenAI API (Optional)
- Visit: https://platform.openai.com/api-keys
- Create a new API key
- Copy the key (starts with `sk-`)

## Configuration

1. Open `lib/core/config/api_config.dart`
2. Replace the placeholder values:
   - `YOUR_GEMINI_API_KEY_HERE` with your Gemini API key
   - `YOUR_OPENROUTER_API_KEY_HERE` with your OpenRouter API key
   - `YOUR_OPENAI_API_KEY_HERE` with your OpenAI API key (optional)

## Example Configuration

```dart
static const String _geminiApiKey = 'AIzaSyC...your-actual-key-here';
static const String _openRouterApiKey = 'sk-or-v1-...your-actual-key-here';
static String _openAiApiKey = 'sk-...your-actual-key-here';
```

## Security Notes

- Never commit API keys to version control
- Keep your API keys secure and private
- Consider using environment variables for production deployments
- Monitor your API usage to avoid unexpected charges

## Troubleshooting

- **403 Error**: Invalid or expired API key
- **429 Error**: Rate limit exceeded, try again later
- **Network Error**: Check your internet connection

The app uses a fallback system: Gemini → OpenAI → OpenRouter, so having at least one working API key is sufficient.