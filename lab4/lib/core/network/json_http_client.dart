import 'dart:convert';c

import 'package:http/http.dart' as http;

class JsonHttpClient {
  const JsonHttpClient(
    this._client, {
    this.timeout = const Duration(seconds: 45),
  });

  final http.Client _client;
  final Duration timeout;

  Future<Map<String, dynamic>> get(Uri uri) async {
    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpResponseException(response.statusCode);
    }

    final json = jsonDecode(utf8.decode(response.bodyBytes));
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }
    return json;
  }
}

class HttpResponseException implements Exception {
  const HttpResponseException(this.statusCode);

  final int statusCode;
}
