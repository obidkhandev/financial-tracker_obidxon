import '../repositories/transaction_repository.dart';

class GetMonthlyAnalytics {
  final TransactionRepository repo;
  GetMonthlyAnalytics(this.repo);
  Future<List<MonthlyPoint>> call({int months = 6}) => repo.getMonthlyAnalytics(months: months);
}

