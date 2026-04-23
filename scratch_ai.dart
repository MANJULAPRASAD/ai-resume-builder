import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  const String apiKey = 'AIzaSyA1Nk3u_T2TcGo0pwDyTQsJMuezBBRrMeY';
  final models = [
    'gemini-pro',
    'gemini-1.5-flash',
    'gemini-1.5-flash-latest',
    'gemini-1.5-pro'
  ];

  for (final model in models) {
    try {
      final baseUrl =
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent';
      final uri = Uri.parse('$baseUrl?key=$apiKey');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': 'Hello'}
                  ]
                }
              ]
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        print('$model: OK');
      } else {
        print('$model: Error ${response.statusCode} - \n${response.body}');
      }
    } catch (e) {
      print('$model: Exception $e');
    }
  }
}
