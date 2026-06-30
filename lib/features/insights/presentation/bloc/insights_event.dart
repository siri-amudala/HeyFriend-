import 'package:equatable/equatable.dart';

abstract class InsightsEvent extends Equatable {
  const InsightsEvent();

  @override
  List<Object?> get props => [];
}

class LoadInsights extends InsightsEvent {
  final String userId;

  const LoadInsights(this.userId);

  @override
  List<Object?> get props => [userId];
}
