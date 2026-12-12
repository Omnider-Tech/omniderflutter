import '../http/http_client.dart';

/// @see omniderrest/routes/whatsappTemplateRoutes.js
class WhatsappTemplates {
  WhatsappTemplates(this._http);

  final HttpClient _http;

  Future<Map<String, dynamic>> list([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    for (final key in [
      'channel_id',
      'page',
      'search',
      'language',
      'meta_status',
      'local_status',
    ]) {
      if (params != null && params.containsKey(key) && params[key] != null) {
        query[key] = params[key];
      }
    }
    return _http.get('/whatsapp-templates', query);
  }

  Future<Map<String, dynamic>> retrieve(String id) =>
      _http.get('/whatsapp-templates/${Uri.encodeComponent(id)}');
}