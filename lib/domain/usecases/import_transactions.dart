import '../repositories/transaction_repository.dart';

class ImportTransactions {
  final TransactionRepository repo;
  ImportTransactions(this.repo);
  Future<int> call(String jsonString) => repo.importFromJson(jsonString);
}

