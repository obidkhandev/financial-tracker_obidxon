import 'dart:convert';

import '../../domain/entities/transaction_type.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.date,
    required super.category,
    required super.amount,
    required super.type,
    super.comment,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.millisecondsSinceEpoch,
      'category': category,
      'amount': amount,
      'type': type.name,
      'comment': comment,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      category: map['category'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: (map['type'] as String) == 'income' ? TransactionType.income : TransactionType.expense,
      comment: map['comment'] as String?,
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory TransactionModel.fromJson(Map<String, dynamic> json) => TransactionModel.fromMap(json);

  static String encodeList(List<TransactionModel> list) => jsonEncode(list.map((e) => e.toJson()).toList());
  static List<TransactionModel> decodeList(String jsonString) {
    final data = jsonDecode(jsonString) as List<dynamic>;
    return data.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
