import 'locker_repository.dart';

class Releaselockerusecase {
  final Lockerrepository repo;

  Releaselockerusecase(this.repo);

  Future<void> call({required String lockerid, required String uid}) {
    return repo.releaselocker(lockerid: lockerid, uid: uid);
  }
}
