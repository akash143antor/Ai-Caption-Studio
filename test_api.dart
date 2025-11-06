import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  // Test Gemini API connectivity
  const apiKey = 'YOUR_GEMINI_API_KEY_HERE';
  const baseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  const model = 'gemini-1.5-flash';
  
  final url = '$baseUrl/models/$model:generateContent?key=$apiKey';
  
  print('🔍 Testing Gemini API connectivity...');
  print('URL: $url');
  
  try {
    final requestBody = {
      'contents': [{
        'parts': [{
          'text': 'Hello, can you respond with "API is working"?'
        }]
      }],
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 50,
      }
    };
    
    print('📤 Sending request...');
    print('Request body: ${json.encode(requestBody)}');
    
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode(requestBody),
    );
    
    print('📥 Response received:');
    print('Status code: ${response.statusCode}');
    print('Response body: ${response.body}');
    
    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      print('✅ API is working!');
      print('Response data: $responseData');
    } else {
      print('❌ API request failed');
      print('Error: ${response.body}');
    }
    
  } catch (e) {
    print('💥 Exception occurred: $e');
  }
}