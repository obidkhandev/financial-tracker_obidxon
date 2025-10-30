import '../entities/transaction_entity.dart';
import '../entities/transaction_type.dart';

class TransactionFilter {
  final TransactionType? type; // null = All
  final DateTime? from;
  final DateTime? to;
  final List<String>? categories; // null or empty = any
  final String? search; // in comment

  const TransactionFilter({
    this.type,
    this.from,
    this.to,
    this.categories,
    this.search,
  });
}

class MonthlyPoint {
  final DateTime month;
  final double income;
  final double expense;
  const MonthlyPoint({required this.month, required this.income, required this.expense});
}

abstract class TransactionRepository {
  Future<void> add(TransactionEntity tx);
  Future<void> update(TransactionEntity tx);
  Future<void> delete(String id);
  Future<List<TransactionEntity>> getAll();
  Future<List<TransactionEntity>> getByFilter(TransactionFilter filter);
  Future<({double income, double expense, double balance})> getBalance();
  Future<List<MonthlyPoint>> getMonthlyAnalytics({int months});
  Future<String> exportToJson();
  Future<int> importFromJson(String jsonString);
}
