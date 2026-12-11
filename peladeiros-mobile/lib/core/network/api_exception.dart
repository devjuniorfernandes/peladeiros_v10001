class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errorCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final String? errorCode;
  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => message;
}
