import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  // Test Gemini Vision API directly
  const apiKey = 'YOUR_GEMINI_API_KEY_HERE';
  const url = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey';
  
  // Create a simple test image (1x1 pixel PNG in base64)
  const testImageBase64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg==';
  
  final requestBody = {
    'contents': [{
      'parts': [
        {
          'text': 'Describe this image in detail'
        },
        {
          'inline_data': {
            'mime_type': 'image/png',
            'data': testImageBase64
          }
        }
      ]
    }],
    'generationConfig': {
      'temperature': 0.7,
      'topK': 40,
      'topP': 0.95,
      'maxOutputTokens': 200,
    }
  };
  
  try {
    print('Testing Gemini Vision API...');
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode(requestBody),
    );
    
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    
    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      print('Success! Vision API is working.');
      if (result['candidates'] != null && 
          result['candidates'].isNotEmpty &&
          result['candidates'][0]['content'] != null &&
          result['candidates'][0]['content']['parts'] != null &&
          result['candidates'][0]['content']['parts'].isNotEmpty) {
        final text = result['candidates'][0]['content']['parts'][0]['text'];
        print('Generated description: $text');
      }
    } else {
      print('Error: ${response.statusCode}');
      final errorBody = json.decode(response.body);
      print('Error details: $errorBody');
    }
  } catch (e) {
    print('Exception occurred: $e');
  }
}