import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {

  static const String baseUrl = "http://192.168.1.16:8001";// غيريه حسب جهازك

  static Future<Map<String, dynamic>> checkMessage(String text) async {
    final response = await http.post(
      Uri.parse("$baseUrl/predict"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"text": text}),
    );

    return jsonDecode(response.body);
  }
}