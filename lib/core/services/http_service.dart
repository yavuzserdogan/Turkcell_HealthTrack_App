import 'dart:convert';
import 'package:http/http.dart' as http;

class HttpService {
  // Android emulator için 10.0.2.2, gerçek cihaz için bilgisayarın IP adresi kullanılmalı
  static const String baseUrl = "http://10.0.2.2:5094/api";

  // GET request
  static Future<dynamic> get(String endpoint) async {
    // Endpoint'ten başındaki / karakterini temizle
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint.substring(1) : endpoint;
    final response = await http.get(
      Uri.parse('$baseUrl/$cleanEndpoint'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    return _processResponse(response);
  }

  // POST request
  static Future<dynamic> post(String endpoint, Map<String, dynamic> data) async {
    // Endpoint'ten başındaki / karakterini temizle
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint.substring(1) : endpoint;
    final response = await http.post(
      Uri.parse('$baseUrl/$cleanEndpoint'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(data),
    );

    return _processResponse(response);
  }

  // Error handler
  static dynamic _processResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
          "Request failed: ${response.statusCode} — ${response.body}");
    }
  }
}
