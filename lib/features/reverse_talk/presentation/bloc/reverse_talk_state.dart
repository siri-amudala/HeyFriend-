import 'package:equatable/equatable.dart';
import '../../domain/entities/reflection_session.dart';

abstract class ReverseTalkState extends Equatable {
  const ReverseTalkState();

  @override
  List<Object?> get props => [];
}

class ReverseTalkInitial extends ReverseTalkState {}

class ReverseTalkLoading extends ReverseTalkState {}

class ReverseTalkLoaded extends ReverseTalkState {
  final List<ReflectionSession> sessions;

  const ReverseTalkLoaded(this.sessions);

  @override
  List<Object?> get props => [sessions];
}

class ReverseTalkError extends ReverseTalkState {
  final String message;

  const ReverseTalkError(this.message);

  @override
  List<Object?> get props => [message];
}
