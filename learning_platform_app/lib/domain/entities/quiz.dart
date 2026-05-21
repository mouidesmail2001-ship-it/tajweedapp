class Quiz {
  final String id;
  final String title;
  final String description;
  final String lessonId;
  final int timeLimit;
  final int passingScore;
  final bool isActive;
  final int maxAttempts;

  Quiz({
    required this.id,
    required this.title,
    required this.description,
    required this.lessonId,
    required this.timeLimit,
    required this.passingScore,
    required this.isActive,
    required this.maxAttempts,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      lessonId: json['lessonId']?.toString() ?? '',
      timeLimit: int.tryParse(json['timeLimit']?.toString() ?? '0') ?? 0,
      passingScore: int.tryParse(json['passingScore']?.toString() ?? '0') ?? 0,
      isActive: json['isActive'] == true || json['isActive']?.toString() == 'true',
      maxAttempts: int.tryParse(json['maxAttempts']?.toString() ?? '1') ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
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
