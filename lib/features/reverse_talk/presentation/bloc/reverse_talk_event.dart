import 'package:equatable/equatable.dart';
import '../../domain/entities/reflection_session.dart';

abstract class ReverseTalkEvent extends Equatable {
  const ReverseTalkEvent();

  @override
  List<Object?> get props => [];
}

class LoadReflectionSessions extends ReverseTalkEvent {
  final String userId;

  const LoadReflectionSessions(this.userId);

  @override
  List<Object?> get props => [userId];
}

class SaveReflection extends ReverseTalkEvent {
  final ReflectionSession session;

  const SaveReflection(this.session);

  @override
  List<Object?> get props => [session];
}
