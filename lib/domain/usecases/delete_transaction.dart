import '../repositories/transaction_repository.dart';

class DeleteTransaction {
  final TransactionRepository repo;
  DeleteTransaction(this.repo);
  Future<void> call(String id) => repo.delete(id);
}

