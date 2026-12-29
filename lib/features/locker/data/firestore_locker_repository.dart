import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/book_locker_usecase.dart';
import '../domain/locker_entity.dart';
import '../domain/locker_repository.dart';
import 'locker_model.dart';

class FirestoreLockerRepository implements Lockerrepository {
   
   final FirebaseFirestore db;

FirestoreLockerRepository(this.db);

  @override
  Stream<List<Locker>> watchLockers() {
    return db
         .collection('lockers')
          .orderBy('lockernumber')
           .snapshots()
            .map((snap) {
     final list = <Locker>[];
       for (final doc in snap.docs) {
        list.add(Lockermodel.fromMap(doc.id, doc.data()));
      }
       return list;
    });
  }

  @override
  Future<void> booklocker({required String lockerid, required String uid}) async {
    final lockerref = db.collection('lockers').doc(lockerid);
      final bookingscol = db.collection('bookings');

    await db.runTransaction((tx) async {
      final existingSnap = await bookingscol
           .where('userId', isEqualTo: uid)
          .where('active', isEqualTo: true)
           .limit(1)
          .get();

      if (existingSnap.docs.isNotEmpty) {
        throw LockersactionException('You already hold a locker');
      }

    final lockersnap = await tx.get(lockerref);
      if (!lockersnap.exists) {
        throw LockersactionException('Locker not found');
      }

      final data = lockersnap.data() ?? {};
       final status = data['status'] as String? ?? 'available';
        final bookedBy = data['bookedBy'] as String?;

    if (status != 'available' || bookedBy != null) {
        throw LockersactionException('Locker is already booked');
      }

    tx.update(lockerref, {
        'status': 'booked',
         'bookedby': uid,
      });

    final bookingdoc = bookingscol.doc();
      tx.set(bookingdoc, {
       'lockerid': lockerid,
        'lockernumber': data['lockernumber'],
          'userId': uid,
        'active': true,
         'createdat': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> releaselocker({required String lockerid, required String uid}) async {
    final lockerref = db.collection('lockers').doc(lockerid);
    final bookingscol = db.collection('bookings');

    await db.runTransaction((tx) async {
      final lockersnap = await tx.get(lockerref);
      if (!lockersnap.exists) {
        throw LockersactionException('Locker not found');
      }

      final data = lockersnap.data() ?? {};
      final bookedby = data['bookedby'] as String?;
      if (bookedby != uid) {
        throw LockersactionException('Cannot release someone elses locker');
      }

      tx.update(lockerref, {
         'status':'available',
        'bookedby':null,
      });

      final activebookings = await bookingscol
          .where('lockerid', isEqualTo: lockerid)
          .where('userId', isEqualTo: uid)
          .where('active', isEqualTo: true)
          .get();

      for (final d in activebookings.docs) {
        tx.update(d.reference, {
          'active': false,
          'releasedat': FieldValue.serverTimestamp(),
        });
      }
    });
  }
}
    