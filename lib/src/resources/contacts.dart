import '../http/http_client.dart';

/// Contacts resource — mirrors omniderrest `/contacts` routes.
class Contacts {
  Contacts(this._http);

  final HttpClient _http;

  Future<Map<String, dynamic>> list([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    for (final key in ['page', 'search', 'channel_id', 'platform']) {
      if (params != null && params.containsKey(key) && params[key] != null) {
        query[key] = params[key];
      }
    }
    return _http.get('/contacts', query);
  }

  Future<Map<String, dynamic>> find([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    for (final key in ['phone', 'whatsapp', 'email']) {
      if (params != null && params.containsKey(key) && params[key] != null) {
        query[key] = params[key];
      }
    }
    return _http.get('/contacts/find', query);
  }

  Future<Map<String, dynamic>> retrieve(String id) =>
      _http.get('/contacts/${Uri.encodeComponent(id)}');

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) =>
      _http.post('/contacts', body);

  Future<Map<String, dynamic>> capture(Map<String, dynamic> body) =>
      _http.post('/contacts/capture', body);

  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> body) =>
      _http.put('/contacts/${Uri.encodeComponent(id)}', body);

  Future<Map<String, dynamic>> upsert(Map<String, dynamic> body) =>
      _http.put('/contacts/update', body);
}
