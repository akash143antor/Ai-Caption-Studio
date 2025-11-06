import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

void main() async {
  print('Testing image processing flow...');
  
  // Create a simple test image (1x1 pixel PNG)
  final testImageBytes = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg==');
  
  print('Test image bytes length: ${testImageBytes.length}');
  print('Test image bytes: ${testImageBytes.take(20).toList()}');
  
  // Test base64 encoding
  final base64String = base64Encode(testImageBytes);
  print('Base64 encoded length: ${base64String.length}');
  print('Base64 string: ${base64String.substring(0, 50)}...');
  
  // Test if we can create the same request body as the app would
  final requestBody = {
    'contents': [{
      'parts': [
        {
          'text': 'Describe this image in detail'
        },
        {
          'inline_data': {
            'mime_type': 'image/png',
            'data': base64String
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
  
  print('Request body created successfully');
  print('Request body size: ${json.encode(requestBody).length} characters');
  
  // Test JSON encoding
  try {
    final jsonString = json.encode(requestBody);
    print('JSON encoding successful');
  } catch (e) {
    print('JSON encoding failed: $e');
  }
}