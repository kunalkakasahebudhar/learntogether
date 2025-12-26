// Custom exceptions for the application
class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, {this.code});

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException([super.message = 'Network error occurred'])
    : super(code: 'NETWORK_ERROR');
}

class AuthException extends AppException {
  AuthException([super.message = 'Authentication failed'])
    : super(code: 'AUTH_ERROR');
}

class ValidationException extends AppException {
  ValidationException([super.message = 'Validation failed'])
    : super(code: 'VALIDATION_ERROR');
}
