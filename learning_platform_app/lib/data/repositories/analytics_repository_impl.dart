import '../../domain/entities/student_progress.dart';
import '../../domain/entities/learning_activity.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/analytics_remote_data_source.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final AnalyticsRemoteDataSource remote;
  AnalyticsRepositoryImpl(this.remote);

  @override
  Future<List<StudentProgress>> getMyProgress() => remote.getMyProgress();

  @override
  Future<List<LearningActivity>> getMyActivities({DateTime? since}) =>
      remote.getMyActivities(since: since);

  @override
  Future<List<StudentProgress>> getAdminProgress({String? unitId}) =>
      remote.getAdminProgress(unitId: unitId);

  @override
  Future<List<LearningActivity>> getAdminActivities({DateTime? since}) =>
      remote.getAdminActivities(since: since);
}
