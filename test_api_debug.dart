import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'lib/core/config/environment_config.dart';
import 'lib/data/services/ai_service.dart';
import 'lib/domain/entities/caption_style.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('🔧 Starting API Debug Test...');
  
  // Initialize environment
  await EnvironmentConfig.initialize();
  
  // Check API key
  final apiKey = EnvironmentConfig.openRouterApiKey;
  print('🔑 API Key status: ${apiKey.isNotEmpty ? "CONFIGURED" : "MISSING"}');
  if (apiKey.isNotEmpty) {
    print('🔑 API Key preview: ${apiKey.substring(0, 10)}...');
  }
  
  // Create a test image (small dummy image bytes)
  final testImageBytes = Uint8List.fromList([
    0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01,
    0x01, 0x01, 0x00, 0x48, 0x00, 0x48, 0x00, 0x00, 0xFF, 0xDB, 0x00, 0x43,
  ]);
  
  print('📸 Test image size: ${testImageBytes.length} bytes');
  
  try {
    // Test AIService directly
    final aiService = AIService();
    
    print('🚀 Testing generateCaptions method...');
    
    final result = await aiService.generateCaptions(
      testImageBytes,
      'english',
      [CaptionStyle.funny, CaptionStyle.emotional],
    );
    
    print('✅ API call successful!');
    print('📊 Results count: ${result.length}');
    
    for (int i = 0; i < result.length; i++) {
      print('📝 Caption $i: ${result[i]['caption']}');
      print('🎨 Style $i: ${result[i]['style']}');
    }
    
  } catch (e, stackTrace) {
    print('❌ API call failed!');
    print('🚨 Error: $e');
    print('📍 Stack trace: $stackTrace');
    
    // Check specific error types
    if (e.toString().contains('429') || e.toString().contains('quota')) {
      print('🚫 QUOTA EXCEEDED ERROR DETECTED');
    } else if (e.toString().contains('401') || e.toString().contains('unauthorized')) {
      print('🔐 AUTHENTICATION ERROR DETECTED');
    } else if (e.toString().contains('network') || e.toString().contains('connection')) {
      print('🌐 NETWORK ERROR DETECTED');
    }
  }
  
  print('🏁 API Debug Test Complete');
}