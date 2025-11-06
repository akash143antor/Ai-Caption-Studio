import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  // Load environment variables
  try {
    await dotenv.load(fileName: '.env');
    print('✅ Environment file loaded successfully');
  } catch (e) {
    print('❌ Failed to load .env file: $e');
    return;
  }
  
  // Get OpenRouter API key from environment
  final apiKey = dotenv.env['OPENROUTER_API_KEY'] ?? '';
  
  if (apiKey.isEmpty) {
    print('❌ OPENROUTER_API_KEY not found in .env file');
    return;
  }
  
  print('🔍 Testing OpenRouter API with Mistral Small 3.2...');
  print('🔑 API Key: ${apiKey.substring(0, 10)}...');
  
  const baseUrl = 'https://openrouter.ai/api/v1';
  const model = 'mistralai/mistral-small-3.2-24b-instruct:free';
  
  final url = '$baseUrl/chat/completions';
  
  try {
    final requestBody = {
      'model': model,
      'messages': [
        {
          'role': 'user',
          'content': 'Hello, can you respond with "OpenRouter API is working"?'
        }
      ],
      'max_tokens': 50,
      'temperature': 0.7
    };
    
    print('📤 Sending request to: $url');
    print('📋 Request body: ${json.encode(requestBody)}');
    
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: json.encode(requestBody),
    ).timeout(const Duration(seconds: 30));
    
    print('📥 Response received:');
    print('Status code: ${response.statusCode}');
    print('Response body: ${response.body}');
    
    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final content = responseData['choices']?[0]?['message']?['content'];
      print('✅ OpenRouter API is working!');
      print('Generated content: $content');
    } else {
      print('❌ API request failed');
      print('Error: ${response.body}');
    }
  } catch (e) {
    print('❌ Exception occurred: $e');
  }
}