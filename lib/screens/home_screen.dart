import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../models.dart';
import '../utils.dart';
import '../widgets/dialogs.dart';
import 'entry_detail_screen.dart';
import 'entry_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  Future<void> _pickMethod() async {
    final method = await showModalBottomSheet<SplitMethod>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('How do you want to split it?',
                  style: Theme.of(ctx).textTheme.titleMedium),
            ),
            for (final m in SplitMethod.values)
              ListTile(
                leading: Icon(methodIcon(m)),
                title: Text(m.label),
                subtitle: Text(m.description),
                onTap: () => Navigator.pop(ctx, m),
              ),
          ],
        ),
      ),
    );
    if (method != null && mounted) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => EntryFormScreen(method: method)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final onEntries = _index == 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Ambag')),
      body: onEntries ? const _EntriesTab() : const _FriendsTab(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onEntries ? _pickMethod : () => showAddFriendDialog(context),
        icon: Icon(onEntries ? Icons.add : Icons.person_add),
        label: Text(onEntries ? 'New entry' : 'Add friend'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Entries'),
          NavigationDestination(
              icon: Icon(Icons.group_outlined),
              selectedIcon: Icon(Icons.group),
              label: 'Friends'),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyState({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _EntriesTab extends StatelessWidget {
  const _EntriesTab();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (!state.loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.entries.isEmpty) {
      return const _EmptyState(
        icon: Icons.receipt_long_outlined,
        text: 'No entries yet.\nTap "New entry" to split your first bill!',
      );
    }
    final list = state.entries.reversed.toList();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final e = list[i];
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Icon(methodIcon(e.method))),
            title: Text(e.title),
            subtitle: Text(
                '${e.method.label} \u2022 ${e.participantIds.length} people \u2022 ${formatDate(e.createdAt)}'),
            trailing: Text(formatPeso(e.total),
                style: Theme.of(context).textTheme.titleSmall),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => EntryDetailScreen(entryId: e.id))),
          ),
        );
      },
    );
  }
}

class _FriendsTab extends StatelessWidget {
  const _FriendsTab();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (state.friends.isEmpty) {
      return const _EmptyState(
        icon: Icons.group_outlined,
        text:
            'Add your friends, roommates or family once,\nthen pick them in any entry.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
      itemCount: state.friends.length,
      itemBuilder: (context, i) {
        final f = state.friends[i];
        return Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(f.name[0].toUpperCase())),
            title: Text(f.name),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await confirmDialog(context,
                    title: 'Remove ${f.name}?',
                    message:
                        'They will also be removed from existing entries.');
                if (ok && context.mounted) {
                  context.read<AppState>().removeFriend(f.id);
                }
              },
            ),
          ),
        );
      },
    );
  }
}
