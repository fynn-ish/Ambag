import 'models.dart';

/// One line in a person's breakdown: "Pasta -> 100.00"
class ShareLine {
  final String expenseName;
  final int cents;
  const ShareLine(this.expenseName, this.cents);
}

class SplitResult {
  /// friendId -> lines of what they owe
  final Map<String, List<ShareLine>> lines = {};

  /// Cents of expenses nobody is assigned to (e.g. an item with no participants).
  int unassignedCents = 0;

  int totalFor(String friendId) =>
      (lines[friendId] ?? const <ShareLine>[]).fold(0, (s, l) => s + l.cents);
}

/// Splits [totalCents] by [weights] so the shares add up EXACTLY to the total
/// (largest-remainder method) - no missing or extra centavos.
Map<String, int> allocateCents(int totalCents, Map<String, double> weights) {
  final sum = weights.values.fold(0.0, (a, b) => a + b);
  final result = <String, int>{};
  final fractions = <String, double>{};
  var used = 0;

  weights.forEach((id, w) {
    final raw = totalCents * w / sum;
    final floored = raw.floor();
    result[id] = floored;
    fractions[id] = raw - floored;
    used += floored;
  });

  var remainder = totalCents - used;
  final order = weights.keys.toList()
    ..sort((a, b) => fractions[b]!.compareTo(fractions[a]!));
  for (var i = 0; remainder > 0 && i < order.length; i++, remainder--) {
    result[order[i]] = result[order[i]]! + 1;
  }
  return result;
}

SplitResult calculateSplit(Entry entry) {
  final result = SplitResult();
  for (final id in entry.participantIds) {
    result.lines[id] = [];
  }

  for (final ex in entry.expenses) {
    final totalCents = (ex.amount * 100).round();
    final weights = <String, double>{};

    switch (entry.method) {
      case SplitMethod.equal:
        for (final id in entry.participantIds) {
          weights[id] = 1;
        }
      case SplitMethod.item:
        for (final id in ex.participantIds) {
          if (entry.participantIds.contains(id)) weights[id] = 1;
        }
      case SplitMethod.days:
        for (final id in entry.participantIds) {
          final d = entry.days[id] ?? 0;
          if (d > 0) weights[id] = d.toDouble();
        }
    }

    if (weights.isEmpty) {
      result.unassignedCents += totalCents;
      continue;
    }

    allocateCents(totalCents, weights).forEach((id, cents) {
      result.lines[id]!.add(ShareLine(ex.name, cents));
    });
  }
  return result;
}
