import '../../core/error/exceptions.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/local_data_source.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final LocalDataSource local;
  TransactionRepositoryImpl(this.local);

  @override
  Future<void> add(TransactionEntity tx) async {
    await local.insertTransaction(_toModel(tx));
  }

  @override
  Future<void> delete(String id) async {
    await local.deleteTransaction(id);
  }

  @override
  Future<List<TransactionEntity>> getAll() async {
    return local.getAll();
  }

  @override
  Future<({double income, double expense, double balance})> getBalance() async {
    return local.getBalance();
  }

  @override
  Future<List<TransactionEntity>> getByFilter(TransactionFilter filter) async {
    return local.getByFilter(filter);
  }

  @override
  Future<List<MonthlyPoint>> getMonthlyAnalytics({int months = 6}) async {
    return local.getMonthlyAnalytics(months);
  }

  @override
  Future<void> update(TransactionEntity tx) async {
    await local.updateTransaction(_toModel(tx));
  }

  TransactionModel _toModel(TransactionEntity e) => TransactionModel(
        id: e.id,
        date: e.date,
        category: e.category,
        amount: e.amount,
        type: e.type,
        comment: e.comment,
      );

  @override
  Future<String> exportToJson() async {
    return local.exportJson();
  }

  @override
  Future<int> importFromJson(String jsonString) async {
    return local.importJson(jsonString);
  }
}
