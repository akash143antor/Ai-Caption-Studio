import 'dart:convert';
import 'dart:io';

void main() async {
  print('🔍 Testing Mistral Small 3.2 via OpenRouter API...\n');
  
  // Load API key from .env file
  final envFile = File('.env');
  if (!await envFile.exists()) {
    print('❌ .env file not found!');
    return;
  }
  
  final envContent = await envFile.readAsString();
  final apiKeyLine = envContent.split('\n').firstWhere(
    (line) => line.startsWith('OPENROUTER_API_KEY='),
    orElse: () => '',
  );
  
  if (apiKeyLine.isEmpty) {
    print('❌ OPENROUTER_API_KEY not found in .env file');
    return;
  }
  
  final apiKey = apiKeyLine.split('=')[1].trim();
  print('🔑 API Key loaded: ${apiKey.substring(0, 15)}...\n');
  
  // Test configuration
  const baseUrl = 'https://openrouter.ai/api/v1';
  const model = 'mistralai/mistral-small-3.2-24b-instruct:free';
  final url = '$baseUrl/chat/completions';
  
  print('📋 Configuration:');
  print('   Model: $model');
  print('   Endpoint: $url\n');
  
  // Create HTTP client
  final client = HttpClient();
  
  try {
    // Prepare request
    final requestBody = {
      'model': model,
      'messages': [
        {
          'role': 'user',
          'content': 'Hello! Please respond with "Mistral AI is working perfectly via OpenRouter!" to confirm the connection.'
        }
      ],
      'max_tokens': 100,
      'temperature': 0.7
    };
    
    print('📤 Sending test request...\n');
    
    // Make request
    final uri = Uri.parse(url);
    final request = await client.postUrl(uri);
    request.headers.set('Content-Type', 'application/json');
    request.headers.set('Authorization', 'Bearer $apiKey');
    request.write(json.encode(requestBody));
    
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    
    print('📥 Response received:');
    print('   Status: ${response.statusCode}\n');
    
    if (response.statusCode == 200) {
      final responseData = json.decode(responseBody);
      final content = responseData['choices']?[0]?['message']?['content'];
      final modelUsed = responseData['model'];
      
      print('✅ SUCCESS! Mistral AI is working!\n');
      print('Model Response:');
      print('   $content\n');
      print('Model Used: $modelUsed');
      print('\n🎉 Your Caption Genie app is now configured to use Mistral Small 3.2 for image analysis!');
    } else {
      print('❌ Request failed with status ${response.statusCode}');
      print('Error details: $responseBody');
    }
  } catch (e) {
    print('❌ Exception occurred: $e');
  } finally {
    client.close();
  }
}
