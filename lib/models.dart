enum SplitMethod { equal, item, days }

extension SplitMethodInfo on SplitMethod {
  String get label {
    switch (this) {
      case SplitMethod.equal:
        return 'Equal Split';
      case SplitMethod.item:
        return 'Item-based Split';
      case SplitMethod.days:
        return 'Days-based Split';
    }
  }

  String get description {
    switch (this) {
      case SplitMethod.equal:
        return 'Every expense is divided equally among all participants.';
      case SplitMethod.item:
        return 'Choose who shared each item. Skip the ones who didn\'t.';
      case SplitMethod.days:
        return 'Shares are based on how many days each person stayed.';
    }
  }
}

class Friend {
  final String id;
  String name;

  Friend({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory Friend.fromJson(Map<String, dynamic> j) =>
      Friend(id: j['id'] as String, name: j['name'] as String);
}

class Expense {
  final String id;
  String name;
  double amount;

  /// Only used by the item-based method.
  List<String> participantIds;

  Expense({
    required this.id,
    required this.name,
    required this.amount,
    List<String>? participantIds,
  }) : participantIds = participantIds ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'participantIds': participantIds,
      };

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: j['id'] as String,
        name: j['name'] as String,
        amount: (j['amount'] as num).toDouble(),
        participantIds: List<String>.from(j['participantIds'] as List),
      );
}

class Entry {
  final String id;
  String title;
  final SplitMethod method;
  List<String> participantIds;

  /// friendId -> days stayed (days-based method only).
  Map<String, int> days;
  List<Expense> expenses;
  DateTime createdAt;

  Entry({
    required this.id,
    required this.title,
    required this.method,
    List<String>? participantIds,
    Map<String, int>? days,
    List<Expense>? expenses,
    DateTime? createdAt,
  })  : participantIds = participantIds ?? [],
        days = days ?? {},
        expenses = expenses ?? [],
        createdAt = createdAt ?? DateTime.now();

  double get total => expenses.fold(0.0, (s, e) => s + e.amount);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'method': method.name,
        'participantIds': participantIds,
        'days': days,
        'expenses': expenses.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Entry.fromJson(Map<String, dynamic> j) => Entry(
        id: j['id'] as String,
        title: j['title'] as String,
        method: SplitMethod.values.firstWhere((m) => m.name == j['method']),
        participantIds: List<String>.from(j['participantIds'] as List),
        days: (j['days'] as Map)
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
        expenses: (j['expenses'] as List)
            .map((e) => Expense.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
