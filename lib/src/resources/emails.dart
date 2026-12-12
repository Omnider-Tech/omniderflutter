import '../http/http_client.dart';

/// @see omniderrest/routes/emailRoutes.js
class Emails {
  Emails(this._http);

  final HttpClient _http;

  Future<Map<String, dynamic>> list([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    for (final key in [
      'page',
      'channel_id',
      'contact_id',
      'status',
      'search',
      'platform',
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
    return _http.get('/emails', query);
  }

  Future<Map<String, dynamic>> find([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    for (final key in ['contact_id', 'email', 'channel_id']) {
      if (params != null && params.containsKey(key) && params[key] != null) {
        query[key] = params[key];
      }
    }
    return _http.get('/emails/find', query);
  }

  Future<Map<String, dynamic>> messages(
    String id, [
    Map<String, dynamic>? params,
  ]) async {
    final query = <String, dynamic>{};
    if (params != null && params.containsKey('page') && params['page'] != null) {
      query['page'] = params['page'];
    }
    return _http.get('/emails/${Uri.encodeComponent(id)}/messages', query);
  }

  Future<Map<String, dynamic>> send(Map<String, dynamic> body) =>
      _http.post('/emails/send', body);

  Future<Map<String, dynamic>> reply(
    String conversationId,
    Map<String, dynamic> body,
  ) =>
      _http.post('/emails/${Uri.encodeComponent(conversationId)}/reply', body);

  Future<Map<String, dynamic>> status(String id) =>
      _http.get('/emails/${Uri.encodeComponent(id)}/status');
}
