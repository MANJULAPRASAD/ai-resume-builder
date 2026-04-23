import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AIService {
  static const String _apiKey = 'AIzaSyA1Nk3u_T2TcGo0pwDyTQsJMuezBBRrMeY';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';

  Future<String?> generateContent({
    required String prompt,
    required String fieldType,
    String? currentContent,
  }) async {
    try {
      final systemPrompt = _getSystemPrompt(fieldType);
      final fullPrompt = '$systemPrompt\n\nRequest: $prompt';
      final uri = Uri.parse('$_baseUrl?key=$_apiKey');

      debugPrint('🤖 Calling Gemini: $_baseUrl');

      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': fullPrompt}
                  ]
                }
              ],
              'generationConfig': {
                'temperature': 0.7,
                'maxOutputTokens': 500,
              },
            }),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('✅ Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        debugPrint('✅ AI Response: $text');
        return text?.toString().trim();
      } else if (response.statusCode == 429) {
        debugPrint('❌ Rate limit hit');
        return 'Rate limit reached. Please wait 1 minute and try again.';
      } else {
        debugPrint('❌ Error ${response.statusCode}: ${response.body}');
        // ✅ Try to extract error message
        try {
          final err = jsonDecode(response.body);
          final msg = err['error']?['message'];
          if (msg != null) return 'AI Error: $msg';
        } catch (_) {}
        return null;
      }
    } catch (e) {
      debugPrint('❌ Exception: $e');
      return null;
    }
  }

  String _getSystemPrompt(String fieldType) {
    switch (fieldType) {
      case 'summary':
        return 'You are a professional resume writer. Write a compelling 2-3 sentence professional summary. Be specific and impactful. No bullet points.';
      case 'experience':
        return 'You are a professional resume writer. Write 3-5 bullet points for work experience. Start each with a strong action verb. Use • for bullets.';
      case 'skills':
        return 'You are a professional resume writer. List 8-10 relevant skills comma separated.';
      case 'education':
        return 'You are a professional resume writer. Write a brief education description.';
      default:
        return 'You are a professional resume writer. Improve this content professionally.';
    }
  }
}
