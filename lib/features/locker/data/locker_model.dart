import '../domain/locker_entity.dart';

class Lockermodel extends Locker {
  const Lockermodel({
    required super.id,
     required super.lockernumber,
       required super.status,
      required super.bookedby,
  });

factory Lockermodel.fromMap(String id, Map<String, dynamic> data) {
      final rawstatus = (data['status'] ?? 'available').toString();
   final parsed = rawstatus == 'booked' ? Lockerstate.booked : Lockerstate.available;
       final numVal = data['lockerNumber'];
  final lockerNo = numVal is int ? numVal : int.tryParse(numVal.toString()) ?? 0;

  return Lockermodel(
   id: id,
    lockernumber: lockerNo,
      status: parsed,
        bookedby: data['bookedby'] as String?,
    );
  }

Map<String, dynamic> toMap() {
    return {
    'lockernumber': lockernumber,
       'status': status == Lockerstate.booked ? 'booked' : 'available',
    'bookedby': bookedby,
    };
  }
}