import 'dart:convert';

import 'package:http/http.dart' as http;

import '../errors.dart';

class HttpClient {
  HttpClient({
    required this.baseUri,
    required this.apiKey,
    this.timeout = const Duration(seconds: 30),
    http.Client? client,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  final String baseUri;
  final String apiKey;
  final Duration timeout;
  final http.Client _client;
  final bool _ownsClient;

  void close() {
    if (_ownsClient) _client.close();
  }

  Future<Map<String, dynamic>> get(String path, [Map<String, dynamic>? query]) =>
      request('GET', path, query: query, isPublic: false);

  Future<Map<String, dynamic>> post(String path, [Map<String, dynamic>? body]) =>
      request('POST', path, body: body, isPublic: false);

  Future<Map<String, dynamic>> postPublic(String path, [Map<String, dynamic>? body]) =>
      request('POST', path, body: body, isPublic: true);

  Future<Map<String, dynamic>> put(String path, [Map<String, dynamic>? body]) =>
      request('PUT', path, body: body, isPublic: false);

  Future<Map<String, dynamic>> patch(String path, [Map<String, dynamic>? body]) =>
      request('PATCH', path, body: body, isPublic: false);

  Future<Map<String, dynamic>> delete(String path, [Map<String, dynamic>? query]) =>
      request('DELETE', path, query: query, isPublic: false);

  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
    bool isPublic = false,
  }) async {
    final root = baseUri.replaceAll(RegExp(r'/$'), '');
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    var uri = Uri.parse('$root$normalizedPath');
    final qs = _buildQuery(query);
    if (qs.isNotEmpty) {
      uri = Uri.parse('$uri?$qs');
    }

    final headers = <String, String>{'Accept': 'application/json'};
    if (!isPublic && apiKey.isNotEmpty) {
      headers['Authorization'] = 'Bearer $apiKey';
      headers['X-API-Token'] = apiKey;
    }

    late http.Response response;
    try {
      final req = http.Request(method, uri);
      req.headers.addAll(headers);
      if (body != null) {
        req.headers['Content-Type'] = 'application/json';
        req.body = jsonEncode(body);
      }
      final streamed = await _client.send(req).timeout(timeout);
      response = await http.Response.fromStream(streamed);
    } on Exception catch (e) {
      throw OmniderException(e.toString());
    }

    Object? parsed;
    if (response.body.isNotEmpty) {
      try {
        parsed = jsonDecode(response.body);
      } catch (_) {
        parsed = response.body;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw OmniderApiException(
        _messageFromBody(parsed, response.statusCode),
        statusCode: response.statusCode,
        body: parsed,
      );
    }

    if (parsed == null) return <String, dynamic>{};
    if (parsed is String) return <String, dynamic>{'raw': parsed};
    if (parsed is Map<String, dynamic>) return parsed;
    if (parsed is Map) return Map<String, dynamic>.from(parsed);
    return <String, dynamic>{'data': parsed};
  }

  String _buildQuery(Map<String, dynamic>? query) {
    if (query == null || query.isEmpty) return '';
    final parts = <String>[];
    query.forEach((key, value) {
      if (value == null) return;
      if (value is Iterable && value is! String) {
        for (final item in value) {
          if (item == null) continue;
          parts.add('${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(item.toString())}');
        }
      } else {
        parts.add('${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(value.toString())}');
      }
    });
    return parts.join('&');
  }

  String _messageFromBody(Object? body, int status) {
    if (body is Map) {
      final error = body['error'];
      if (error is String && error.isNotEmpty) return error;
      final message = body['message'];
      if (message is String && message.isNotEmpty) return message;
    }
    if (body is String && body.isNotEmpty) return body;
    return 'Omnider API request failed with status $status';
  }
}
