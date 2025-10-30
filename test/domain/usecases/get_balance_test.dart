import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_task_effective_mobile/domain/repositories/transaction_repository.dart';
import 'package:test_task_effective_mobile/domain/usecases/get_balance.dart';

class _MockRepo extends Mock implements TransactionRepository {}

void main() {
  group('GetBalance', () {
    late _MockRepo repo;
    late GetBalance usecase;

    setUp(() {
      repo = _MockRepo();
      usecase = GetBalance(repo);
    });

    test('returns totals from repository', () async {
      when(() => repo.getBalance()).thenAnswer((_) async => (income: 300.0, expense: 120.0, balance: 180.0));

      final result = await usecase();

      expect(result.income, 300.0);
      expect(result.expense, 120.0);
      expect(result.balance, 180.0);
      verify(() => repo.getBalance()).called(1);
    });
  });
}

