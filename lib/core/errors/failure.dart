sealed class Failure {
  const Failure(this.message);

  final String message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Tarmoq xatosi. Qayta urinib ko\'ring.',
  ]);
}

class StorageFailure extends Failure {
  const StorageFailure([
    super.message = 'Ma\'lumotni saqlashda xatolik yuz berdi.',
  ]);
}

class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'Kutilmagan xatolik yuz berdi.',
  ]);
}
