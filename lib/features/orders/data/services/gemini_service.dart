import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/order_item.dart';
import '../../domain/repositories/ai_service.dart';
import '../../../../core/config/app_config.dart';

class GeminiService implements AIService {
  final AppConfig config;
  final http.Client client;

  GeminiService({required this.config, required this.client});

  @override
  Future<List<OrderItem>> analyzeOrderText(String orderText) async {
    if (!config.hasValidAIKey) {
      throw Exception('AI API key is not configured properly');
    }

    final prompt = _buildPrompt(orderText);

    final uri = _buildUri();
    final headers = _buildHeaders();
    final body = _buildBody(prompt);

    // Debug (sanitized)
    try {
      const authPreview = '(api-key in query)';
      // ignore: avoid_print
      print('[AI:Gemini] POST ${uri.toString()} with auth=$authPreview');
    } catch (_) {}

    const int maxAttempts = 3;
    int attempt = 0;
    while (true) {
      attempt++;
      try {
        final response = await client.post(uri, headers: headers, body: jsonEncode(body));

        if (response.statusCode == 400) {
          // Bad request - usually invalid API key or malformed request
          throw Exception('Invalid API key or request. Please check your Gemini API key in config/app_config.json. Get a valid key at: https://aistudio.google.com/app/apikey');
        }
        if (response.statusCode == 401 || response.statusCode == 403) {
          throw Exception('Authentication failed. Please check your Gemini API key in config/app_config.json. Get a valid key at: https://aistudio.google.com/app/apikey');
        }
        if (response.statusCode == 429) {
          final retryAfter = response.headers['retry-after'];
          Duration wait = Duration(seconds: 1 << (attempt - 1));
          if (retryAfter != null) {
            final secs = int.tryParse(retryAfter.trim());
            if (secs != null) wait = Duration(seconds: secs);
          }
          // ignore: avoid_print
          print('[AI:Gemini] 429 Too Many Requests, attempt $attempt/$maxAttempts, waiting ${wait.inSeconds}s');
          if (attempt >= maxAttempts) {
            throw Exception('AI rate limited (429) after $attempt attempts. Please retry later.');
          }
          await Future.delayed(wait);
          continue;
        }

        if (response.statusCode == 404) {
          String detail = '';
          try {
            final m = jsonDecode(response.body);
            detail = m is Map && m['error'] != null ? ' - ${m['error']['message']}' : '';
          } catch (_) {}
          throw Exception('AI API 404 Not Found$detail. Check ai_model (e.g., use "gemini-1.5-pro-latest") and ai_api_version (e.g., "v1").');
        }
        if (response.statusCode >= 200 && response.statusCode < 300) {
          final data = jsonDecode(response.body);
          // Gemini returns candidates[0].content.parts[].text
          final candidates = data['candidates'] as List?;
          if (candidates == null || candidates.isEmpty) {
            throw Exception('Empty AI response');
          }
          final content = candidates[0]['content'];
          final parts = content != null ? (content['parts'] as List?) : null;
          final text = (parts != null && parts.isNotEmpty) ? (parts[0]['text'] as String? ?? '') : '';
          return _parseAIResponse(text);
        } else {
          throw Exception('AI API error: HTTP ${response.statusCode}');
        }
      } catch (e) {
        if (attempt >= maxAttempts) {
          // Rethrow the original exception without adding extra wrapping
          rethrow;
        }
        await Future.delayed(Duration(milliseconds: 300 * attempt));
      }
    }
  }

  Uri _buildUri() {
    final base = config.aiBaseUrl.endsWith('/')
        ? config.aiBaseUrl.substring(0, config.aiBaseUrl.length - 1)
        : config.aiBaseUrl;
    final model = config.aiModel; // e.g., gemini-1.5-pro or gemini-1.5-pro-latest
    final ver = config.aiApiVersion; // e.g., v1
    // API key is sent as a query parameter for Gemini
    return Uri.parse('$base/$ver/models/$model:generateContent').replace(
      queryParameters: {
        'key': config.openAIApiKey,
      },
    );
  }

  Map<String, String> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Map<String, dynamic> _buildBody(String prompt) {
    return {
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.1,
        'maxOutputTokens': 500,
      },
    };
  }

  String _buildPrompt(String orderText) {
    return '''
Analyze this order text and extract product names and quantities.
Return ONLY a JSON array with objects containing "name" and "quantity" fields.
Do not include any other text or explanations.

Order text: "$orderText"

Example format:
[
  {"name": "iPhone 9", "quantity": 2},
  {"name": "Samsung Universe 9", "quantity": 1}
]
''';
  }

  List<OrderItem> _parseAIResponse(String response) {
    try {
      String cleanResponse = response.trim();
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      }
      if (cleanResponse.startsWith('```')) {
        cleanResponse = cleanResponse.substring(3);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }
      cleanResponse = cleanResponse.trim();

      final jsonList = jsonDecode(cleanResponse) as List;
      return jsonList.map((json) {
        return OrderItem(
          name: json['name'] ?? '',
          quantity: json['quantity'] ?? 0,
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to parse AI response: $e');
    }
  }
}