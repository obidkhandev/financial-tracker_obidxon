part of 'analytics_bloc.dart';

abstract class AnalyticsEvent extends Equatable {
  const AnalyticsEvent();
  @override
  List<Object?> get props => [];
}

class AnalyticsLoadRequested extends AnalyticsEvent {
  final int months;
  const AnalyticsLoadRequested({this.months = 6});
  @override
  List<Object?> get props => [months];
}

