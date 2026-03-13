import 'dart:convert';
import 'package:http/http.dart' as http;

class GroqService {
  static const _apiUrl = 'https://api.groq.com/openai/v1/chat/completions';
  static const _model = 'llama-3.3-70b-versatile';

  // Set your Groq API key here or load from env
  static const _apiKey = String.fromEnvironment('GROQ_API_KEY', defaultValue: '');

  static Future<String?> chat(List<Map<String, String>> messages) async {
    if (_apiKey.isEmpty) return null;

    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': _model,
        'messages': messages,
        'temperature': 0.3,
        'max_tokens': 1024,
      }),
    );

    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body);
    return data['choices']?[0]?['message']?['content'] as String?;
  }

  static Future<String?> getConstructionAdvice(
      String message, String context) {
    return chat([
      {
        'role': 'system',
        'content':
            'You are JengaHub AI, a construction expert specialising in Kenyan building laws (NCA, NEMA, County Kanjo) and cost management. Be concise and practical. Project context: $context',
      },
      {'role': 'user', 'content': message},
    ]);
  }
}
