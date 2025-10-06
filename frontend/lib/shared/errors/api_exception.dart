class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool needsActivation;

  ApiException({
    required this.message,
    this.statusCode,
    this.needsActivation = false,
  });

  @override
  String toString() => 'ApiException: $message (Status Code: $statusCode)';
}
