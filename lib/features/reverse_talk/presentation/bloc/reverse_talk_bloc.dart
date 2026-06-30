import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_reflection_sessions_usecase.dart';
import '../../domain/usecases/save_reflection_session_usecase.dart';
import 'reverse_talk_event.dart';
import 'reverse_talk_state.dart';

class ReverseTalkBloc extends Bloc<ReverseTalkEvent, ReverseTalkState> {
  final GetReflectionSessionsUseCase getReflectionSessionsUseCase;
  final SaveReflectionSessionUseCase saveReflectionSessionUseCase;

  ReverseTalkBloc({
    required this.getReflectionSessionsUseCase,
    required this.saveReflectionSessionUseCase,
  }) : super(ReverseTalkInitial()) {
    on<LoadReflectionSessions>(_onLoadReflectionSessions);
    on<SaveReflection>(_onSaveReflection);
  }

  Future<void> _onLoadReflectionSessions(
    LoadReflectionSessions event,
    Emitter<ReverseTalkState> emit,
  ) async {
    emit(ReverseTalkLoading());
    final result = await getReflectionSessionsUseCase(event.userId);
    result.fold(
      (failure) => emit(ReverseTalkError(failure.message)),
      (sessions) => emit(ReverseTalkLoaded(sessions)),
    );
  }

  Future<void> _onSaveReflection(
    SaveReflection event,
    Emitter<ReverseTalkState> emit,
  ) async {
    final result = await saveReflectionSessionUseCase(event.session);
    await result.fold(
      (failure) async => emit(ReverseTalkError(failure.message)),
      (session) async {
        add(LoadReflectionSessions(event.session.userId));
      },
    );
  }
}
