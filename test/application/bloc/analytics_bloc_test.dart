import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_task_effective_mobile/application/bloc/analytics/analytics_bloc.dart';
import 'package:test_task_effective_mobile/domain/repositories/transaction_repository.dart';
import 'package:test_task_effective_mobile/domain/usecases/get_monthly_analytics.dart';

class _MockGetMonthly extends Mock implements GetMonthlyAnalytics {}

void main() {
  group('AnalyticsBloc', () {
    late _MockGetMonthly getMonthly;
    late AnalyticsBloc bloc;

    setUp(() {
      getMonthly = _MockGetMonthly();
      bloc = AnalyticsBloc(getMonthly: getMonthly);
    });

    blocTest<AnalyticsBloc, AnalyticsState>(
      'loads monthly points',
      build: () {
        when(() => getMonthly(months: any(named: 'months'))).thenAnswer((_) async => [
              MonthlyPoint(month: DateTime(2024, 1), income: 100, expense: 50),
            ]);
        return bloc;
      },
      act: (b) => b.add(const AnalyticsLoadRequested(months: 6)),
      expect: () => [
        isA<AnalyticsState>().having((s) => s.status, 'status', AnalyticsStatus.loading),
        isA<AnalyticsState>()
            .having((s) => s.status, 'status', AnalyticsStatus.success)
            .having((s) => s.points.length, 'len', 1),
      ],
      verify: (b) => verify(() => getMonthly(months: 6)).called(1),
    );
  });
}

