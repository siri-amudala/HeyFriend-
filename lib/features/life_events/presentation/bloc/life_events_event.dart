import 'package:equatable/equatable.dart';
import '../../domain/entities/life_event.dart';

abstract class LifeEventsEvent extends Equatable {
  const LifeEventsEvent();

  @override
  List<Object?> get props => [];
}

class LoadLifeEvents extends LifeEventsEvent {
  final String userId;

  const LoadLifeEvents(this.userId);

  @override
  List<Object?> get props => [userId];
}

class AddLifeEvent extends LifeEventsEvent {
  final LifeEvent event;

  const AddLifeEvent(this.event);

  @override
  List<Object?> get props => [event];
}

class UpdateLifeEventEvent extends LifeEventsEvent {
  final LifeEvent event;

  const UpdateLifeEventEvent(this.event);

  @override
  List<Object?> get props => [event];
}

class DeleteLifeEventEvent extends LifeEventsEvent {
  final String eventId;
  final String userId;

  const DeleteLifeEventEvent({required this.eventId, required this.userId});

  @override
  List<Object?> get props => [eventId, userId];
}
