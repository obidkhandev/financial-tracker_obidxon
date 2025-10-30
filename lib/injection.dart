import 'package:get_it/get_it.dart';
import 'package:test_task_effective_mobile/domain/usecases/update_transaction.dart';

import 'data/datasources/local_data_source.dart';
import 'data/repositories/transaction_repository_impl.dart';
import 'domain/repositories/transaction_repository.dart';
import 'domain/usecases/add_transaction.dart';
import 'domain/usecases/delete_transaction.dart';
import 'domain/usecases/export_transactions.dart';
import 'domain/usecases/get_all_transactions.dart';
import 'domain/usecases/get_balance.dart';
import 'domain/usecases/get_monthly_analytics.dart';
import 'domain/usecases/get_transactions_by_filter.dart';
import 'domain/usecases/import_transactions.dart';

final sl = GetIt.instance;

Future<void> initDI() async {
  // Data sources
  sl.registerLazySingleton<LocalDataSource>(() => LocalDataSource());

  // Repository
  sl.registerLazySingleton<TransactionRepository>(() => TransactionRepositoryImpl(sl()));

  // Use cases
  sl.registerLazySingleton(() => GetAllTransactions(sl()));
  sl.registerLazySingleton(() => GetTransactionsByFilter(sl()));
  sl.registerLazySingleton(() => AddTransaction(sl()));
  sl.registerLazySingleton(() => UpdateTransaction(sl()));
  sl.registerLazySingleton(() => DeleteTransaction(sl()));
  sl.registerLazySingleton(() => GetBalance(sl()));
  sl.registerLazySingleton(() => GetMonthlyAnalytics(sl()));
  sl.registerLazySingleton(() => ExportTransactions(sl()));
  sl.registerLazySingleton(() => ImportTransactions(sl()));
}

