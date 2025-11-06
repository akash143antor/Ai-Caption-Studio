import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

void main() async {
  print('🔍 Debug: Testing caption generation with actual image processing');
  
  // Load environment variables
  final envFile = File('.env');
  if (!await envFile.exists()) {
    print('❌ .env file not found');
    return;
  }
  
  final envContent = await envFile.readAsString();
  String? apiKey;
  for (final line in envContent.split('\n')) {
    if (line.startsWith('OPENROUTER_API_KEY=')) {
      apiKey = line.split('=')[1].trim();
      break;
    }
  }
  
  if (apiKey == null || apiKey.isEmpty) {
    print('❌ OPENROUTER_API_KEY not found');
    return;
  }
  
  print('🔑 API Key found: ${apiKey.substring(0, 10)}...');
  
  // Create a test image (simple red square PNG)
  final testImageBytes = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53, 0xDE, 0x00, 0x00, 0x00,
    0x0C, 0x49, 0x44, 0x41, 0x54, 0x08, 0xD7, 0x63, 0xF8, 0x0F, 0x00, 0x00,
    0x01, 0x00, 0x01, 0x5C, 0xC2, 0x8A, 0x8E, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82
  ]);
  
  print('🖼️ Test image created (${testImageBytes.length} bytes)');
  
  // Test the exact same API call as the app
  try {
    final base64Image = base64Encode(testImageBytes);
    print('📝 Base64 image length: ${base64Image.length}');
    
    final requestBody = {
      'model': 'google/gemma-3-27b-it:free',
      'messages': [
        {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text': 'Analyze this image in detail and provide a comprehensive description that captures the main subjects, visual details, setting, actions, mood, and unique elements. Focus on specific details that would distinguish this image from others.'
            },
            {
              'type': 'image_url',
              'image_url': {
                'url': 'data:image/png;base64,$base64Image'
              }
            }
          ]
        }
      ],
      'max_tokens': 300,
      'temperature': 0.4
    };
    
    print('📤 Sending request to OpenRouter...');
    print('🔗 URL: https://openrouter.ai/api/v1/chat/completions');
    print('📋 Model: google/gemma-3-27b-it:free');
    
    final response = await http.post(
      Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: json.encode(requestBody),
    ).timeout(const Duration(seconds: 90));
    
    print('📥 Response received:');
    print('Status: ${response.statusCode}');
    
    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      final content = result['choices']?[0]?['message']?['content'];
      
      if (content != null) {
        print('✅ SUCCESS! Caption generated:');
        print('📝 Caption: $content');
      } else {
        print('❌ Invalid response format');
        print('Response: ${response.body}');
      }
    } else {
      print('❌ API request failed');
      print('Error: ${response.body}');
    }
    
  } catch (e) {
    print('💥 Exception occurred: $e');
  }
}