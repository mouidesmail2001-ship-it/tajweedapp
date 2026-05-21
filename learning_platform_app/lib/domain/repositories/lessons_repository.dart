import '../entities/lesson.dart';
import '../entities/create_lesson_dto.dart';

abstract class LessonsRepository {
  // Admin
  Future<List<Lesson>> getLessonsByUnit(String unitId);
  Future<Lesson> getLessonById(String id);
  Future<Lesson> createLesson(CreateLessonDto dto);
  Future<Lesson> updateLesson(String id, CreateLessonDto dto);
  Future<void> deleteLesson(String id);
  Future<void> togglePublish(String id);

  // Student
  Future<List<Lesson>> getPublishedLessonsByUnit(String unitId);
  Future<Lesson> getStudentLessonById(String id);
  Future<void> markLessonAsCompleted(String id);
}
