import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/transaction_repository.dart';
import '../../../domain/usecases/get_monthly_analytics.dart';
import '../../../core/utils/logger.dart';

part 'analytics_event.dart';
part 'analytics_state.dart';

class AnalyticsBloc extends Bloc<AnalyticsEvent, AnalyticsState> {
  final GetMonthlyAnalytics getMonthly;
  AnalyticsBloc({required this.getMonthly}) : super(const AnalyticsState.initial()) {
    on<AnalyticsLoadRequested>(_onLoad);
  }

  Future<void> _onLoad(AnalyticsLoadRequested event, Emitter<AnalyticsState> emit) async {
    dLog('AnalyticsBloc: Load start', {'months': event.months});
    emit(state.copyWith(status: AnalyticsStatus.loading));
    try {
      final data = await getMonthly(months: event.months);
      dLog('AnalyticsBloc: Load complete', {'points': data.length});
      emit(state.copyWith(status: AnalyticsStatus.success, points: data));
    } catch (e) {
      dLog('AnalyticsBloc: Load error', e);
      emit(state.copyWith(status: AnalyticsStatus.error, errorMessage: e.toString()));
    }
  }
}
