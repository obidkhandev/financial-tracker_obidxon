part of 'filter_bloc.dart';

class FilterState extends Equatable {
  final TransactionType? type;
  final DateTime? from;
  final DateTime? to;
  final List<String> categories;
  final String? search;

  const FilterState({
    this.type,
    this.from,
    this.to,
    this.categories = const [],
    this.search,
  });

  FilterState copyWith({
    Object? type = _sentinel,
    Object? from = _sentinel,
    Object? to = _sentinel,
    List<String>? categories,
    Object? search = _sentinel,
  }) {
    return FilterState(
      type: identical(type, _sentinel) ? this.type : type as TransactionType?,
      from: identical(from, _sentinel) ? this.from : from as DateTime?,
      to: identical(to, _sentinel) ? this.to : to as DateTime?,
      categories: categories ?? this.categories,
      search: identical(search, _sentinel) ? this.search : search as String?,
    );
  }

  @override
  List<Object?> get props => [type, from, to, categories, search];
}

const _sentinel = Object();
