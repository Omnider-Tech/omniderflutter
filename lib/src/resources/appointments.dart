import '../http/http_client.dart';

/// @see omniderrest/routes/appointmentRoutes.js
class Appointments {
  Appointments(this._http);

  final HttpClient _http;

  Future<Map<String, dynamic>> availability([Map<String, dynamic>? params]) async {
    final query = <String, dynamic>{};
    if (params != null && params.containsKey('date') && params['date'] != null) {
      query['date'] = params['date'];
    }
    return _http.get('/appointments/availability', query);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) =>
      _http.post('/appointments', body);

  Future<Map<String, dynamic>> retrieve(String id) =>
      _http.get('/appointments/${Uri.encodeComponent(id)}');

  /// PATCH /appointments/:id — defaults to status=cancelled
  Future<Map<String, dynamic>> cancel(
    String id, [
    Map<String, dynamic>? body,
  ]) =>
      _http.patch(
        '/appointments/${Uri.encodeComponent(id)}',
        body ?? <String, dynamic>{'status': 'cancelled'},
      );
}
