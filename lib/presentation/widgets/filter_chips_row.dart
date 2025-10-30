import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_task_effective_mobile/domain/entities/transaction_type.dart';

import '../../application/bloc/filter/filter_bloc.dart';
import '../../core/constants/app_strings.dart';

class FilterChipsRow extends StatelessWidget {
  final VoidCallback onApply; // trigger outer list reload
  const FilterChipsRow({super.key, required this.onApply});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FilterBloc, FilterState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: state.type == null,
                  onSelected: (_) {
                    context.read<FilterBloc>().add(const FilterTypeChanged(null));
                    onApply();
                  },
                ),
                FilterChip(
                  label: const Text('Income'),
                  selected: state.type == TransactionType.income,
                  onSelected: (_) {
                    context.read<FilterBloc>().add(const FilterTypeChanged(TransactionType.income));
                    onApply();
                  },
                ),
                FilterChip(
                  label: const Text('Expense'),
                  selected: state.type == TransactionType.expense,
                  onSelected: (_) {
                    context.read<FilterBloc>().add(const FilterTypeChanged(TransactionType.expense));
                    onApply();
                  },
                ),
                const SizedBox(width: 12),
                ActionChip(
                  label: const Text('Today'),
                  onPressed: () {
                    final now = DateTime.now();
                    final from = DateTime(now.year, now.month, now.day);
                    final to = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
                    context.read<FilterBloc>().add(FilterDateRangeChanged(from: from, to: to));
                    onApply();
                  },
                ),
                ActionChip(
                  label: const Text('Week'),
                  onPressed: () {
                    final now = DateTime.now();
                    final from = now.subtract(Duration(days: now.weekday - 1));
                    final start = DateTime(from.year, from.month, from.day);
                    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
                    context.read<FilterBloc>().add(FilterDateRangeChanged(from: start, to: end));
                    onApply();
                  },
                ),
                ActionChip(
                  label: const Text('Month'),
                  onPressed: () {
                    final now = DateTime.now();
                    final start = DateTime(now.year, now.month, 1);
                    final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999);
                    context.read<FilterBloc>().add(FilterDateRangeChanged(from: start, to: end));
                    onApply();
                  },
                ),
                const SizedBox(width: 12),
                ActionChip(
                  label: const Text('Categories'),
                  onPressed: () async {
                    final selected = await showDialog<List<String>>(
                      context: context,
                      builder: (ctx) => _CategoryDialog(initial: state.categories),
                    );
                    if (selected != null) {
                      context.read<FilterBloc>().add(FilterCategoriesChanged(selected));
                      onApply();
                    }
                  },
                ),
                ActionChip(
                  label: const Text('Clear'),
                  onPressed: () {
                    context.read<FilterBloc>().add(const FilterCleared());
                    onApply();
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search comments'),
              onChanged: (v) {
                context.read<FilterBloc>().add(FilterSearchChanged(v));
                onApply();
              },
            ),
          ],
        );
      },
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  final List<String> initial;
  const _CategoryDialog({required this.initial});
  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final Set<String> _selected = {...widget.initial};
  @override
  Widget build(BuildContext context) {
    final items = [...Categories.income, ...Categories.expense];
    return AlertDialog(
      title: const Text('Select categories'),
      content: SingleChildScrollView(
        child: Wrap(
          spacing: 8,
          children: [
            for (final c in items)
              FilterChip(
                label: Text(c),
                selected: _selected.contains(c),
                onSelected: (s) => setState(() => s ? _selected.add(c) : _selected.remove(c)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _selected.toList()), child: const Text('Apply')),
      ],
    );
  }
}

