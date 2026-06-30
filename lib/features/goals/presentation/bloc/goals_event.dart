import 'package:equatable/equatable.dart';
import '../../domain/entities/goal.dart';

abstract class GoalsEvent extends Equatable {
  const GoalsEvent();

  @override
  List<Object?> get props => [];
}

class LoadGoals extends GoalsEvent {
  final String userId;

  const LoadGoals(this.userId);

  @override
  List<Object?> get props => [userId];
}

class AddGoal extends GoalsEvent {
  final Goal goal;

  const AddGoal(this.goal);

  @override
  List<Object?> get props => [goal];
}

class UpdateGoalEvent extends GoalsEvent {
  final Goal goal;

  const UpdateGoalEvent(this.goal);

  @override
  List<Object?> get props => [goal];
}

class DeleteGoalEvent extends GoalsEvent {
  final String goalId;
  final String userId;

  const DeleteGoalEvent({required this.goalId, required this.userId});

  @override
  List<Object?> get props => [goalId, userId];
}
