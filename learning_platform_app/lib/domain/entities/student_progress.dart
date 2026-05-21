class StudentProgress {
  final String id;
  final String studentId;
  final String unitId;
  final String unitTitle;
  final int completedLessonsCount;
  final int totalLessonsCount;
  final int progressPercentage;
  final DateTime? lastActivityDate;
  final String status;

  StudentProgress({
    required this.id,
    required this.studentId,
    required this.unitId,
    required this.unitTitle,
    required this.completedLessonsCount,
    required this.totalLessonsCount,
    required this.progressPercentage,
    required this.lastActivityDate,
    required this.status,
  });

  factory StudentProgress.fromJson(Map<String, dynamic> json) {
    return StudentProgress(
      id: json['id'].toString(),
      studentId: json['studentId']?.toString() ?? '',
      unitId: json['unitId'].toString(),
      unitTitle: json['unitTitle']?.toString() ?? '',
      completedLessonsCount: json['completedLessonsCount'] ?? 0,
      totalLessonsCount: json['totalLessonsCount'] ?? 0,
      progressPercentage: json['progressPercentage'] ?? 0,
      lastActivityDate: json['lastActivityDate'] != null
          ? DateTime.tryParse(json['lastActivityDate'].toString())
          : null,
      status: json['status']?.toString() ?? '',
    );
  }
}
