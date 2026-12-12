import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:omnider/omnider.dart';

void main() {
  Map<String, dynamic> okList() => {
    'success': true,
    'data': [
      {'id': 'x1', 'name': 'A'},
    ],
    'meta': {'total': 1, 'page': 1, 'limit': 500, 'pages': 1},
  };

  test('labels.list GET /labels', () async {
    http.Request? captured;
    final mock = MockClient((request) async {
      captured = request;
      return http.Response(jsonEncode(okList()), 200, headers: {'content-type': 'application/json'});
    });

    final client = OmniderClient(
      apiKey: 'od_test',
      baseUri: 'https://rest.example.test',
      httpClient: mock,
    );
    final res = await client.labels.list({'page': 2});
    client.close();

    expect(captured!.method, 'GET');
    expect(captured!.url.path, '/labels');
    expect(captured!.url.queryParameters['page'], '2');
    expect((res['data'] as List).first['id'], 'x1');
  });

  test('templates.list serializes is_active bool', () async {
    final requests = <http.Request>[];
    final mock = MockClient((request) async {
      requests.add(request);
      if (request.url.pathSegments.contains('t1')) {
        return http.Response(
          jsonEncode({'success': true, 'data': {'id': 't1', 'title': 'Hi'}}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response(jsonEncode(okList()), 200, headers: {'content-type': 'application/json'});
    });

    final client = OmniderClient(
      apiKey: 'od_test',
      baseUri: 'https://rest.example.test',
      httpClient: mock,
    );
    await client.templates.list({
      'page': 1,
      'search': 'siparis',
      'message_type': 'text',
      'is_active': true,
      'tag': 'order',
    });
    final detail = await client.templates.retrieve('t1');
    client.close();

    expect(requests[0].url.path, '/templates');
    expect(requests[0].url.queryParameters['is_active'], 'true');
    expect(requests[0].url.queryParameters['tag'], 'order');
    expect(requests[1].url.path, '/templates/t1');
    expect((detail['data'] as Map)['id'], 't1');
  });
}