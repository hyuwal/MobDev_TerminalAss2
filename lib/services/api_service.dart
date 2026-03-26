import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _quoteUrl = 'https://zenquotes.io/api/random';

  Future<String> getRandomQuote() async {
    try {
      final response = await http.get(Uri.parse(_quoteUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          return "${data[0]['q']} - ${data[0]['a']}";
        }
      }
      return "Stay productive and keep learning!";
    } catch (e) {
      return "Believe in yourself and all that you are.";
    }
  }
}
