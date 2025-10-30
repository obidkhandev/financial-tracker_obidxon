import '../entities/transaction_entity.dart';
import '../repositories/transaction_repository.dart';

class UpdateTransaction {
  final TransactionRepository repo;
  UpdateTransaction(this.repo);
  Future<void> call(TransactionEntity tx) => repo.update(tx);
}

