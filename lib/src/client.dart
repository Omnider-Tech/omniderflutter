import 'package:http/http.dart' as http;

import 'http/http_client.dart';
import 'resources/contacts.dart';
import 'resources/oauth.dart';

class OmniderClient {
  OmniderClient({
    required this.apiKey,
    String baseUri = defaultBaseUri,
    Duration timeout = const Duration(seconds: 30),
    http.Client? httpClient,
  }) : baseUri = baseUri.replaceAll(RegExp(r'/$'), '') {
    _http = HttpClient(
      baseUri: this.baseUri,
      apiKey: apiKey,
      timeout: timeout,
      client: httpClient,
    );
    contacts = Contacts(_http);
    oauth = OAuth(_http);
  }

  static const String defaultBaseUri = 'https://rest.omnider.com';

  final String apiKey;
  final String baseUri;
  late final HttpClient _http;
  late final Contacts contacts;
  late final OAuth oauth;

  void close() => _http.close();
}
