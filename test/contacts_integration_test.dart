import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:omnider/omnider.dart';

Map<String, String> loadDotEnv() {
  final file = File('.env');
  final out = <String, String>{};
  if (!file.existsSync()) return out;
  for (final raw in file.readAsLinesSync()) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#') || !line.contains('=')) continue;
    final i = line.indexOf('=');
    final key = line.substring(0, i).trim();
    var value = line.substring(i + 1).trim();
    if ((value.startsWith('"') && value.endsWith('"')) ||
        (value.startsWith("'") && value.endsWith("'"))) {
      value = value.substring(1, value.length - 1);
    }
    if (key.isNotEmpty) out[key] = value;
  }
  return out;
}

void main() {
  final env = <String, String>{...loadDotEnv(), ...Platform.environment};
  final token = env['OMNIDER_API_TOKEN'] ?? '';
  final baseUri = env['OMNIDER_BASE_URI'] ?? '';
  final missing = token.isEmpty || baseUri.isEmpty;

  test(
    'lists contacts against live API',
    () async {
      final client = OmniderClient(apiKey: token, baseUri: baseUri);
      addTearDown(client.close);
      final response = await client.contacts.list({'page': 1});
      expect(response['success'], isTrue);
      expect(response['data'], isA<List>());
    },
    skip: missing
        ? 'Set OMNIDER_BASE_URI and OMNIDER_API_TOKEN in .env (see .env.example).'
        : false,
  );
}
