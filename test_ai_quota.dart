import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final url = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=AIzaSyA1Nk3u_T2TcGo0pwDyTQsJMuezBBRrMeY';
  
  print('Making request to Gemini...');
  try {
    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {'parts': [{'text': 'hello'}]}
        ]
      }),
    );
    print('Status: \${response.statusCode}');
    print('Body: \${response.body}');
    
    if (response.statusCode == 404) {
      print('=== TRYING ANOTHER MODEL ===');
      final url3 = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-pro:generateContent?key=AIzaSyA1Nk3u_T2TcGo0pwDyTQsJMuezBBRrMeY';
      final response3 = await http.post(Uri.parse(url3), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'contents': [{'parts': [{'text': 'hello'}]}]}));
      print('Status 1.5 PRO: \${response3.statusCode}');
      print('Body 1.5 PRO: \${response3.body}');
    }
  } catch (e) {
    print('Error: \$e');
  }
}
