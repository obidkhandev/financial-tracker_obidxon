import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/transaction_type.dart';
import '../../../core/utils/logger.dart';
import '../../../domain/repositories/transaction_repository.dart';

part 'filter_event.dart';
part 'filter_state.dart';

class FilterBloc extends Bloc<FilterEvent, FilterState> {
  FilterBloc() : super(const FilterState()) {
    on<FilterTypeChanged>((e, emit) {
      dLog('FilterBloc: type', e.type);
      emit(state.copyWith(type: e.type));
    });
    on<FilterDateRangeChanged>((e, emit) {
      dLog('FilterBloc: dateRange', {'from': e.from, 'to': e.to});
      emit(state.copyWith(from: e.from, to: e.to));
    });
    on<FilterCategoriesChanged>((e, emit) {
      dLog('FilterBloc: categories', e.categories);
      emit(state.copyWith(categories: e.categories));
    });
    on<FilterSearchChanged>((e, emit) {
      dLog('FilterBloc: search', e.search);
      emit(state.copyWith(search: e.search));
    });
    on<FilterCleared>((e, emit) {
      dLog('FilterBloc: cleared');
      emit(const FilterState());
    });
  }

  TransactionFilter toFilter() => TransactionFilter(
        type: state.type,
        from: state.from,
        to: state.to,
        categories: state.categories.isEmpty ? null : state.categories,
        search: state.search?.trim().isEmpty ?? true ? null : state.search,
      );
}
