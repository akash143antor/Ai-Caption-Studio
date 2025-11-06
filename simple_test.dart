import 'dart:convert';
import 'dart:io';

void main() async {
  // Read .env file directly
  final envFile = File('.env');
  if (!await envFile.exists()) {
    print('❌ .env file not found');
    return;
  }
  
  final envContent = await envFile.readAsString();
  print('📄 .env file content:');
  print(envContent);
  
  // Extract API key
  String? apiKey;
  for (final line in envContent.split('\n')) {
    if (line.startsWith('OPENROUTER_API_KEY=')) {
      apiKey = line.split('=')[1].trim();
      break;
    }
  }
  
  if (apiKey == null || apiKey.isEmpty) {
    print('❌ OPENROUTER_API_KEY not found in .env file');
    return;
  }
  
  print('🔑 API Key found: ${apiKey.substring(0, 10)}...');
  
  // Test API key format
  if (!apiKey.startsWith('sk-or-v1-')) {
    print('⚠️ Warning: API key does not start with sk-or-v1-');
  }
  
  print('✅ API key format looks correct');
}