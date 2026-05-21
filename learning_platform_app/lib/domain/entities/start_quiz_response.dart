import 'question.dart';

class StartQuizResponse {
  final String attemptId;
  final String quizId;
  final String title;
  final int timeLimit;
  final List<Question> questions;

  StartQuizResponse({
    required this.attemptId,
    required this.quizId,
    required this.title,
    required this.timeLimit,
    required this.questions,
  });

  factory StartQuizResponse.fromJson(Map<String, dynamic> json) {
    final qList = (json['questions'] as List? ?? [])
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();
    return StartQuizResponse(
      attemptId: json['attemptId']?.toString() ?? '',
      quizId: json['quizId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      timeLimit: int.tryParse(json['timeLimit']?.toString() ?? '0') ?? 0,
      questions: qList,
    );
  }
}
