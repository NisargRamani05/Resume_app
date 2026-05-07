class AppException implements Exception {
  final String message;
  final String? code;

  AppException(this.message, [this.code]);

  @override
  String toString() {
    if (code != null) return '$code: $message';
    return message;
  }
}

class ValidationException extends AppException {
  ValidationException(String message) : super(message, 'VALIDATION_ERROR');
}

class StorageException extends AppException {
  StorageException(String message) : super(message, 'STORAGE_ERROR');
}

class NotFoundException extends AppException {
  NotFoundException(String message) : super(message, 'NOT_FOUND_ERROR');
}
