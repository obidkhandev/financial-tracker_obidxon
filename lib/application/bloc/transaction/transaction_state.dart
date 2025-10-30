part of 'transaction_bloc.dart';

enum TransactionStatus { initial, loading, success, error }

class TransactionState extends Equatable {
  final TransactionStatus status;
  final List<TransactionEntity> transactions;
  final double income;
  final double expense;
  final String? errorMessage;
  final String? userMessage; // ephemeral; UI should clear on show
  final String? exportedJson; // when exporting

  const TransactionState({
    required this.status,
    required this.transactions,
    required this.income,
    required this.expense,
    this.errorMessage,
    this.userMessage,
    this.exportedJson,
  });

  const TransactionState.initial()
      : status = TransactionStatus.initial,
        transactions = const [],
        income = 0,
        expense = 0,
        errorMessage = null,
        userMessage = null,
        exportedJson = null;

  TransactionState copyWith({
    TransactionStatus? status,
    List<TransactionEntity>? transactions,
    double? income,
    double? expense,
    String? errorMessage,
    String? userMessage,
    String? exportedJson,
  }) {
    return TransactionState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      errorMessage: errorMessage,
      userMessage: userMessage,
      exportedJson: exportedJson,
    );
  }

  @override
  List<Object?> get props => [status, transactions, income, expense, errorMessage, userMessage, exportedJson];
}

