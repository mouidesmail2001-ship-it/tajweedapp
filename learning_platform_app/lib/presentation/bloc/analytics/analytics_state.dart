import '../../../domain/entities/student_progress.dart';
import '../../../domain/entities/learning_activity.dart';

abstract class AnalyticsState {}
class AnalyticsInitial extends AnalyticsState {}
class AnalyticsLoading extends AnalyticsState {}
class AnalyticsError extends AnalyticsState {
  final String message;
  AnalyticsError(this.message);
}

class MyProgressLoaded extends AnalyticsState {
  final List<StudentProgress> list;
  MyProgressLoaded(this.list);
}

class MyActivitiesLoaded extends AnalyticsState {
  final List<LearningActivity> list;
  MyActivitiesLoaded(this.list);
}

class AdminProgressLoaded extends AnalyticsState {
  final List<StudentProgress> list;
  AdminProgressLoaded(this.list);
}

class AdminActivitiesLoaded extends AnalyticsState {
  final List<LearningActivity> list;
  AdminActivitiesLoaded(this.list);
}
