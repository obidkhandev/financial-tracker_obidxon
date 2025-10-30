import 'package:test_task_effective_mobile/domain/entities/transaction_entity.dart';
import 'package:test_task_effective_mobile/domain/entities/transaction_type.dart';

TransactionEntity makeTx({
  String id = '1',
  DateTime? date,
  String category = 'Salary',
  double amount = 100.0,
  TransactionType type = TransactionType.income,
  String? comment,
}) {
  return TransactionEntity(
    id: id,
    date: date ?? DateTime(2024, 1, 1),
    category: category,
    amount: amount,
    type: type,
    comment: comment,
  );
}

