import 'package:equatable/equatable.dart';
import '../../domain/entities/life_event.dart';

abstract class LifeEventsState extends Equatable {
  const LifeEventsState();

  @override
  List<Object?> get props => [];
}

class LifeEventsInitial extends LifeEventsState {}

class LifeEventsLoading extends LifeEventsState {}

class LifeEventsLoaded extends LifeEventsState {
  final List<LifeEvent> lifeEvents;

  const LifeEventsLoaded(this.lifeEvents);

  @override
  List<Object?> get props => [lifeEvents];
}

class LifeEventsError extends LifeEventsState {
  final String message;

  const LifeEventsError(this.message);

  @override
  List<Object?> get props => [message];
}
