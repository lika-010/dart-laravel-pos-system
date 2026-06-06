import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const baseUrl = "http://localhost:8000/api";
  String? token;

  Map<String, String> get headers => {
        "Content-Type": "application/json",
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };

  dynamic _decodeResponse(String body, int statusCode, String endpoint) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException {
      throw Exception('Invalid JSON response from $baseUrl/$endpoint (status $statusCode): ${body.trim().split('\n').first}');
    }
  }

  Future<dynamic> _handleResponse(http.Response res, String endpoint) async {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return _decodeResponse(res.body, res.statusCode, endpoint);
    }

    final bodySnippet = res.body.trim().split('\n').first;
    throw Exception('Request failed: $baseUrl/$endpoint (${res.statusCode}) ${bodySnippet}');
  }

  Future get(String endpoint) async {
    final res = await http.get(Uri.parse("$baseUrl/$endpoint"), headers: headers);
    return _handleResponse(res, endpoint);
  }

  Future post(String endpoint, Map data) async {
    final res = await http.post(
      Uri.parse("$baseUrl/$endpoint"),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(res, endpoint);
  }

  Future put(String endpoint, Map data) async {
    final res = await http.put(
      Uri.parse("$baseUrl/$endpoint"),
      headers: headers,
      body: jsonEncode(data),
    );
    return _handleResponse(res, endpoint);
  }

  Future delete(String endpoint) async {
    final res = await http.delete(Uri.parse("$baseUrl/$endpoint"), headers: headers);
    return _handleResponse(res, endpoint);
  }
}