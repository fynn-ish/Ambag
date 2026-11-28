import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets/dialogs.dart';
import 'entry_detail_screen.dart';

/// Create a new entry, or edit [existing] (method can't change after creation).
class EntryFormScreen extends StatefulWidget {
  final SplitMethod method;
  final Entry? existing;
  const EntryFormScreen({super.key, required this.method, this.existing});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final Set<String> _selected;
  late final Map<String, int> _days;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _selected = <String>{...?e?.participantIds};
    _days = <String, int>{...?e?.days};
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select at least one participant')));
      return;
    }
    final state = context.read<AppState>();
    final ids = state.friends
        .where((f) => _selected.contains(f.id))
        .map((f) => f.id)
        .toList();
    final days = widget.method == SplitMethod.days
        ? {for (final id in ids) id: _days[id] ?? 1}
        : <String, int>{};

    final existing = widget.existing;
    if (existing != null) {
      existing.title = _title.text.trim();
      existing.participantIds = ids;
      existing.days = days;
      for (final ex in existing.expenses) {
        ex.participantIds.removeWhere((id) => !ids.contains(id));
      }
      state.commit();
      Navigator.pop(context);
    } else {
      final entry = Entry(
        id: state.newId(),
        title: _title.text.trim(),
        method: widget.method,
        participantIds: ids,
        days: days,
      );
      state.addEntry(entry);
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => EntryDetailScreen(entryId: entry.id)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isDays = widget.method == SplitMethod.days;
    final allSelected = state.friends.isNotEmpty &&
        state.friends.every((f) => _selected.contains(f.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null
            ? 'New entry'
            : 'Edit entry'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Chip(
              avatar: const Icon(Icons.tune, size: 18),
              label: Text(widget.method.label),
            ),
            const SizedBox(height: 4),
            Text(widget.method.description,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Entry name',
                hintText: 'e.g. Dinner at XY Restau',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter an entry name'
                  : null,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text('Participants',
                    style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                if (state.friends.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() {
                      if (allSelected) {
                        _selected.clear();
                      } else {
                        _selected.addAll(state.friends.map((f) => f.id));
                      }
                    }),
                    child: Text(allSelected ? 'Clear all' : 'Select all'),
                  ),
              ],
            ),
            if (state.friends.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('You have no friends saved yet. Add some below!'),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final f in state.friends)
                  FilterChip(
                    label: Text(f.name),
                    selected: _selected.contains(f.id),
                    onSelected: (v) => setState(() {
                      v ? _selected.add(f.id) : _selected.remove(f.id);
                    }),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.person_add, size: 18),
                  label: const Text('New friend'),
                  onPressed: () => showAddFriendDialog(context),
                ),
              ],
            ),
            if (isDays && _selected.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Days stayed',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text('How many days did each person stay in the billing period?',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              for (final f in state.friends.where((f) => _selected.contains(f.id)))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(f.name)),
                      SizedBox(
                        width: 120,
                        child: TextFormField(
                          key: ValueKey('days_${f.id}'),
                          initialValue: _days[f.id]?.toString() ?? '',
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Days',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) {
                            final n = int.tryParse(v.trim());
                            if (n != null) {
                              _days[f.id] = n;
                            } else {
                              _days.remove(f.id);
                            }
                          },
                          validator: (v) {
                            final n = int.tryParse((v ?? '').trim());
                            if (n == null || n <= 0) return 'Required';
                            if (n > 366) return 'Max 366';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(widget.existing == null ? 'Create entry' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
