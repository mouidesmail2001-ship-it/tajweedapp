import 'package:dio/dio.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/create_lesson_dto.dart';

class LessonsRemoteDataSource {
  final Dio dio;

  LessonsRemoteDataSource(this.dio);

  Future<List<Lesson>> getLessonsByUnit(String unitId) async {
    final response = await dio.get('lessons/by-unit/$unitId');
    return (response.data as List).map((x) => Lesson.fromJson(x)).toList();
  }

  Future<Lesson> getLessonById(String id) async {
    final response = await dio.get('lessons/$id');
    return Lesson.fromJson(response.data);
  }

  Future<Lesson> createLesson(CreateLessonDto dto) async {
    final response = await dio.post('lessons', data: dto.toJson());
    return Lesson.fromJson(response.data);
  }

  Future<Lesson> updateLesson(String id, CreateLessonDto dto) async {
    final response = await dio.put('lessons/$id', data: dto.toJson());
    return Lesson.fromJson(response.data);
  }

  Future<void> deleteLesson(String id) async {
    await dio.delete('lessons/$id');
  }

  Future<void> togglePublish(String id) async {
    await dio.patch('lessons/$id/publish');
  }

  Future<List<Lesson>> getPublishedLessonsByUnit(String unitId) async {
    final response = await dio.get('lessons/published/$unitId');
    return (response.data as List).map((x) => Lesson.fromJson(x)).toList();
  }

  Future<Lesson> getStudentLessonById(String id) async {
    final response = await dio.get('lessons/$id/student');
    return Lesson.fromJson(response.data);
  }

  Future<void> markLessonAsCompleted(String id) async {
    await dio.post('lessons/$id/complete');
  }
}
