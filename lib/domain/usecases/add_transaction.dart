import '../entities/transaction_entity.dart';
import '../repositories/transaction_repository.dart';

class AddTransaction {
  final TransactionRepository repo;
  AddTransaction(this.repo);
  Future<void> call(TransactionEntity tx) => repo.add(tx);
}

