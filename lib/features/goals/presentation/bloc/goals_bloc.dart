import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_goals_usecase.dart';
import '../../domain/usecases/create_goal_usecase.dart';
import '../../domain/usecases/update_goal_usecase.dart';
import '../../domain/usecases/delete_goal_usecase.dart';
import 'goals_event.dart';
import 'goals_state.dart';
import '../../../../core/services/notification_service.dart';

class GoalsBloc extends Bloc<GoalsEvent, GoalsState> {
  final GetGoalsUseCase getGoalsUseCase;
  final CreateGoalUseCase createGoalUseCase;
  final UpdateGoalUseCase updateGoalUseCase;
  final DeleteGoalUseCase deleteGoalUseCase;

  GoalsBloc({
    required this.getGoalsUseCase,
    required this.createGoalUseCase,
    required this.updateGoalUseCase,
    required this.deleteGoalUseCase,
  }) : super(GoalsInitial()) {
    on<LoadGoals>(_onLoadGoals);
    on<AddGoal>(_onAddGoal);
    on<UpdateGoalEvent>(_onUpdateGoal);
    on<DeleteGoalEvent>(_onDeleteGoal);
  }

  Future<void> _onLoadGoals(LoadGoals event, Emitter<GoalsState> emit) async {
    emit(GoalsLoading());
    final result = await getGoalsUseCase(event.userId);
    result.fold(
      (failure) => emit(GoalsError(failure.message)),
      (goals) => emit(GoalsLoaded(goals)),
    );
  }

  Future<void> _onAddGoal(AddGoal event, Emitter<GoalsState> emit) async {
    final result = await createGoalUseCase(event.goal);
    await result.fold(
      (failure) async => emit(GoalsError(failure.message)),
      (goal) async {
        NotificationService().scheduleGoalReminders(goal);
        add(LoadGoals(event.goal.userId));
      },
    );
  }

  Future<void> _onUpdateGoal(UpdateGoalEvent event, Emitter<GoalsState> emit) async {
    final result = await updateGoalUseCase(event.goal);
    await result.fold(
      (failure) async => emit(GoalsError(failure.message)),
      (goal) async {
        NotificationService().scheduleGoalReminders(goal);
        add(LoadGoals(event.goal.userId));
      },
    );
  }

  Future<void> _onDeleteGoal(DeleteGoalEvent event, Emitter<GoalsState> emit) async {
    final result = await deleteGoalUseCase(event.goalId);
    await result.fold(
      (failure) async => emit(GoalsError(failure.message)),
      (_) async {
        NotificationService().cancelGoalReminders(event.goalId);
        add(LoadGoals(event.userId));
      },
    );
  }
}
