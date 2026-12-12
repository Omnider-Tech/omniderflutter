import '../http/http_client.dart';

/// @see omniderrest/routes/callRoutes.js
class Calls {
  Calls(this._http);

  final HttpClient _http;

  Future<Map<String, dynamic>> list([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    for (final key in [
      'page',
      'limit',
      'channel_id',
      'direction',
      'status',
      'from',
      'to',
    ]) {
      if (params != null && params.containsKey(key) && params[key] != null) {
        query[key] = params[key];
      }
    }
    return _http.get('/calls', query);
  }

  Future<Map<String, dynamic>> retrieve(String id) =>
      _http.get('/calls/${Uri.encodeComponent(id)}');

  Future<Map<String, dynamic>> dial(Map<String, dynamic> body) =>
      _http.post('/calls/dial', body);
}
