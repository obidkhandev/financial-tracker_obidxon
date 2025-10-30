import 'package:equatable/equatable.dart';
import 'transaction_type.dart';

class TransactionEntity extends Equatable {
  final String id;
  final DateTime date;
  final String category;
  final double amount;
  final TransactionType type;
  final String? comment;

  const TransactionEntity({
    required this.id,
    required this.date,
    required this.category,
    required this.amount,
    required this.type,
    this.comment,
  });

  TransactionEntity copyWith({
    String? id,
    DateTime? date,
    String? category,
    double? amount,
    TransactionType? type,
    String? comment,
  }) {
    return TransactionEntity(
      id: id ?? this.id,
      date: date ?? this.date,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      comment: comment ?? this.comment,
    );
  }

  @override
  List<Object?> get props => [id, date, category, amount, type, comment];
}
