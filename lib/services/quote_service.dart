import 'dart:convert';
import 'package:http/http.dart' as http;

class QuoteService {
  static Future<String> getDailyQuote() async {
    final url = Uri.parse('https://zenquotes.io/api/quotes');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return '"${data[0]['q']}" — ${data[0]['a']}';
    } else {
      throw Exception('Failed to load quote');
    }
  }
}
