import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'lockers_providers.dart';

class Lockerdetailscreen extends ConsumerWidget {
  final String lockerid;
  final String uid;

  const Lockerdetailscreen({
    super.key,
      required this.lockerid,
    required this.uid,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lockersasync = ref.watch(lockersStreamProvider);
      final actionstate = ref.watch(lockerActionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Locker Details')),
      body: lockersasync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          final match = list.where((x) => x.id == lockerid).toList();
            if (match.isEmpty) {
            return const Center(child: Text('Locker missing'));
          }
          final locker = match.first;
         final mine = locker.ismine(uid);
            final free = locker.isfree;

          return Padding(
            padding: const EdgeInsets.all(20),
          child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Locker #${locker.lockernumber}', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  free
                  ? 'Status: Available'
                    : (mine ? 'Status: Booked by you' : 'Status: Booked by another student'),
                ),
                const SizedBox(height: 24),
                if (free)
                  ElevatedButton(
                onPressed: actionstate.busy
                        ? null
                        : () async {
                           final ok = await ref.read(lockerActionProvider.notifier).book(locker.id, uid);
                        if (!context.mounted) return;
                      final st = ref.read(lockerActionProvider);
                          ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(ok ? 'Booked!' : (st.error ?? 'Failed'))),
                            );
                          },
                    child: const Text('Book Locker'),
                  ),
                if (mine)
                  OutlinedButton(
                    onPressed: actionstate.busy
                        ? null
                        : () async {
                     final ok = await ref.read(lockerActionProvider.notifier).release(locker.id, uid);
                   if (!context.mounted) return;
                      final st = ref.read(lockerActionProvider);
                        ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(content: Text(ok ? 'Released!' : (st.error ?? 'Failed'))),
                            );
                          },
                  child: const Text('Release Locker'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
