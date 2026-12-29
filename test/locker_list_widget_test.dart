import 'package:exam_starter/features/locker/domain/locker_entity.dart';
import 'package:exam_starter/features/locker/domain/locker_repository.dart';
import 'package:exam_starter/features/locker/presentation/locker_list_screen.dart';
import 'package:exam_starter/features/locker/presentation/lockers_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class FakeLockerRepo extends Mock implements Lockerrepository {}

void main() {
  testWidgets('renders lockers with distinct states and release only on own locker', (tester) async {
    final repo = FakeLockerRepo();
    when(() => repo.watchLockers()).thenAnswer(
      (_) => Stream.value([
        const Locker(id: '1', lockernumber: 1, status: Lockerstate.available, bookedby: null),
          const Locker(id: '2', lockernumber: 2, status: Lockerstate.booked, bookedby: 'me'),
             const Locker(id: '3', lockernumber: 3, status: Lockerstate.booked, bookedby: 'other'),
      ]),
    );

    await tester.pumpWidget(
      ProviderScope(
           overrides: [
            lockerrepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(home: Lockerlistscreen(uid: 'me')),
      ),
    );

   await tester.pumpAndSettle();

    expect(find.text('Locker #1'), findsOneWidget);
     expect(find.text('Locker #2'), findsOneWidget);
      expect(find.text('Locker #3'), findsOneWidget);
       expect(find.text('Book'), findsOneWidget);
        expect(find.text('Release'), findsOneWidget);
  });
}
