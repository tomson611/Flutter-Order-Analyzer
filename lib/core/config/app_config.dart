import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class AppConfig {
  // Common
  final String apiBaseUrl;

  // Gemini config
  final String openAIApiKey; // actually used as generic AI key now
  final String aiModel;
  final String aiBaseUrl;
  final String aiApiVersion; // e.g., 'v1' for Gemini

  const AppConfig({
    required this.apiBaseUrl,
    required this.openAIApiKey,
    required this.aiModel,
    required this.aiBaseUrl,
    required this.aiApiVersion,
  });

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    // Gemini-only: always defaults to Gemini base URL and API version
    final defaultAiBaseUrl = json['ai_base_url'] ?? 'https://generativelanguage.googleapis.com';
    return AppConfig(
      apiBaseUrl: json['api_base_url'] ?? 'https://dummyjson.com',
      // Support generic key name as well as legacy openai-specific key
      openAIApiKey: (json['ai_api_key'] ?? json['openai_api_key'] ?? '') as String,
      aiModel: json['ai_model'] ?? 'gemini-1.5-pro-latest',
      aiBaseUrl: defaultAiBaseUrl as String,
      aiApiVersion: (json['ai_api_version'] ?? 'v1').toString(),
    );
  }

  static Future<AppConfig> loadConfig() async {
    String? contents;
    // Try primary config
    try {
      contents = await rootBundle.loadString('config/app_config.json');
    } catch (_) {
      // Fallback to example
      try {
        contents = await rootBundle.loadString('config/app_config.example.json');
      } catch (e) {
        throw Exception('Failed to load configuration assets: $e');
      }
    }

    try {
      final data = jsonDecode(contents) as Map<String, dynamic>;
      return AppConfig.fromJson(data);
    } catch (e) {
      throw Exception('Invalid configuration JSON: $e');
    }
  }

  bool get hasValidAIKey => openAIApiKey.isNotEmpty;
}