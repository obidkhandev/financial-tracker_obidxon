part of 'filter_bloc.dart';

abstract class FilterEvent extends Equatable {
  const FilterEvent();
  @override
  List<Object?> get props => [];
}

class FilterTypeChanged extends FilterEvent {
  final TransactionType? type; // null = All
  const FilterTypeChanged(this.type);
  @override
  List<Object?> get props => [type];
}

class FilterDateRangeChanged extends FilterEvent {
  final DateTime? from;
  final DateTime? to;
  const FilterDateRangeChanged({this.from, this.to});
  @override
  List<Object?> get props => [from, to];
}

class FilterCategoriesChanged extends FilterEvent {
  final List<String> categories;
  const FilterCategoriesChanged(this.categories);
  @override
  List<Object?> get props => [categories];
}

class FilterSearchChanged extends FilterEvent {
  final String? search;
  const FilterSearchChanged(this.search);
  @override
  List<Object?> get props => [search];
}

class FilterCleared extends FilterEvent {
  const FilterCleared();
}

