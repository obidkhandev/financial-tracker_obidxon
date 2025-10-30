part of 'transaction_bloc.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();
  @override
  List<Object?> get props => [];
}

class LoadTransactions extends TransactionEvent {
  const LoadTransactions();
}

class ApplyFilter extends TransactionEvent {
  final TransactionFilter? filter;
  const ApplyFilter(this.filter);
  @override
  List<Object?> get props => [filter];
}

class AddTransactionEvent extends TransactionEvent {
  final TransactionEntity tx;
  const AddTransactionEvent(this.tx);
  @override
  List<Object?> get props => [tx];
}

class UpdateTransactionEvent extends TransactionEvent {
  final TransactionEntity tx;
  const UpdateTransactionEvent(this.tx);
  @override
  List<Object?> get props => [tx];
}

class DeleteTransactionEvent extends TransactionEvent {
  final String id;
  const DeleteTransactionEvent(this.id);
  @override
  List<Object?> get props => [id];
}

class ExportRequested extends TransactionEvent {
  const ExportRequested();
}

class ImportRequested extends TransactionEvent {
  final String jsonString;
  const ImportRequested(this.jsonString);
  @override
  List<Object?> get props => [jsonString];
}

