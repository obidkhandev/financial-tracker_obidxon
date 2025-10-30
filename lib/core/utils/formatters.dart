import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/transaction_type.dart';

final _currency = NumberFormat.simpleCurrency(name: '', decimalDigits: 2);

String formatCurrency(double value) {
  return _currency.format(value).trim();
}

IconData iconForCategory(String category, TransactionType type) {
  switch (category) {
    case 'Salary':
      return Icons.payments_outlined;
    case 'Freelance':
      return Icons.work_outline;
    case 'Investment':
      return Icons.trending_up;
    case 'Gift':
      return Icons.card_giftcard_outlined;
    case 'Food':
      return Icons.restaurant_outlined;
    case 'Transport':
      return Icons.directions_bus_outlined;
    case 'Shopping':
      return Icons.shopping_bag_outlined;
    case 'Bills':
      return Icons.receipt_long_outlined;
    case 'Entertainment':
      return Icons.movie_outlined;
    case 'Health':
      return Icons.favorite_border;
    case 'Education':
      return Icons.menu_book_outlined;
    default:
      return type == TransactionType.income ? Icons.add_card_outlined : Icons.remove_circle_outline;
  }
}

Color amountColor(BuildContext context, TransactionType type) {
  return type == TransactionType.income ? Colors.green.shade600 : Colors.red.shade600;
}

String formatCompact(double value) {
  final abs = value.abs();
  if (abs >= 1e9) return '${(value / 1e9).toStringAsFixed(1)}b';
  if (abs >= 1e6) return '${(value / 1e6).toStringAsFixed(1)}m';
  if (abs >= 1e3) return '${(value / 1e3).toStringAsFixed(1)}k';
  return value.toStringAsFixed(0);
}
