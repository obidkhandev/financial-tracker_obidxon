import 'package:flutter/material.dart';

import '../../domain/entities/transaction_type.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionTile extends StatelessWidget {
  final TransactionEntity tx;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  const TransactionTile({super.key, required this.tx, this.onTap, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red.shade400,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete?.call(),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
          child: Icon(iconForCategory(tx.category, tx.type)),
        ),
        title: Text(tx.category),
        subtitle: Text('${DateUtilsX.formatDate(tx.date)}${tx.comment != null && tx.comment!.isNotEmpty ? ' • ${tx.comment}' : ''}'),
        trailing: Text(
          (tx.type == TransactionType.income ? '+' : '-') + formatCurrency(tx.amount),
          style: TextStyle(color: amountColor(context, tx.type), fontWeight: FontWeight.w600),
        ),
        onTap: onTap,
      ),
    );
  }
}
