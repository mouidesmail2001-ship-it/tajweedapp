import '../../domain/entities/lesson.dart';
import '../../domain/entities/create_lesson_dto.dart';
import '../../domain/repositories/lessons_repository.dart';
import '../datasources/lessons_remote_data_source.dart';

class LessonsRepositoryImpl implements LessonsRepository {
  final LessonsRemoteDataSource remote;

  LessonsRepositoryImpl(this.remote);

  @override
  Future<List<Lesson>> getLessonsByUnit(String unitId) => remote.getLessonsByUnit(unitId);

  @override
  Future<Lesson> getLessonById(String id) => remote.getLessonById(id);

  @override
  Future<Lesson> createLesson(CreateLessonDto dto) => remote.createLesson(dto);

  @override
  Future<Lesson> updateLesson(String id, CreateLessonDto dto) => remote.updateLesson(id, dto);

  @override
  Future<void> deleteLesson(String id) => remote.deleteLesson(id);

  @override
  Future<void> togglePublish(String id) => remote.togglePublish(id);

  @override
  Future<List<Lesson>> getPublishedLessonsByUnit(String unitId) => remote.getPublishedLessonsByUnit(unitId);

  @override
  Future<Lesson> getStudentLessonById(String id) => remote.getStudentLessonById(id);

  @override
  Future<void> markLessonAsCompleted(String id) => remote.markLessonAsCompleted(id);
}
