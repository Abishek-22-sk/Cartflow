import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

import '../models/shop_data.dart';

class StoreApi {
  StoreApi({http.Client? client}) : _client = client ?? http.Client();

  static const _defaultUrl = 'http://10.0.2.2:5000/api/store/data';
  static const _storeUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultUrl,
  );

  final http.Client _client;

  Future<ShopData> load(String driveAccessToken) async {
    final response = await _client
        .get(
          Uri.parse(_storeUrl),
          headers: {'Authorization': 'Bearer $driveAccessToken'},
        )
        .timeout(const Duration(seconds: 25));
    _checkResponse(response);
    return ShopData.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> save(String driveAccessToken, ShopData data) async {
    final response = await _client
        .put(
          Uri.parse(_storeUrl),
          headers: {
            'Authorization': 'Bearer $driveAccessToken',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data.toJson()),
        )
        .timeout(const Duration(seconds: 25));
    _checkResponse(response);
  }

  void close() => _client.close();

  void _checkResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;

    var message = 'Store request failed (${response.statusCode}).';
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic> && body['message'] is String) {
        message = body['message'] as String;
      }
    } on FormatException {
      if (response.statusCode == 401) {
        message = 'Google Drive authorization expired. Connect Drive again.';
      }
    }
    throw StoreApiException(message);
  }

  String get connectionHint =>
      'Could not reach the CartFlow API at $_storeUrl. '
      'For a physical phone, use your computer’s Wi-Fi IPv4 address and '
      'make sure both devices are on the same network.';
}

class StoreApiException implements Exception {
  const StoreApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
