import 'package:ambag/models.dart';
import 'package:ambag/split_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ids = ['f1', 'f2', 'f3', 'f4', 'f5'];

  test('Equal split divides evenly and sums exactly', () {
    final entry = Entry(
      id: 'e',
      title: 'Utilities',
      method: SplitMethod.equal,
      participantIds: ['f1', 'f2', 'f3'],
      expenses: [Expense(id: 'x', name: 'Water', amount: 100)],
    );
    final r = calculateSplit(entry);
    final total = ['f1', 'f2', 'f3'].fold(0, (s, id) => s + r.totalFor(id));
    expect(total, 10000); // no lost centavos (33.34 + 33.33 + 33.33)
  });

  test('Item-based: friend 4 skips the pasta', () {
    final entry = Entry(
      id: 'e',
      title: 'Dinner',
      method: SplitMethod.item,
      participantIds: ids,
      expenses: [
        Expense(
            id: 'a',
            name: 'Pasta',
            amount: 400,
            participantIds: ['f1', 'f2', 'f3', 'f5']),
        Expense(id: 'b', name: 'Chicken', amount: 350, participantIds: ids),
        Expense(id: 'c', name: 'Pizza', amount: 450, participantIds: ids),
      ],
    );
    final r = calculateSplit(entry);
    expect(r.totalFor('f1'), 10000 + 7000 + 9000); // 260.00
    expect(r.totalFor('f4'), 7000 + 9000); // 160.00
  });

  test('Days-based: 4 people x 30 days, 1 person x 8 days', () {
    final entry = Entry(
      id: 'e',
      title: 'Electricity',
      method: SplitMethod.days,
      participantIds: ids,
      days: {'f1': 30, 'f2': 30, 'f3': 30, 'f4': 8, 'f5': 30},
      expenses: [Expense(id: 'x', name: 'Electricity', amount: 2000)],
    );
    final r = calculateSplit(entry);
    expect(r.totalFor('f1'), 46875); // 468.75
    expect(r.totalFor('f4'), 12500); // 125.00
    expect(ids.fold(0, (s, id) => s + r.totalFor(id)), 200000);
  });

  test('Item with nobody assigned is reported as unassigned', () {
    final entry = Entry(
      id: 'e',
      title: 'Test',
      method: SplitMethod.item,
      participantIds: ['f1'],
      expenses: [Expense(id: 'x', name: 'Lonely', amount: 50)],
    );
    expect(calculateSplit(entry).unassignedCents, 5000);
  });
}
