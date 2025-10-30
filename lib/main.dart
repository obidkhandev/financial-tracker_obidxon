import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'application/app_bloc_observer.dart';
import 'application/bloc/analytics/analytics_bloc.dart';
import 'application/bloc/filter/filter_bloc.dart';
import 'application/bloc/transaction/transaction_bloc.dart';
import 'domain/usecases/add_transaction.dart';
import 'domain/usecases/delete_transaction.dart';
import 'domain/usecases/export_transactions.dart';
import 'domain/usecases/get_all_transactions.dart';
import 'domain/usecases/get_balance.dart';
import 'domain/usecases/get_monthly_analytics.dart';
import 'domain/usecases/get_transactions_by_filter.dart';
import 'domain/usecases/import_transactions.dart';
import 'domain/usecases/update_transaction.dart';
import 'injection.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();
  await initDI();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _dark = false;
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => FilterBloc()),
        BlocProvider(
          create: (_) => TransactionBloc(
            getAll: sl<GetAllTransactions>(),
            getByFilter: sl<GetTransactionsByFilter>(),
            addTx: sl<AddTransaction>(),
            updateTx: sl<UpdateTransaction>(),
            deleteTx: sl<DeleteTransaction>(),
            getBalance: sl<GetBalance>(),
            exportTx: sl<ExportTransactions>(),
            importTx: sl<ImportTransactions>(),
          ),
        ),
        BlocProvider(create: (_) => AnalyticsBloc(getMonthly: sl<GetMonthlyAnalytics>())),
      ],
      child: MaterialApp(
        title: 'Finance Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
        home: Builder(
          builder: (context) => HomeScreen(
            key: const ValueKey('home'),
            onToggleTheme: () => setState(() => _dark = !_dark),
          ),
        ),
      ),
    );
  }
}
