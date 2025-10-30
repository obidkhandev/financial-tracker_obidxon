import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/bloc/analytics/analytics_bloc.dart';
import '../../application/bloc/filter/filter_bloc.dart';
import '../../application/bloc/transaction/transaction_bloc.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/transaction_entity.dart';
import '../widgets/balance_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_chips_row.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_form_screen.dart';
import 'analytics_screen.dart';
import '../widgets/custom_toast.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  const HomeScreen({super.key, this.onToggleTheme});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(const LoadTransactions());
    context.read<AnalyticsBloc>().add(const AnalyticsLoadRequested(months: 6));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appTitle),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.onToggleTheme,
            icon: const Icon(Icons.brightness_6_outlined),
          ),
          IconButton(
            tooltip: 'Analytics',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsScreen())),
            icon: const Icon(Icons.insights_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'export') {
                context.read<TransactionBloc>().add(const ExportRequested());
              } else if (v == 'import') {
                final textController = TextEditingController();
                final json = await showDialog<String>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Import JSON'),
                    content: TextField(controller: textController, maxLines: 10),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                      FilledButton(onPressed: () => Navigator.pop(ctx, textController.text), child: const Text('Import')),
                    ],
                  ),
                );
                if (json != null && json.trim().isNotEmpty) {
                  context.read<TransactionBloc>().add(ImportRequested(json));
                }
              }
            },
            itemBuilder: (ctx) => const [
              PopupMenuItem(value: 'export', child: Text('Export JSON')),
              PopupMenuItem(value: 'import', child: Text('Import JSON')),
            ],
          ),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<TransactionBloc, TransactionState>(
            listenWhen: (p, c) => p.status != c.status && c.status == TransactionStatus.error,
            listener: (context, state) {
              if (state.errorMessage != null) {
                CustomToast.showError(context, state.errorMessage!);
              }
            },
          ),
          BlocListener<TransactionBloc, TransactionState>(
            listenWhen: (p, c) => p.status != c.status && c.status == TransactionStatus.success,
            listener: (context, state) {
              // Refresh analytics whenever transactions load successfully
              context.read<AnalyticsBloc>().add(const AnalyticsLoadRequested(months: 6));
            },
          ),
          BlocListener<TransactionBloc, TransactionState>(
            listenWhen: (p, c) => p.userMessage != c.userMessage || p.exportedJson != c.exportedJson,
            listener: (context, state) {
              if (state.userMessage != null) {
                CustomToast.showSuccess(context, state.userMessage!);
              }
              if (state.exportedJson != null) {
                showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                          title: const Text('Export JSON'),
                          content: SingleChildScrollView(child: Text(state.exportedJson!)),
                          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                        ));
              }
            },
          ),
        ],
        child: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          final income = state.income;
          final expense = state.expense;
          final balance = income - expense;
          return RefreshIndicator(
            onRefresh: () async => context.read<TransactionBloc>().add(const LoadTransactions()),
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2 - 18,
                      child: BalanceCard(title: AppStrings.totalIncome, value: formatCurrency(income), color: Colors.green.shade700),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 2 - 18,
                      child: BalanceCard(title: AppStrings.totalExpense, value: formatCurrency(expense), color: Colors.red.shade700),
                    ),
                    BalanceCard(
                      title: AppStrings.netBalance,
                      value: formatCurrency(balance),
                      color: balance >= 0 ? Colors.teal : Colors.red.shade700,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FilterChipsRow(onApply: () => context.read<TransactionBloc>().add(ApplyFilter(context.read<FilterBloc>().toFilter()))),
                const SizedBox(height: 8),
                if (state.status == TransactionStatus.loading) const LinearProgressIndicator(),
                if (state.transactions.isEmpty && state.status == TransactionStatus.success)
                  const EmptyState(text: AppStrings.noTransactions)
                else
                  ...state.transactions.map((tx) => TransactionTile(
                        tx: tx,
                        onTap: () async {
                          final updated = await Navigator.push<TransactionEntity>(
                            context,
                            MaterialPageRoute(builder: (_) => TransactionFormScreen(existing: tx)),
                          );
                          if (updated != null) {
                            context.read<TransactionBloc>().add(UpdateTransactionEvent(updated));
                          }
                        },
                        onDelete: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Confirm'),
                              content: const Text(AppStrings.deleteConfirm),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(AppStrings.no)),
                                FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text(AppStrings.yes)),
                              ],
                            ),
                          );
                          if (ok == true) {
                            context.read<TransactionBloc>().add(DeleteTransactionEvent(tx.id));
                          }
                        },
                      )),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      )),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.push<TransactionEntity>(
            context,
            MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
          );
          if (created != null) {
            context.read<TransactionBloc>().add(AddTransactionEvent(created));
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
