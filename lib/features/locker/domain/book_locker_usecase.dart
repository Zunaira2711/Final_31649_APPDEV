import 'locker_repository.dart';

class LockersactionException implements Exception {
  final String message;
  LockersactionException(this.message);

  @override
  String toString() => message;
}

class Booklockerusecase {
  final Lockerrepository repo;

  Booklockerusecase(this.repo);

  Future<void> call({required String lockerid, required String uid}) {
    return repo.booklocker(lockerid: lockerid, uid: uid);
  }
}

