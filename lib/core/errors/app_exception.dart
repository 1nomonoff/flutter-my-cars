sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Tarmoq xatosi. Qayta urinib ko\'ring.',
  ]);
}

class StorageException extends AppException {
  const StorageException([
    super.message = 'Ma\'lumotni saqlashda xatolik yuz berdi.',
  ]);
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}
