import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../models.dart';

Future<void> showAddFriendDialog(BuildContext context) async {
  final state = context.read<AppState>();
  final controller = TextEditingController();
  String? error;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        void submit() {
          final name = controller.text.trim();
          if (name.isEmpty) {
            setLocal(() => error = 'Please enter a name');
            return;
          }
          if (state.addFriend(name) == null) {
            setLocal(() => error = 'That name is already in your list');
            return;
          }
          Navigator.pop(ctx);
        }

        return AlertDialog(
          title: const Text('Add friend'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: 'Name', errorText: error),
            onSubmitted: (_) => submit(),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            FilledButton(onPressed: submit, child: const Text('Add')),
          ],
        );
      },
    ),
  );
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel)),
      ],
    ),
  );
  return result ?? false;
}

/// Add / edit an expense. Returns the Expense, or null if cancelled.
class ExpenseDialog extends StatefulWidget {
  final Entry entry;
  final Expense? existing;
  const ExpenseDialog({super.key, required this.entry, this.existing});

  @override
  State<ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<ExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late final Set<String> _selected;
  String? _chipError;

  bool get _isItem => widget.entry.method == SplitMethod.item;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _amount = TextEditingController(
        text: e == null ? '' : e.amount.toStringAsFixed(2));
    _selected = {...(e?.participantIds ?? widget.entry.participantIds)};
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_isItem && _selected.isEmpty) {
      setState(() => _chipError = 'Pick at least one person');
      return;
    }
    final state = context.read<AppState>();
    final amount = double.parse(_amount.text.replaceAll(',', '').trim());
    Navigator.pop(
      context,
      Expense(
        id: widget.existing?.id ?? state.newId(),
        name: _name.text.trim(),
        amount: amount,
        participantIds: _isItem
            ? widget.entry.participantIds
                .where((id) => _selected.contains(id))
                .toList()
            : [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add expense' : 'Edit expense'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Expense name'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter a name (e.g. Pasta)'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Amount', prefixText: '\u20B1 '),
                validator: (v) {
                  final n = double.tryParse((v ?? '').replaceAll(',', '').trim());
                  if (n == null) return 'Enter a valid amount';
                  if (n <= 0) return 'Amount must be more than 0';
                  return null;
                },
              ),
              if (_isItem) ...[
                const SizedBox(height: 16),
                Text('Who shared this?',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final id in widget.entry.participantIds)
                      FilterChip(
                        label: Text(state.friendName(id)),
                        selected: _selected.contains(id),
                        onSelected: (v) => setState(() {
                          v ? _selected.add(id) : _selected.remove(id);
                          _chipError = null;
                        }),
                      ),
                  ],
                ),
                if (_chipError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(_chipError!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12)),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
