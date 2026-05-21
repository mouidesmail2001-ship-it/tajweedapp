import '../../../domain/entities/question.dart';

abstract class QuizzesEvent {}

class LoadQuizzesByLessonAdmin extends QuizzesEvent {
  final String lessonId;
  LoadQuizzesByLessonAdmin(this.lessonId);
}

class CreateQuizEvent extends QuizzesEvent {
  final String lessonId;
  final String title;
  final String description;
  final int timeLimit;
  final int passingScore;
  final bool isActive;
  final int maxAttempts;
  CreateQuizEvent({
    required this.lessonId,
    required this.title,
    required this.description,
    required this.timeLimit,
    required this.passingScore,
    required this.isActive,
    required this.maxAttempts,
  });
}

class UpdateQuizEvent extends QuizzesEvent {
  final String id;
  final String lessonId;
  final String title;
  final String description;
  final int timeLimit;
  final int passingScore;
  final bool isActive;
  final int maxAttempts;
  UpdateQuizEvent({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.description,
    required this.timeLimit,
    required this.passingScore,
    required this.isActive,
    required this.maxAttempts,
  });
}

class DeleteQuizEvent extends QuizzesEvent {
  final String id;
  final String lessonId;
  DeleteQuizEvent(this.id, this.lessonId);
}

class LoadQuestionsAdmin extends QuizzesEvent {
  final String quizId;
  LoadQuestionsAdmin(this.quizId);
}

class CreateQuestionEvent extends QuizzesEvent {
  final String quizId;
  final String questionText;
  final List<QuestionOption> options;
  final int correctAnswerIndex;
  final int points;
  CreateQuestionEvent({
    required this.quizId,
    required this.questionText,
    required this.options,
    required this.correctAnswerIndex,
    required this.points,
  });
}

class UpdateQuestionEvent extends QuizzesEvent {
  final String id;
  final String quizId;
  final String questionText;
  final List<QuestionOption> options;
  final int correctAnswerIndex;
  final int points;
  UpdateQuestionEvent({
    required this.id,
    required this.quizId,
    required this.questionText,
    required this.options,
    required this.correctAnswerIndex,
    required this.points,
  });
}

class DeleteQuestionEvent extends QuizzesEvent {
  final String id;
  final String quizId;
  DeleteQuestionEvent(this.id, this.quizId);
}

class LoadAvailableQuizzesEvent extends QuizzesEvent {
  final String lessonId;
  LoadAvailableQuizzesEvent(this.lessonId);
}

class StartQuizEvent extends QuizzesEvent {
  final String quizId;
  StartQuizEvent(this.quizId);
}

class SubmitQuizEvent extends QuizzesEvent {
  final String attemptId;
  final List<Map<String, dynamic>> answers;
  SubmitQuizEvent(this.attemptId, this.answers);
}

class LoadMyAttemptsEvent extends QuizzesEvent {}
