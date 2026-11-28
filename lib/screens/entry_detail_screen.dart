import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../models.dart';
import '../split_calculator.dart';
import '../utils.dart';
import '../widgets/dialogs.dart';
import 'entry_form_screen.dart';

class EntryDetailScreen extends StatelessWidget {
  final String entryId;
  const EntryDetailScreen({super.key, required this.entryId});

  String _summaryText(AppState state, Entry entry, SplitResult result) {
    final b = StringBuffer()
      ..writeln('Ambag - ${entry.title}')
      ..writeln('${entry.method.label} | Total: ${formatPeso(entry.total)}')
      ..writeln();
    for (final id in entry.participantIds) {
      b.writeln('${state.friendName(id)}: ${formatCents(result.totalFor(id))}');
    }
    return b.toString().trim();
  }

  Future<void> _addOrEdit(BuildContext context, Entry entry,
      {Expense? existing}) async {
    final state = context.read<AppState>();
    final result = await showDialog<Expense>(
      context: context,
      builder: (_) => ExpenseDialog(entry: entry, existing: existing),
    );
    if (result == null) return;
    if (existing == null) {
      state.addExpense(entry, result);
    } else {
      state.updateExpense(entry, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final entry = state.entryById(entryId);
    if (entry == null) return const Scaffold(); // deleted

    final result = calculateSplit(entry);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(entry.title),
        actions: [
          IconButton(
            tooltip: 'Copy summary',
            icon: const Icon(Icons.copy),
            onPressed: () {
              Clipboard.setData(
                  ClipboardData(text: _summaryText(state, entry, result)));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Summary copied - paste it in your group chat!')));
            },
          ),
          IconButton(
            tooltip: 'Edit entry',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    EntryFormScreen(method: entry.method, existing: entry))),
          ),
          IconButton(
            tooltip: 'Delete entry',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ok = await confirmDialog(context,
                  title: 'Delete "${entry.title}"?',
                  message: 'This cannot be undone.');
              if (ok && context.mounted) {
                Navigator.pop(context);
                context.read<AppState>().deleteEntry(entry.id);
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrEdit(context, entry),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        children: [
          // ---- header ----
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(methodIcon(entry.method)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.method.label,
                            style: theme.textTheme.titleSmall),
                        Text('${entry.participantIds.length} participants',
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  Text(formatPeso(entry.total),
                      style: theme.textTheme.headlineSmall),
                ],
              ),
            ),
          ),

          // ---- expenses ----
          const _SectionTitle('Expenses'),
          if (entry.expenses.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No expenses yet. Tap "Add expense" below.'),
            ),
          for (final ex in entry.expenses)
            Card(
              child: ListTile(
                title: Text(ex.name),
                subtitle: entry.method == SplitMethod.item
                    ? Text(ex.participantIds.isEmpty
                        ? 'No one assigned'
                        : ex.participantIds.length ==
                                entry.participantIds.length
                            ? 'Everyone'
                            : ex.participantIds
                                .map(state.friendName)
                                .join(', '))
                    : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(formatPeso(ex.amount),
                        style: theme.textTheme.titleSmall),
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Remove',
                      onPressed: () =>
                          context.read<AppState>().deleteExpense(entry, ex.id),
                    ),
                  ],
                ),
                onTap: () => _addOrEdit(context, entry, existing: ex),
              ),
            ),

          if (result.unassignedCents > 0)
            Card(
              color: theme.colorScheme.errorContainer,
              child: ListTile(
                leading: const Icon(Icons.warning_amber),
                title: Text(
                    '${formatCents(result.unassignedCents)} is not assigned to anyone'),
                subtitle: const Text('Edit the item(s) and pick who shared them.'),
              ),
            ),

          // ---- summary ----
          const _SectionTitle('Summary - who pays what'),
          for (final id in entry.participantIds)
            Card(
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                title: Text(state.friendName(id)),
                subtitle: entry.method == SplitMethod.days
                    ? Text('${entry.days[id] ?? 0} days')
                    : null,
                trailing: Text(formatCents(result.totalFor(id)),
                    style: theme.textTheme.titleMedium),
                children: [
                  if ((result.lines[id] ?? []).isEmpty)
                    const ListTile(dense: true, title: Text('Nothing to pay')),
                  for (final line in result.lines[id] ?? const <ShareLine>[])
                    ListTile(
                      dense: true,
                      title: Text(line.expenseName),
                      trailing: Text(formatCents(line.cents)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}
