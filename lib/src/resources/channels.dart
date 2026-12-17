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

  Future<Map<String, dynamic>> ai(String id) => _http.get(_aiPath(id));

  Future<Map<String, dynamic>> updateAi(String id, Map<String, dynamic> body) =>
      _http.patch(_aiPath(id), body);

  Future<Map<String, dynamic>> persona(String id) => _http.get(_personaPath(id));

  Future<Map<String, dynamic>> updatePersona(String id, Map<String, dynamic> body) =>
      _http.patch(_personaPath(id), body);

  Future<Map<String, dynamic>> autoLabel(String id) => _http.get(_autoLabelPath(id));

  Future<Map<String, dynamic>> updateAutoLabel(String id, Map<String, dynamic> body) =>
      _http.patch(_autoLabelPath(id), body);

  Future<Map<String, dynamic>> sessionReminder(String id) =>
      _http.get(_sessionReminderPath(id));

  Future<Map<String, dynamic>> updateSessionReminder(
    String id,
    Map<String, dynamic> body,
  ) =>
      _http.patch(_sessionReminderPath(id), body);

  String _aiPath(String id) => '/channels/${Uri.encodeComponent(id)}/ai';

  String _personaPath(String id) => '${_aiPath(id)}/persona';

  String _autoLabelPath(String id) => '${_aiPath(id)}/auto-label';

  String _sessionReminderPath(String id) => '${_aiPath(id)}/session-reminder';
}
