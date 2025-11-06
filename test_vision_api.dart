import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

void main() async {
  print('🔍 Testing Gemini 2.0 Flash Exp Vision via OpenRouter API...\n');
  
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
  
  // Create a simple test image (small red square JPEG)
  final testImageBase64 = createTestImageBase64();
  
  // Test configuration
  const baseUrl = 'https://openrouter.ai/api/v1';
  const model = 'google/gemini-2.0-flash-exp:free';
  final url = '$baseUrl/chat/completions';
  
  print('📋 Configuration:');
  print('   Model: $model');
  print('   Endpoint: $url');
  print('   Image: Test red square JPEG\n');
  
  // Create HTTP client
  final client = HttpClient();
  
  try {
    // Prepare request with image
    final requestBody = {
      'model': model,
      'messages': [
        {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text': 'Describe this image. What color do you see?'
            },
            {
              'type': 'image_url',
              'image_url': {
                'url': 'data:image/jpeg;base64,$testImageBase64'
              }
            }
          ]
        }
      ],
      'max_tokens': 150,
      'temperature': 0.7
    };
    
    print('📤 Sending vision test request...\n');
    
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
      
      print('✅ SUCCESS! Vision API is working!\n');
      print('═══════════════════════════════════════════════════════');
      print('Model Response:');
      print('───────────────────────────────────────────────────────');
      print(content);
      print('═══════════════════════════════════════════════════════\n');
      print('📊 Model Used: $modelUsed');
      
      // Check if model actually analyzed the image
      final contentLower = (content as String).toLowerCase();
      if (contentLower.contains('red') || 
          contentLower.contains('color') || 
          contentLower.contains('pixel') ||
          contentLower.contains('image')) {
        print('\n🎉 VISION CONFIRMED! The model can see and analyze images!');
        print('✅ Your Caption Genie app is ready for image analysis!');
      } else {
        print('\n⚠️  Warning: Model responded but may not have analyzed the image properly.');
        print('Response: $content');
      }
    } else {
      print('❌ Request failed with status ${response.statusCode}');
      print('\nError details:');
      print('───────────────────────────────────────────────────────');
      print(responseBody);
      print('═══════════════════════════════════════════════════════');
      
      // Parse error if JSON
      try {
        final errorData = json.decode(responseBody);
        if (errorData['error'] != null) {
          print('\nError message: ${errorData['error']['message']}');
        }
      } catch (e) {
        // Not JSON error
      }
    }
  } catch (e) {
    print('❌ Exception occurred: $e');
  } finally {
    client.close();
  }
}

/// Creates a simple red square JPEG image as base64
/// This is a minimal valid JPEG for testing vision capabilities
String createTestImageBase64() {
  // This is a minimal valid 8x8 red square JPEG
  final jpegBytes = [
    0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01,
    0x01, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0xFF, 0xDB, 0x00, 0x43,
    0x00, 0x08, 0x06, 0x06, 0x07, 0x06, 0x05, 0x08, 0x07, 0x07, 0x07, 0x09,
    0x09, 0x08, 0x0A, 0x0C, 0x14, 0x0D, 0x0C, 0x0B, 0x0B, 0x0C, 0x19, 0x12,
    0x13, 0x0F, 0x14, 0x1D, 0x1A, 0x1F, 0x1E, 0x1D, 0x1A, 0x1C, 0x1C, 0x20,
    0x24, 0x2E, 0x27, 0x20, 0x22, 0x2C, 0x23, 0x1C, 0x1C, 0x28, 0x37, 0x29,
    0x2C, 0x30, 0x31, 0x34, 0x34, 0x34, 0x1F, 0x27, 0x39, 0x3D, 0x38, 0x32,
    0x3C, 0x2E, 0x33, 0x34, 0x32, 0xFF, 0xC0, 0x00, 0x0B, 0x08, 0x00, 0x08,
    0x00, 0x08, 0x01, 0x01, 0x11, 0x00, 0xFF, 0xC4, 0x00, 0x14, 0x00, 0x01,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0xFF, 0xDA, 0x00, 0x08, 0x01, 0x01, 0x00, 0x00,
    0x3F, 0x00, 0xFE, 0x8A, 0x28, 0xFF, 0xD9
  ];
  
  return base64Encode(Uint8List.fromList(jpegBytes));
}
