import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../errors.dart';
import '../http/http_client.dart';

const _verifierAlphabet =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';

final _verifierPattern = RegExp(r'^[A-Za-z0-9\-._~]+$');

/// OAuth 2.1 Authorization Code + PKCE (S256).
class OAuth {
  OAuth(this._http);

  final HttpClient _http;
  final Random _random = Random.secure();

  Map<String, dynamic> createAuthorizationUrl([Map<String, dynamic>? params]) {
    params ??= <String, dynamic>{};
    final clientId = _trim(params['client_id']);
    final redirectUri = _trim(params['redirect_uri']);
    if (clientId.isEmpty) {
      throw OmniderException('client_id is required.');
    }
    if (redirectUri.isEmpty) {
      throw OmniderException('redirect_uri is required.');
    }

    var state = _trim(params['state']);
    if (state.isEmpty) state = _randomUrlSafe(32);

    var verifier = _trim(params['code_verifier']);
    if (verifier.isEmpty) verifier = _randomUrlSafe(64);
    _assertValidCodeVerifier(verifier);
    final challenge = _codeChallengeS256(verifier);

    final query = <String, String>{
      'response_type': 'code',
      'client_id': clientId,
      'redirect_uri': redirectUri,
      'state': state,
      'code_challenge': challenge,
      'code_challenge_method': 'S256',
    };
    if (params.containsKey('scope') &&
        params['scope'] != null &&
        params['scope'] != '') {
      query['scope'] = _normalizeScope(params['scope']);
    }

    final url = '${_http.baseUri}/oauth/authorize?${_buildQuery(query)}';
    return <String, dynamic>{
      'url': url,
      'state': state,
      'code_verifier': verifier,
      'code_challenge': challenge,
    };
  }

  Future<Map<String, dynamic>> exchangeCode(Map<String, dynamic> params) {
    final code = _trim(params['code']);
    final redirectUri = _trim(params['redirect_uri']);
    final clientId = _trim(params['client_id']);
    final verifier = params['code_verifier']?.toString() ?? '';
    if (code.isEmpty ||
        redirectUri.isEmpty ||
        clientId.isEmpty ||
        verifier.isEmpty) {
      throw OmniderException(
        'code, redirect_uri, client_id, and code_verifier are required.',
      );
    }
    return _http.postPublic('/oauth/token', <String, dynamic>{
      'grant_type': 'authorization_code',
      'code': code,
      'redirect_uri': redirectUri,
      'client_id': clientId,
      'code_verifier': verifier,
    });
  }

  Future<Map<String, dynamic>> refresh(Map<String, dynamic> params) {
    final refreshToken = _trim(params['refresh_token']);
    final clientId = _trim(params['client_id']);
    if (refreshToken.isEmpty || clientId.isEmpty) {
      throw OmniderException('refresh_token and client_id are required.');
    }
    return _http.postPublic('/oauth/token', <String, dynamic>{
      'grant_type': 'refresh_token',
      'refresh_token': refreshToken,
      'client_id': clientId,
    });
  }

  String _normalizeScope(Object? scope) {
    if (scope is Iterable && scope is! String) {
      return scope
          .map((e) => e?.toString().trim() ?? '')
          .where((s) => s.isNotEmpty)
          .join(' ');
    }
    return scope?.toString().trim() ?? '';
  }

  void _assertValidCodeVerifier(String verifier) {
    if (verifier.length < 43 ||
        verifier.length > 128 ||
        !_verifierPattern.hasMatch(verifier)) {
      throw OmniderException(
        'code_verifier must be 43–128 characters from [A-Za-z0-9-._~].',
      );
    }
  }

  String _codeChallengeS256(String verifier) {
    final bytes = sha256.convert(verifier.codeUnits).bytes;
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  String _randomUrlSafe(int length) {
    final buffer = StringBuffer();
    for (var i = 0; i < length; i++) {
      buffer.write(_verifierAlphabet[_random.nextInt(_verifierAlphabet.length)]);
    }
    return buffer.toString();
  }

  String _buildQuery(Map<String, String> query) => query.entries
      .map(
        (e) =>
            '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}',
      )
      .join('&');

  String _trim(Object? value) => value?.toString().trim() ?? '';
}