import 'package:dio/dio.dart';
import '../../domain/entities/student_progress.dart';
import '../../domain/entities/learning_activity.dart';

class AnalyticsRemoteDataSource {
  final Dio dio;
  AnalyticsRemoteDataSource(this.dio);

  Future<List<StudentProgress>> getMyProgress() async {
    final res = await dio.get('Progress/my');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(StudentProgress.fromJson).toList();
  }

  Future<List<LearningActivity>> getMyActivities({DateTime? since}) async {
    final res = await dio.get('Progress/my-activities', queryParameters: {
      if (since != null) 'since': since.toIso8601String(),
    });
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(LearningActivity.fromJson).toList();
  }

  Future<List<StudentProgress>> getAdminProgress({String? unitId}) async {
    final res = await dio.get('AdminAnalytics/progress', queryParameters: {
      if (unitId != null) 'unitId': unitId,
    });
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(StudentProgress.fromJson).toList();
  }

  Future<List<LearningActivity>> getAdminActivities({DateTime? since}) async {
    final res = await dio.get('AdminAnalytics/activities', queryParameters: {
      if (since != null) 'since': since.toIso8601String(),
    });
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(LearningActivity.fromJson).toList();
  }
}
