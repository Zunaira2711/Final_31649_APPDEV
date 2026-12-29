import 'package:exam_starter/features/locker/domain/book_locker_usecase.dart';
import 'package:exam_starter/features/locker/domain/locker_entity.dart';
import 'package:exam_starter/features/locker/domain/locker_repository.dart';
import 'package:exam_starter/features/locker/domain/release_locker_usecase.dart';
import 'package:exam_starter/features/locker/domain/release_locker_usecase.dart';
import 'package:exam_starter/features/locker/presentation/lockers_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class Testlockerrepository extends Mock implements Lockerrepository {}

void main() {
  late Testlockerrepository repo;
  late LockerActionNotifier notifier;

  setUp(() {
    repo = Testlockerrepository();
      notifier = LockerActionNotifier(
      Booklockerusecase(repo),
        Releaselockerusecase(repo),
    );
  });

  test('rejects booking an already-taken locker', () async {
    when(() => repo.booklocker(lockerid: 'l1', uid: 'u1'))
        .thenThrow(LockersactionException('Locker is already booked'));

    final ok = await notifier.book('l1', 'u1');

    expect(ok, isFalse);
    expect(notifier.state.error, contains('already booked'));
  });

  test('reject the booking when  some   user already holds another locker', () async {
    when(() => repo.booklocker(lockerid: 'l2', uid: 'u1'))
        .thenThrow(LockersactionException('You already hold a locker'));

    final ok = await notifier.book('l2', 'u1');

    expect(ok, isFalse);
    expect(notifier.state.error, contains('already hold'));
  });

  test('rejects releasing a locker owned by another student', () async {
    when(() => repo.releaselocker(lockerid: 'l1', uid: 'u2'))
  .thenThrow(LockersactionException('Cannot release someone elses locker'));

    final ok = await notifier.release('l1', 'u2');

    expect(ok, isFalse);
    expect(notifier.state.error, contains('someone else'));
  });

  test('books and releases own locker cleanly', () async {
    when(() => repo.booklocker(lockerid: 'l3', uid: 'u1')).thenAnswer((_) async {});
      when(() => repo.releaselocker(lockerid: 'l3', uid: 'u1')).thenAnswer((_) async {});
 
    expect(await notifier.book('l3', 'u1'), isTrue);
      expect(await notifier.release('l3', 'u1'), isTrue);
        expect(Lockerstate.available.name, 'available');
  });
}