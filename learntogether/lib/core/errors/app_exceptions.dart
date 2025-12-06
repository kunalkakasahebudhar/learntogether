// Custom exceptions for the application
class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, {this.code});

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException([String message = 'Network error occurred'])
    : super(message, code: 'NETWORK_ERROR');
}

class AuthException extends AppException {
  AuthException([String message = 'Authentication failed'])
    : super(message, code: 'AUTH_ERROR');
}

class ValidationException extends AppException {
  ValidationException([String message = 'Validation failed'])
    : super(message, code: 'VALIDATION_ERROR');
}
