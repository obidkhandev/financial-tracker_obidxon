import '../entities/transaction_entity.dart';
import '../repositories/transaction_repository.dart';

class GetTransactionsByFilter {
  final TransactionRepository repo;
  GetTransactionsByFilter(this.repo);
  Future<List<TransactionEntity>> call(TransactionFilter filter) => repo.getByFilter(filter);
}

