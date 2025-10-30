import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_strings.dart';
import '../../domain/entities/transaction_type.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionFormScreen extends StatefulWidget {
  final TransactionEntity? existing;
  const TransactionFormScreen({super.key, this.existing});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TransactionType _type;
  String? _category;
  final _amountCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  final _commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _type = ex?.type ?? TransactionType.expense;
    _category = ex?.category;
    if (ex != null) {
      _amountCtrl.text = ex.amount.toStringAsFixed(2);
      _date = ex.date;
      _commentCtrl.text = ex.comment ?? '';
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final categories = _type == TransactionType.income ? Categories.income : Categories.expense;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? AppStrings.editTransaction : AppStrings.addTransaction)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(value: TransactionType.income, label: Text('Income'), icon: Icon(Icons.add)),
                ButtonSegment(value: TransactionType.expense, label: Text('Expense'), icon: Icon(Icons.remove)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                // Reset category when type changes to avoid invalid selection assertion
                _category = null;
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: categories.contains(_category) ? _category : null,
              decoration: const InputDecoration(labelText: 'Category'),
              items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              validator: (v) => v == null ? 'Select category' : null,
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountCtrl,
              decoration: const InputDecoration(labelText: 'Amount', prefixText: ''),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null || val <= 0) return 'Enter a positive amount';
                return null;
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text('${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}'),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _commentCtrl,
              decoration: const InputDecoration(labelText: 'Comment (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.save),
              label: Text(isEdit ? 'Save Changes' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amountCtrl.text.trim());
    final tx = TransactionEntity(
      id: widget.existing?.id ?? const Uuid().v4(),
      date: _date,
      category: _category!,
      amount: amount,
      type: _type,
      comment: _commentCtrl.text.trim().isEmpty ? null : _commentCtrl.text.trim(),
    );
    Navigator.pop(context, tx);
  }
}
