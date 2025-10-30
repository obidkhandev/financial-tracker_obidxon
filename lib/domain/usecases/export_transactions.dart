import '../repositories/transaction_repository.dart';

class ExportTransactions {
  final TransactionRepository repo;
  ExportTransactions(this.repo);
  Future<String> call() => repo.exportToJson();
}

