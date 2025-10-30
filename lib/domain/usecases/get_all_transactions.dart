import '../entities/transaction_entity.dart';
import '../repositories/transaction_repository.dart';

class GetAllTransactions {
  final TransactionRepository repo;
  GetAllTransactions(this.repo);
  Future<List<TransactionEntity>> call() => repo.getAll();
}

