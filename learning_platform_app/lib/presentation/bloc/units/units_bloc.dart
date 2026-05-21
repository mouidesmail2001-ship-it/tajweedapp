import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/units_repository.dart';
import 'units_event.dart';
import 'units_state.dart';

class UnitsBloc extends Bloc<UnitsEvent, UnitsState> {
  final UnitsRepository repo;
  UnitsBloc(this.repo) : super(UnitsInitial()) {
    on<LoadUnits>(_onLoad);
    on<CreateUnitEvent>(_onCreate);
    on<UpdateUnitEvent>(_onUpdate);
    on<DeleteUnitEvent>(_onDelete);
  }

  Future<void> _onLoad(LoadUnits event, Emitter<UnitsState> emit) async {
    emit(UnitsLoading());
    try {
      final list = await repo.getUnits();
      emit(UnitsLoaded(list));
    } catch (e) {
      emit(UnitsError(e.toString()));
    }
  }

  Future<void> _onCreate(CreateUnitEvent event, Emitter<UnitsState> emit) async {
    try {
      await repo.createUnit(title: event.title, description: event.description, order: event.order);
      final list = await repo.getUnits();
      emit(UnitsLoaded(list));
    } catch (e) {
      emit(UnitsError(e.toString()));
    }
  }

  Future<void> _onUpdate(UpdateUnitEvent event, Emitter<UnitsState> emit) async {
    try {
      await repo.updateUnit(id: event.id, title: event.title, description: event.description, order: event.order);
      final list = await repo.getUnits();
      emit(UnitsLoaded(list));
    } catch (e) {
      emit(UnitsError(e.toString()));
    }
  }

  Future<void> _onDelete(DeleteUnitEvent event, Emitter<UnitsState> emit) async {
    try {
      await repo.deleteUnit(event.id);
      final list = await repo.getUnits();
      emit(UnitsLoaded(list));
    } catch (e) {
      emit(UnitsError(e.toString()));
    }
  }
}
