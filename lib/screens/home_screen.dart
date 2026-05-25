import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../utils/api_errors.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authControllerProvider);
    if (state is! AuthSignedIn) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = state.user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('InterCity'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(authControllerProvider.notifier).refreshMe(),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name?.isNotEmpty == true ? user.name! : 'No name yet',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(user.phone),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Chip(
                          label: Text(user.isDriver ? 'Driver' : 'Passenger'),
                          avatar: Icon(
                            user.isDriver ? Icons.drive_eta : Icons.person,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: Text('★ ${user.rating.toStringAsFixed(1)}'),
                        ),
                        const SizedBox(width: 8),
                        Chip(
                          label: Text(user.verified ? 'Verified' : 'Unverified'),
                          backgroundColor: user.verified
                              ? Colors.green.shade100
                              : Colors.orange.shade100,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () => _editProfile(context, ref, user),
              icon: const Icon(Icons.edit),
              label: const Text('Edit profile'),
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: const Icon(Icons.search),
                title: const Text('Search trips'),
                subtitle: const Text('Find a ride between cities'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/trips/search'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.add_road),
                title: const Text('Post a trip'),
                subtitle: Text(
                  user.isDriver
                      ? 'Offer seats on your next drive'
                      : 'Become a driver and offer rides',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/trips/new'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_seat),
                title: const Text('My bookings'),
                subtitle: const Text('Coming next milestone'),
                trailing: const Icon(Icons.chevron_right),
                enabled: false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editProfile(
    BuildContext context,
    WidgetRef ref,
    user,
  ) async {
    final nameCtrl = TextEditingController(text: user.name ?? '');
    var isDriver = user.isDriver as bool;
    final messenger = ScaffoldMessenger.of(context);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Edit profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('I drive (can post trips)'),
                value: isDriver,
                onChanged: (v) => setLocal(() => isDriver = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      try {
        await ref.read(authControllerProvider.notifier).updateProfile(
              name: nameCtrl.text.trim().isEmpty ? null : nameCtrl.text.trim(),
              isDriver: isDriver,
            );
      } on ApiException catch (e) {
        messenger.showSnackBar(SnackBar(content: Text('Update failed: ${e.message}')));
      }
    }
  }
}
