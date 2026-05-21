class CreateQuizDto {
  final String title;
  final String description;
  final String lessonId;
  final int timeLimit;
  final int passingScore;
  final bool isActive;
  final int maxAttempts;

  CreateQuizDto({
    required this.title,
    required this.description,
    required this.lessonId,
    required this.timeLimit,
    required this.passingScore,
    required this.isActive,
    required this.maxAttempts,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'lessonId': lessonId,
      'timeLimit': timeLimit,
      'passingScore': passingScore,
      'isActive': isActive,
      'maxAttempts': maxAttempts,
    };
  }
}
