import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/firestore_locker_repository.dart';
import '../domain/book_locker_usecase.dart';
import '../domain/locker_entity.dart';
import '../domain/locker_repository.dart';
import '../domain/release_locker_usecase.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final lockerrepositoryProvider = Provider<Lockerrepository>((ref) {return FirestoreLockerRepository(ref.watch(firestoreProvider));
});

final booklockerusecaseProvider = Provider<Booklockerusecase>((ref) {
return Booklockerusecase(ref.watch(lockerrepositoryProvider));
});

final releaselockerusecaseProvider = Provider<Releaselockerusecase>((ref) {
     return Releaselockerusecase(ref.watch(lockerrepositoryProvider));
});

final lockersStreamProvider = StreamProvider<List<Locker>>((ref) {
  return ref.watch(lockerrepositoryProvider).watchLockers();
});

class Lockeractionstate {
  final bool busy;
    final String? error;
      final String? lastmsg;

  const Lockeractionstate({
    this.busy = false,
       this.error,
         this.lastmsg,
  });

  Lockeractionstate copyWith({
    bool? busy,
     String? error,
       String? lastmsg,
     bool clearError = false,
  }) {
    return Lockeractionstate(
    busy: busy ?? this.busy,
        error: clearError ? null : (error ?? this.error),
      lastmsg: lastmsg ?? this.lastmsg,
    );
  }
}

class LockerActionNotifier extends StateNotifier<Lockeractionstate> {
   final Booklockerusecase _book;
  final Releaselockerusecase _release;

  LockerActionNotifier(this._book, this._release)
  : super(const Lockeractionstate());

  Future<bool> book(String lockerid, String uid) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
    await _book(lockerid: lockerid, uid: uid);
       state = state.copyWith(busy: false, lastmsg: 'Booked');
    return true;
    } catch (e) {
        state = state.copyWith(busy: false, error: e.toString());
      return false;
    }
  }

  Future<bool> release(String lockerid, String uid) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await _release(lockerid: lockerid, uid: uid);
        state = state.copyWith(busy: false, lastmsg: 'Released');
         return true;
    } catch (e) {
       state = state.copyWith(busy: false, error: e.toString());
       return false;
    }
  }
}

final lockerActionProvider =
  StateNotifierProvider<LockerActionNotifier, Lockeractionstate>((ref) {
  return LockerActionNotifier(
    ref.watch(booklockerusecaseProvider),
     ref.watch(releaselockerusecaseProvider),
  );
});
