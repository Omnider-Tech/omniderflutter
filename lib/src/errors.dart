class OmniderException implements Exception {
  OmniderException(this.message);
  final String message;

  @override
  String toString() => 'OmniderException: $message';
}

class OmniderApiException extends OmniderException {
  OmniderApiException(super.message, {required this.statusCode, this.body});

  final int statusCode;
  final Object? body;
}
