part of 'analytics_bloc.dart';

enum AnalyticsStatus { initial, loading, success, error }

class AnalyticsState extends Equatable {
  final AnalyticsStatus status;
  final List<MonthlyPoint> points;
  final String? errorMessage;

  const AnalyticsState({required this.status, required this.points, this.errorMessage});

  const AnalyticsState.initial() : status = AnalyticsStatus.initial, points = const [], errorMessage = null;

  AnalyticsState copyWith({AnalyticsStatus? status, List<MonthlyPoint>? points, String? errorMessage}) =>
      AnalyticsState(status: status ?? this.status, points: points ?? this.points, errorMessage: errorMessage);

  @override
  List<Object?> get props => [status, points, errorMessage];
}

