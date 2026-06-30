import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_growth_insights_usecase.dart';
import 'insights_event.dart';
import 'insights_state.dart';

class InsightsBloc extends Bloc<InsightsEvent, InsightsState> {
  final GetGrowthInsightsUseCase getGrowthInsightsUseCase;

  InsightsBloc({
    required this.getGrowthInsightsUseCase,
  }) : super(InsightsInitial()) {
    on<LoadInsights>(_onLoadInsights);
  }

  Future<void> _onLoadInsights(LoadInsights event, Emitter<InsightsState> emit) async {
    emit(InsightsLoading());
    final result = await getGrowthInsightsUseCase(event.userId);
    result.fold(
      (failure) => emit(InsightsError(failure.message)),
      (insights) => emit(InsightsLoaded(insights)),
    );
  }
}
