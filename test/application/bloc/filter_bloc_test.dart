import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_task_effective_mobile/application/bloc/filter/filter_bloc.dart';
import 'package:test_task_effective_mobile/domain/entities/transaction_type.dart';

void main() {
  group('FilterBloc', () {
    blocTest<FilterBloc, FilterState>(
      'updates type',
      build: () => FilterBloc(),
      act: (b) => b.add(const FilterTypeChanged(TransactionType.income)),
      expect: () => [
        isA<FilterState>().having((s) => s.type, 'type', TransactionType.income),
      ],
    );

    blocTest<FilterBloc, FilterState>(
      'updates date range',
      build: () => FilterBloc(),
      act: (b) => b.add(FilterDateRangeChanged(from: DateTime(2024, 1, 1), to: DateTime(2024, 1, 31))),
      expect: () => [
        isA<FilterState>()
            .having((s) => s.from, 'from', DateTime(2024, 1, 1))
            .having((s) => s.to, 'to', DateTime(2024, 1, 31)),
      ],
    );
  });
}

