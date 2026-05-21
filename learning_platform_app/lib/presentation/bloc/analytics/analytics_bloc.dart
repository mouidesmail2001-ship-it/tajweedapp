import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/analytics_repository.dart';
import 'analytics_event.dart';
import 'analytics_state.dart';

class AnalyticsBloc extends Bloc<AnalyticsEvent, AnalyticsState> {
  final AnalyticsRepository repo;
  AnalyticsBloc(this.repo) : super(AnalyticsInitial()) {
    on<LoadMyProgress>(_onLoadProgress);
    on<LoadMyActivities>(_onLoadActivities);
    on<LoadAdminProgress>(_onLoadAdminProgress);
    on<LoadAdminActivities>(_onLoadAdminActivities);
  }

  Future<void> _onLoadProgress(LoadMyProgress event, Emitter<AnalyticsState> emit) async {
    emit(AnalyticsLoading());
    try {
      final list = await repo.getMyProgress();
      emit(MyProgressLoaded(list));
    } catch (e) {
      emit(AnalyticsError(e.toString()));
    }
  }

  Future<void> _onLoadActivities(LoadMyActivities event, Emitter<AnalyticsState> emit) async {
    emit(AnalyticsLoading());
    try {
      final list = await repo.getMyActivities(since: event.since);
      emit(MyActivitiesLoaded(list));
    } catch (e) {
      emit(AnalyticsError(e.toString()));
    }
  }

  Future<void> _onLoadAdminProgress(LoadAdminProgress event, Emitter<AnalyticsState> emit) async {
    emit(AnalyticsLoading());
    try {
      final list = await repo.getAdminProgress(unitId: event.unitId);
      emit(AdminProgressLoaded(list));
    } catch (e) {
      emit(AnalyticsError(e.toString()));
    }
  }

  Future<void> _onLoadAdminActivities(LoadAdminActivities event, Emitter<AnalyticsState> emit) async {
    emit(AnalyticsLoading());
    try {
      final list = await repo.getAdminActivities(since: event.since);
      emit(AdminActivitiesLoaded(list));
    } catch (e) {
      emit(AnalyticsError(e.toString()));
    }
  }
}
