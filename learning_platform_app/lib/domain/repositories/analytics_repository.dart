import '../entities/student_progress.dart';
import '../entities/learning_activity.dart';

abstract class AnalyticsRepository {
  Future<List<StudentProgress>> getMyProgress();
  Future<List<LearningActivity>> getMyActivities({DateTime? since});
  Future<List<StudentProgress>> getAdminProgress({String? unitId});
  Future<List<LearningActivity>> getAdminActivities({DateTime? since});
}
