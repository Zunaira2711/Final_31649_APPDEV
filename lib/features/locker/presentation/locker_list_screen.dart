import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/auth_providers.dart';
import '../domain/locker_entity.dart';
import 'locker_detail_screen.dart';
import 'lockers_providers.dart';

class Lockerlistscreen extends ConsumerWidget {
  final String uid;
  const Lockerlistscreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lockersAsync = ref.watch(lockersStreamProvider);
       final actionState = ref.watch(lockerActionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Society Lockers'),
        actions: [
          IconButton(
            onPressed: () => ref.read(authControllerProvider).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: lockersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load lockers: $e')),
        data: (lockers) {
          if (lockers.isEmpty) {
            return const Center(child: Text('No lockers configured yet.'));
          }

          return ListView.builder(
          itemCount: lockers.length,
            itemBuilder: (context, idx) {
              final l = lockers[idx];
               final mine = l.ismine(uid);
                 final free = l.isfree;

              Color badgeColor = Colors.grey.shade300;
                String label = 'Booked by other';
              if (free) {
                  badgeColor = Colors.green.shade200;
                label = 'Available';
           } else if (mine) {
                 badgeColor = Colors.amber.shade300;
               label = 'Booked by you';
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  tileColor: badgeColor.withOpacity(0.25),
                    title: Text('Locker #${l.lockernumber}'),
                     subtitle: Text(label),
                       trailing: _buildTrailing(context, ref, l, mine, free, actionState.busy),
            onTap: () {
                    Navigator.push(
                       context,
                     MaterialPageRoute(
                        builder: (_) => Lockerdetailscreen(lockerid: l.id, uid: uid),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget? _buildTrailing(
   BuildContext context,
    WidgetRef ref,
    Locker l,
     bool mine,
       bool free,
        bool busy,
  ) {
    if (free) {
      return ElevatedButton(
        onPressed: busy
            ? null
            : () async {
            final ok = await ref.read(lockerActionProvider.notifier).book(l.id, uid);
                if (!context.mounted) return;
            final st = ref.read(lockerActionProvider);
               ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ok ? 'Locker #${l.lockernumber} booked' : (st.error ?? 'Error'))),
                );
              },
        child: const Text('Book'),
      );
    }

    if (mine) {
      return OutlinedButton(
        onPressed: busy
            ? null
            : () async {
            final ok = await ref.read(lockerActionProvider.notifier).release(l.id, uid);
                if (!context.mounted) return;
               final st = ref.read(lockerActionProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(ok ? 'Locker released' : (st.error ?? 'Error'))),
                );
              },
        child: const Text('Release'),
      );
    }

    return null;
  }
}
