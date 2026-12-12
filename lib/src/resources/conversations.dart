import '../http/http_client.dart';

/// @see omniderrest/routes/conversationRoutes.js
class Conversations {
  Conversations(this._http);

  final HttpClient _http;

  Future<Map<String, dynamic>> list([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    for (final key in [
      'page',
      'channel_id',
      'contact_id',
      'platform',
      'status',
      'search',
    ]) {
      if (params != null && params.containsKey(key) && params[key] != null) {
        query[key] = params[key];
      }
    }
    if (params != null && params.containsKey('unread') && params['unread'] != null) {
      final unread = params['unread'];
      if (unread is bool) {
        query['unread'] = unread ? 'true' : 'false';
      } else {
        query['unread'] = unread;
      }
    }
    return _http.get('/conversations', query);
  }

  Future<Map<String, dynamic>> find([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    for (final key in ['contact_id', 'phone', 'channel_id']) {
      if (params != null && params.containsKey(key) && params[key] != null) {
        query[key] = params[key];
      }
    }
    return _http.get('/conversations/find', query);
  }

  Future<Map<String, dynamic>> messages(
    String id, [
    Map<String, dynamic>? params,
  ]) async {
    final query = <String, dynamic>{};
    if (params != null && params.containsKey('page') && params['page'] != null) {
      query['page'] = params['page'];
    }
    return _http.get('/conversations/${Uri.encodeComponent(id)}/messages', query);
  }

  Future<Map<String, dynamic>> send(Map<String, dynamic> body) =>
      _http.post('/conversations/send', body);

  Future<Map<String, dynamic>> assign(String id, Map<String, dynamic> body) =>
      _http.patch('/conversations/${Uri.encodeComponent(id)}/assign', body);

  Future<Map<String, dynamic>> close(String id) =>
      _http.patch('/conversations/${Uri.encodeComponent(id)}/close');

  Future<Map<String, dynamic>> reopen(String id) =>
      _http.patch('/conversations/${Uri.encodeComponent(id)}/reopen');

  Future<Map<String, dynamic>> addLabel(String id, String labelId) =>
      _http.put(
        '/conversations/${Uri.encodeComponent(id)}/labels/${Uri.encodeComponent(labelId)}',
      );

  Future<Map<String, dynamic>> removeLabel(String id, String labelId) =>
      _http.delete(
        '/conversations/${Uri.encodeComponent(id)}/labels/${Uri.encodeComponent(labelId)}',
      );
}
