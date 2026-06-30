import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_life_events_usecase.dart';
import '../../domain/usecases/create_life_event_usecase.dart';
import '../../domain/usecases/update_life_event_usecase.dart';
import '../../domain/usecases/delete_life_event_usecase.dart';
import 'life_events_event.dart';
import 'life_events_state.dart';

class LifeEventsBloc extends Bloc<LifeEventsEvent, LifeEventsState> {
  final GetLifeEventsUseCase getLifeEventsUseCase;
  final CreateLifeEventUseCase createLifeEventUseCase;
  final UpdateLifeEventUseCase updateLifeEventUseCase;
  final DeleteLifeEventUseCase deleteLifeEventUseCase;

  LifeEventsBloc({
    required this.getLifeEventsUseCase,
    required this.createLifeEventUseCase,
    required this.updateLifeEventUseCase,
    required this.deleteLifeEventUseCase,
  }) : super(LifeEventsInitial()) {
    on<LoadLifeEvents>(_onLoadLifeEvents);
    on<AddLifeEvent>(_onAddLifeEvent);
    on<UpdateLifeEventEvent>(_onUpdateLifeEvent);
    on<DeleteLifeEventEvent>(_onDeleteLifeEvent);
  }

  Future<void> _onLoadLifeEvents(LoadLifeEvents event, Emitter<LifeEventsState> emit) async {
    emit(LifeEventsLoading());
    final result = await getLifeEventsUseCase(event.userId);
    result.fold(
      (failure) => emit(LifeEventsError(failure.message)),
      (events) => emit(LifeEventsLoaded(events)),
    );
  }

  Future<void> _onAddLifeEvent(AddLifeEvent event, Emitter<LifeEventsState> emit) async {
    final result = await createLifeEventUseCase(event.event);
    await result.fold(
      (failure) async => emit(LifeEventsError(failure.message)),
      (created) async {
        add(LoadLifeEvents(event.event.userId));
      },
    );
  }

  Future<void> _onUpdateLifeEvent(UpdateLifeEventEvent event, Emitter<LifeEventsState> emit) async {
    final result = await updateLifeEventUseCase(event.event);
    await result.fold(
      (failure) async => emit(LifeEventsError(failure.message)),
      (updated) async {
        add(LoadLifeEvents(event.event.userId));
      },
    );
  }

  Future<void> _onDeleteLifeEvent(DeleteLifeEventEvent event, Emitter<LifeEventsState> emit) async {
    final result = await deleteLifeEventUseCase(event.eventId);
    await result.fold(
      (failure) async => emit(LifeEventsError(failure.message)),
      (_) async {
        add(LoadLifeEvents(event.userId));
      },
    );
  }
}
