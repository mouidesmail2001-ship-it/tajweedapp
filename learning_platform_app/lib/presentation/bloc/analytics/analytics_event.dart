abstract class AnalyticsEvent {}

class LoadMyProgress extends AnalyticsEvent {}

class LoadMyActivities extends AnalyticsEvent {
  final DateTime? since;
  LoadMyActivities({this.since});
}

class LoadAdminProgress extends AnalyticsEvent {
  final String? unitId;
  LoadAdminProgress({this.unitId});
}

class LoadAdminActivities extends AnalyticsEvent {
  final DateTime? since;
  LoadAdminActivities({this.since});
}
