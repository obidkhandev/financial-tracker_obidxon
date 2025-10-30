import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_task_effective_mobile/application/bloc/transaction/transaction_bloc.dart';
import 'package:test_task_effective_mobile/domain/entities/transaction_entity.dart';
import 'package:test_task_effective_mobile/domain/entities/transaction_type.dart';
import 'package:test_task_effective_mobile/domain/repositories/transaction_repository.dart';
import 'package:test_task_effective_mobile/domain/usecases/add_transaction.dart';
import 'package:test_task_effective_mobile/domain/usecases/delete_transaction.dart';
import 'package:test_task_effective_mobile/domain/usecases/export_transactions.dart';
import 'package:test_task_effective_mobile/domain/usecases/get_all_transactions.dart';
import 'package:test_task_effective_mobile/domain/usecases/get_balance.dart';
import 'package:test_task_effective_mobile/domain/usecases/get_transactions_by_filter.dart';
import 'package:test_task_effective_mobile/domain/usecases/import_transactions.dart';
import 'package:test_task_effective_mobile/domain/usecases/update_transaction.dart';

import '../../test_util.dart';

class _MockGetAll extends Mock implements GetAllTransactions {}
class _MockGetByFilter extends Mock implements GetTransactionsByFilter {}
class _MockAdd extends Mock implements AddTransaction {}
class _MockUpdate extends Mock implements UpdateTransaction {}
class _MockDelete extends Mock implements DeleteTransaction {}
class _MockGetBalance extends Mock implements GetBalance {}
class _MockExport extends Mock implements ExportTransactions {}
class _MockImport extends Mock implements ImportTransactions {}

void main() {
  setUpAll(() {
    registerFallbackValue(TransactionFilter());
  });

  group('TransactionBloc', () {
    late _MockGetAll getAll;
    late _MockGetByFilter getByFilter;
    late _MockAdd addUse;
    late _MockUpdate updateUse;
    late _MockDelete deleteUse;
    late _MockGetBalance getBal;
    late _MockExport exportUse;
    late _MockImport importUse;
    late TransactionBloc bloc;

    setUp(() {
      getAll = _MockGetAll();
      getByFilter = _MockGetByFilter();
      addUse = _MockAdd();
      updateUse = _MockUpdate();
      deleteUse = _MockDelete();
      getBal = _MockGetBalance();
      exportUse = _MockExport();
      importUse = _MockImport();
      bloc = TransactionBloc(
        getAll: getAll,
        getByFilter: getByFilter,
        addTx: addUse,
        updateTx: updateUse,
        deleteTx: deleteUse,
        getBalance: getBal,
        exportTx: exportUse,
        importTx: importUse,
      );
    });

    blocTest<TransactionBloc, TransactionState>(
      'loads transactions and balance',
      build: () {
        when(() => getAll()).thenAnswer((_) async => [
              makeTx(id: '1', amount: 100, type: TransactionType.income),
              makeTx(id: '2', amount: 50, type: TransactionType.expense, category: 'Food'),
            ]);
        when(() => getBal()).thenAnswer((_) async => (income: 100.0, expense: 50.0, balance: 50.0));
        return bloc;
      },
      act: (b) => b.add(const LoadTransactions()),
      expect: () => [
        isA<TransactionState>().having((s) => s.status, 'status', TransactionStatus.loading),
        isA<TransactionState>()
            .having((s) => s.status, 'status', TransactionStatus.success)
            .having((s) => s.transactions.length, 'count', 2)
            .having((s) => s.income, 'income', 100.0)
            .having((s) => s.expense, 'expense', 50.0),
      ],
      verify: (b) {
        verify(() => getAll()).called(1);
        verify(() => getBal()).called(1);
      },
    );
  });
}
