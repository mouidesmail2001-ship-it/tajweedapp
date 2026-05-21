import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/lessons_repository.dart';
import 'lessons_event.dart';
import 'lessons_state.dart';

class LessonsBloc extends Bloc<LessonsEvent, LessonsState> {
  final LessonsRepository repo;

  LessonsBloc(this.repo) : super(LessonsInitial()) {
    on<LoadLessonsByUnit>(_onLoadLessons);
    on<LoadLessonDetail>(_onLoadDetail);
    on<CreateLessonEvent>(_onCreate);
    on<UpdateLessonEvent>(_onUpdate);
    on<DeleteLessonEvent>(_onDelete);
    on<TogglePublishEvent>(_onTogglePublish);
    on<MarkLessonCompletedEvent>(_onComplete);
  }

  Future<void> _onLoadLessons(
    LoadLessonsByUnit event,
    Emitter<LessonsState> emit,
  ) async {
    emit(LessonsLoading());
    try {
      final lessons = event.isAdmin
          ? await repo.getLessonsByUnit(event.unitId)
          : await repo.getPublishedLessonsByUnit(event.unitId);
      emit(LessonsLoaded(lessons));
    } catch (e) {
      emit(LessonError(e.toString()));
    }
  }

  Future<void> _onLoadDetail(
    LoadLessonDetail event,
    Emitter<LessonsState> emit,
  ) async {
    emit(LessonsLoading());
    try {
      final lesson = event.isAdmin
          ? await repo.getLessonById(event.id)
          : await repo.getStudentLessonById(event.id);
      emit(LessonDetailLoaded(lesson));
    } catch (e) {
      emit(LessonError(e.toString()));
    }
  }

  Future<void> _onCreate(
    CreateLessonEvent event,
    Emitter<LessonsState> emit,
  ) async {
    emit(LessonsLoading());
    try {
      await repo.createLesson(event.dto);
      emit(LessonOperationSuccess("Lesson created successfully"));
      // Should trigger reload in UI
    } catch (e) {
      emit(LessonError(e.toString()));
    }
  }

  Future<void> _onUpdate(
    UpdateLessonEvent event,
    Emitter<LessonsState> emit,
  ) async {
    emit(LessonsLoading());
    try {
      await repo.updateLesson(event.id, event.dto);
      emit(LessonOperationSuccess("Lesson updated successfully"));
    } catch (e) {
      emit(LessonError(e.toString()));
    }
  }

  Future<void> _onDelete(
    DeleteLessonEvent event,
    Emitter<LessonsState> emit,
  ) async {
    try {
      await repo.deleteLesson(event.id);
      add(LoadLessonsByUnit(event.unitId, isAdmin: true));
    } catch (e) {
      emit(LessonError(e.toString()));
    }
  }

  Future<void> _onTogglePublish(
    TogglePublishEvent event,
    Emitter<LessonsState> emit,
  ) async {
    try {
      await repo.togglePublish(event.id);
      add(LoadLessonsByUnit(event.unitId, isAdmin: true));
    } catch (e) {
      emit(LessonError(e.toString()));
    }
  }

  Future<void> _onComplete(
    MarkLessonCompletedEvent event,
    Emitter<LessonsState> emit,
  ) async {
    try {
      await repo.markLessonAsCompleted(event.id);
      emit(LessonOperationSuccess("Lesson completed!"));
      // Maybe reload detail to show completed status if we track it in detail
    } catch (e) {
      emit(LessonError(e.toString()));
    }
  }
}
