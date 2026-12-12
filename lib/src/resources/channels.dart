import '../http/http_client.dart';

/// @see omniderrest/routes/channelRoutes.js
class Channels {
  Channels(this._http);

  final HttpClient _http;

  Future<Map<String, dynamic>> list([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    for (final key in ['page', 'platform']) {
      if (params != null && params.containsKey(key) && params[key] != null) {
        query[key] = params[key];
      }
    }
    if (params != null && params.containsKey('is_active') && params['is_active'] != null) {
      final active = params['is_active'];
      if (active is bool) {
        query['is_active'] = active ? 'true' : 'false';
      } else {
        query['is_active'] = active;
      }
    }
    return _http.get('/channels', query);
  }

  Future<Map<String, dynamic>> connection(String id) =>
      _http.get('/channels/${Uri.encodeComponent(id)}/connection');
}
