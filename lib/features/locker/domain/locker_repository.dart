import 'locker_entity.dart';

abstract class Lockerrepository {
  Stream<List<Locker>> watchLockers();
   Future<void> booklocker({required String lockerid, required String uid});
    Future<void> releaselocker({required String lockerid, required String uid});
}


