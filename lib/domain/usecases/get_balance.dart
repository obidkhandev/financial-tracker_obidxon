import '../repositories/transaction_repository.dart';

class GetBalance {
  final TransactionRepository repo;
  GetBalance(this.repo);
  Future<({double income, double expense, double balance})> call() => repo.getBalance();
}

