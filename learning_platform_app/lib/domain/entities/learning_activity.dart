class LearningActivity {
  final String activityType;
  final String entityId;
  final String entityName;
  final DateTime createdAt;
  final String? details;

  LearningActivity({
    required this.activityType,
    required this.entityId,
    required this.entityName,
    required this.createdAt,
    this.details,
  });

  factory LearningActivity.fromJson(Map<String, dynamic> json) {
    return LearningActivity(
      activityType: json['activityType']?.toString() ?? '',
      entityId: json['entityId']?.toString() ?? '',
      entityName: json['entityName']?.toString() ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      details: json['details']?.toString(),
    );
  }
}

