import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class AppState extends ChangeNotifier {
  static const _storageKey = 'ambag_data_v1';

  final List<Friend> friends = [];
  final List<Entry> entries = [];
  bool loaded = false;
  int _counter = 0;

  String newId() =>
      '${DateTime.now().microsecondsSinceEpoch}_${_counter++}';

  // ---------- persistence ----------
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        friends
          ..clear()
          ..addAll((data['friends'] as List)
              .map((e) => Friend.fromJson(e as Map<String, dynamic>)));
        entries
          ..clear()
          ..addAll((data['entries'] as List)
              .map((e) => Entry.fromJson(e as Map<String, dynamic>)));
      } catch (_) {
        // Corrupt data: start fresh instead of crashing.
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode({
        'friends': friends.map((f) => f.toJson()).toList(),
        'entries': entries.map((e) => e.toJson()).toList(),
      }),
    );
  }

  /// Call after mutating an Entry/Expense object directly.
  void commit() {
    notifyListeners();
    _save();
  }

  // ---------- friends ----------
  String friendName(String id) {
    for (final f in friends) {
      if (f.id == id) return f.name;
    }
    return '(removed)';
  }

  /// Returns null if the name is empty or already exists.
  Friend? addFriend(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return null;
    if (friends.any((f) => f.name.toLowerCase() == clean.toLowerCase())) {
      return null;
    }
    final friend = Friend(id: newId(), name: clean);
    friends.add(friend);
    commit();
    return friend;
  }

  void removeFriend(String id) {
    friends.removeWhere((f) => f.id == id);
    for (final e in entries) {
      e.participantIds.remove(id);
      e.days.remove(id);
      for (final ex in e.expenses) {
        ex.participantIds.remove(id);
      }
    }
    commit();
  }

  // ---------- entries ----------
  Entry? entryById(String id) {
    for (final e in entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  void addEntry(Entry entry) {
    entries.add(entry);
    commit();
  }

  void deleteEntry(String id) {
    entries.removeWhere((e) => e.id == id);
    commit();
  }

  // ---------- expenses ----------
  void addExpense(Entry entry, Expense expense) {
    entry.expenses.add(expense);
    commit();
  }

  void updateExpense(Entry entry, Expense expense) {
    final i = entry.expenses.indexWhere((e) => e.id == expense.id);
    if (i != -1) entry.expenses[i] = expense;
    commit();
  }

  void deleteExpense(Entry entry, String expenseId) {
    entry.expenses.removeWhere((e) => e.id == expenseId);
    commit();
  }
}
