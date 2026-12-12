import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omnider/omnider.dart';

void main() {
  const rfcVerifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';
  const rfcChallenge = 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM';

  test('createAuthorizationUrl builds PKCE S256 link', () {
    final client = OmniderClient(apiKey: '', baseUri: 'https://rest.example.test');
    final result = client.oauth.createAuthorizationUrl(<String, dynamic>{
      'client_id': 'omnider-mcp',
      'redirect_uri': 'https://app.example.com/oauth/callback',
      'scope': <String>['contacts:list', 'messages:send'],
      'state': 'demo-state',
      'code_verifier': rfcVerifier,
    });

    expect(result['code_verifier'], rfcVerifier);
    expect(result['code_challenge'], rfcChallenge);
    expect(result['state'], 'demo-state');

    final uri = Uri.parse(result['url'] as String);
    expect(uri.path, '/oauth/authorize');
    expect(uri.queryParameters['response_type'], 'code');
    expect(uri.queryParameters['client_id'], 'omnider-mcp');
    expect(uri.queryParameters['redirect_uri'], 'https://app.example.com/oauth/callback');
    expect(uri.queryParameters['scope'], 'contacts:list messages:send');
    expect(uri.queryParameters['code_challenge'], rfcChallenge);
    expect(uri.queryParameters['code_challenge_method'], 'S256');
  });

  test('createAuthorizationUrl requires client_id', () {
    final client = OmniderClient(apiKey: '', baseUri: 'https://rest.example.test');
    expect(
      () => client.oauth.createAuthorizationUrl(<String, dynamic>{
        'client_id': '',
        'redirect_uri': 'https://app.example.com/cb',
      }),
      throwsA(isA<OmniderException>()),
    );
  });

  test('allows empty api key for OAuth bootstrap', () {
    final client = OmniderClient(apiKey: '');
    expect(client.apiKey, '');
    expect(client.oauth, isNotNull);
  });

  test('code challenge matches sha256 base64url', () {
    final digest = sha256.convert(rfcVerifier.codeUnits).bytes;
    final challenge = base64Url.encode(digest).replaceAll('=', '');
    expect(challenge, rfcChallenge);
  });
}