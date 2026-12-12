import '../http/http_client.dart';

/// @see omniderrest/routes/agentRoutes.js
class Agents {
  Agents(this._http);

  final HttpClient _http;

  Future<Map<String, dynamic>> list([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    for (final key in ['page', 'department_id']) {
      if (params != null && params.containsKey(key) && params[key] != null) {
        query[key] = params[key];
      }
    }
    return _http.get('/agents', query);
  }
}