import '../http/http_client.dart';

/// @see omniderrest/routes/labelRoutes.js
class Labels {
  Labels(this._http);

  final HttpClient _http;

  Future<Map<String, dynamic>> list([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    if (params != null && params.containsKey('page') && params['page'] != null) {
      query['page'] = params['page'];
    }
    return _http.get('/labels', query);
  }
}