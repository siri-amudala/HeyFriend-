import 'package:equatable/equatable.dart';
import '../../domain/entities/growth_insights.dart';

abstract class InsightsState extends Equatable {
  const InsightsState();

  @override
  List<Object?> get props => [];
}

class InsightsInitial extends InsightsState {}

class InsightsLoading extends InsightsState {}

class InsightsLoaded extends InsightsState {
  final GrowthInsights insights;

  const InsightsLoaded(this.insights);

  @override
  List<Object?> get props => [insights];
}

class InsightsError extends InsightsState {
  final String message;

  const InsightsError(this.message);

  @override
  List<Object?> get props => [message];
}
