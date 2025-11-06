import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  // Test Gemini API directly
  const apiKey = 'YOUR_GEMINI_API_KEY_HERE'; // Replace with your actual API key
  const url = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey';
  
  final requestBody = {
    'contents': [{
      'parts': [{
        'text': 'Hello, can you respond with a simple greeting?'
      }]
    }],
    'generationConfig': {
      'temperature': 0.7,
      'topK': 40,
      'topP': 0.95,
      'maxOutputTokens': 100,
    }
  };
  
  try {
    print('Testing Gemini API...');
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
      print('Success! Response: $result');
    } else {
      print('Error: ${response.statusCode}');
      final errorBody = json.decode(response.body);
      print('Error details: $errorBody');
    }
  } catch (e) {
    print('Exception occurred: $e');
  }
}