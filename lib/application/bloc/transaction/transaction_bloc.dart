import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/transaction_entity.dart';
import '../../../domain/repositories/transaction_repository.dart';
import '../../../domain/usecases/add_transaction.dart';
import '../../../domain/usecases/delete_transaction.dart';
import '../../../domain/usecases/export_transactions.dart';
import '../../../domain/usecases/get_all_transactions.dart';
import '../../../domain/usecases/get_balance.dart';
import '../../../domain/usecases/get_transactions_by_filter.dart';
import '../../../domain/usecases/import_transactions.dart';
import '../../../domain/usecases/update_transaction.dart';
import '../../../core/utils/logger.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final GetAllTransactions getAll;
  final GetTransactionsByFilter getByFilter;
  final AddTransaction addTx;
  final UpdateTransaction updateTx;
  final DeleteTransaction deleteTx;
  final GetBalance getBalance;
  final ExportTransactions exportTx;
  final ImportTransactions importTx;

  TransactionFilter? _filter;

  TransactionBloc({
    required this.getAll,
    required this.getByFilter,
    required this.addTx,
    required this.updateTx,
    required this.deleteTx,
    required this.getBalance,
    required this.exportTx,
    required this.importTx,
  }) : super(const TransactionState.initial()) {
    on<LoadTransactions>(_onLoad);
    on<ApplyFilter>(_onApplyFilter);
    on<AddTransactionEvent>(_onAdd);
    on<UpdateTransactionEvent>(_onUpdate);
    on<DeleteTransactionEvent>(_onDelete);
    on<ExportRequested>(_onExport);
    on<ImportRequested>(_onImport);
  }

  Future<void> _onLoad(LoadTransactions event, Emitter<TransactionState> emit) async {
    dLog('TransactionBloc: LoadTransactions start');
    emit(state.copyWith(status: TransactionStatus.loading));
    try {
      final txs = _filter == null ? await getAll() : await getByFilter(_filter!);
      final bal = await getBalance();
      dLog('TransactionBloc: loaded', {'count': txs.length, 'income': bal.income, 'expense': bal.expense});
      emit(state.copyWith(status: TransactionStatus.success, transactions: txs, income: bal.income, expense: bal.expense));
    } catch (e) {
      dLog('TransactionBloc: load error', e);
      emit(state.copyWith(status: TransactionStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onApplyFilter(ApplyFilter event, Emitter<TransactionState> emit) async {
    _filter = event.filter;
    add(const LoadTransactions());
  }

  Future<void> _onAdd(AddTransactionEvent event, Emitter<TransactionState> emit) async {
    try {
      dLog('TransactionBloc: Add start', event.tx);
      await addTx(event.tx);
      dLog('TransactionBloc: Add complete, reloading');
      add(const LoadTransactions());
      emit(state.copyWith(userMessage: 'Transaction added'));
    } catch (e) {
      dLog('TransactionBloc: Add error', e);
      emit(state.copyWith(status: TransactionStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdate(UpdateTransactionEvent event, Emitter<TransactionState> emit) async {
    try {
      dLog('TransactionBloc: Update start', event.tx);
      await updateTx(event.tx);
      add(const LoadTransactions());
      emit(state.copyWith(userMessage: 'Transaction updated'));
    } catch (e) {
      dLog('TransactionBloc: Update error', e);
      emit(state.copyWith(status: TransactionStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onDelete(DeleteTransactionEvent event, Emitter<TransactionState> emit) async {
    try {
      dLog('TransactionBloc: Delete start', event.id);
      await deleteTx(event.id);
      add(const LoadTransactions());
      emit(state.copyWith(userMessage: 'Transaction deleted'));
    } catch (e) {
      dLog('TransactionBloc: Delete error', e);
      emit(state.copyWith(status: TransactionStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onExport(ExportRequested event, Emitter<TransactionState> emit) async {
    try {
      dLog('TransactionBloc: Export start');
      final json = await exportTx();
      emit(state.copyWith(exportedJson: json, userMessage: 'Exported successfully'));
    } catch (e) {
      dLog('TransactionBloc: Export error', e);
      emit(state.copyWith(status: TransactionStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onImport(ImportRequested event, Emitter<TransactionState> emit) async {
    try {
      dLog('TransactionBloc: Import start');
      final count = await importTx(event.jsonString);
      add(const LoadTransactions());
      emit(state.copyWith(userMessage: 'Imported $count transactions'));
    } catch (e) {
      dLog('TransactionBloc: Import error', e);
      emit(state.copyWith(status: TransactionStatus.error, errorMessage: e.toString()));
    }
  }
}
