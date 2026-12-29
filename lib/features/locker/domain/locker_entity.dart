enum Lockerstate {
  available,
  booked,
}

class Locker {
  final String id; 
      final int lockernumber;
    final Lockerstate status;
  final String? bookedby;

  const Locker({
    required this.id,
      required this.lockernumber,
     required this.status,
       required this.bookedby,
  });

bool get isfree => status == Lockerstate.available && bookedby == null;

  bool ismine(String uid) => status == Lockerstate.booked && bookedby == uid;
}