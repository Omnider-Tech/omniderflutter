import '../http/http_client.dart';

/// @see omniderrest/routes/messageRoutes.js
class Messages {
  Messages(this._http);

  final HttpClient _http;

  Future<Map<String, dynamic>> status(String id) =>
      _http.get('/messages/${Uri.encodeComponent(id)}/status');
}
