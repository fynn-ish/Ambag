import 'package:flutter/material.dart';

import 'models.dart';

String formatCents(int cents) {
  final neg = cents < 0;
  final abs = cents.abs();
  final whole = (abs ~/ 100).toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ',',
      );
  final frac = (abs % 100).toString().padLeft(2, '0');
  return '${neg ? '-' : ''}\u20B1$whole.$frac';
}

String formatPeso(double value) => formatCents((value * 100).round());

String formatDate(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

IconData methodIcon(SplitMethod m) {
  switch (m) {
    case SplitMethod.equal:
      return Icons.drag_handle;
    case SplitMethod.item:
      return Icons.restaurant_menu;
    case SplitMethod.days:
      return Icons.calendar_month;
  }
}
