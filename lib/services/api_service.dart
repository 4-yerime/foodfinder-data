import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Error with a message that is safe to show to the user.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => 'ApiException: $message';
}

/// Talks to the remote menu service over HTTP. It only returns raw JSON text;
/// converting it to models is the repository's job.
class ApiService {
  /// The URL is passed at build time (--dart-define=MENU_API_URL=...),
  /// so no address or secret is hard-coded in the source.
  static const String menuUrl = String.fromEnvironment('MENU_API_URL');
  static const Duration timeout = Duration(seconds: 8);

  final http.Client _client;
  final String _url;

  ApiService({http.Client? client, String url = menuUrl})
    : _client = client ?? http.Client(),
      _url = url;

  /// False when the app is built without MENU_API_URL (simulated data only).
  bool get isConfigured => _url.isNotEmpty;

  Future<String> fetchRestaurantsJson() async {
    if (_url.isEmpty) {
      throw const ApiException('No menu server configured');
    }
    try {
      final response = await _client.get(Uri.parse(_url)).timeout(timeout);
      if (response.statusCode == 200) {
        return response.body;
      }
      if (response.statusCode == 404) {
        throw const ApiException('Menu data not found on the server');
      }
      if (response.statusCode >= 500) {
        throw const ApiException('The menu server is unavailable right now');
      }
      throw ApiException('Unexpected server response (${response.statusCode})');
    } on TimeoutException {
      throw const ApiException('The server took too long to respond');
    } on SocketException {
      throw const ApiException('No internet connection');
    } on http.ClientException {
      throw const ApiException('Could not reach the menu server');
    }
  }
}
