import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// Small wrapper around the `http` package.
/// Every service uses it, so timeouts, network errors, status codes
/// and JSON decoding are handled in one place.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  // Injectable so unit tests can pass a MockClient.
  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 15);

  Future<dynamic> getJson(
    Uri uri, {
    required String apiName,
    Map<String, String>? headers,
  }) async {
    final http.Response response;
    try {
      response = await _client.get(uri, headers: headers).timeout(_timeout);
    } on TimeoutException {
      throw ApiException(
          ApiErrorType.timeout, '$apiName took too long to answer.');
    } on http.ClientException {
      // http wraps SocketException (mobile) and XHR errors (web)
      // into a ClientException.
      throw const ApiException(ApiErrorType.noInternet,
          'No internet connection. Check your network and try again.');
    }

    if (response.statusCode != 200) {
      throw ApiException.fromStatus(response.statusCode, apiName);
    }

    try {
      // bodyBytes + utf8 so accents (Côte d'Ivoire) are not broken.
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException(
          ApiErrorType.badResponse, '$apiName did not return valid JSON.');
    }
  }
}
