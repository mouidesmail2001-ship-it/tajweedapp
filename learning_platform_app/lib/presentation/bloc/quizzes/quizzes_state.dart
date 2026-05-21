import '../../../domain/entities/quiz.dart';
import '../../../domain/entities/question.dart';
import '../../../domain/entities/start_quiz_response.dart';

abstract class QuizzesState {}

class QuizzesInitial extends QuizzesState {}

class QuizzesLoading extends QuizzesState {}

class QuizzesLoaded extends QuizzesState {
  final List<Quiz> quizzes;
  QuizzesLoaded(this.quizzes);
}

class QuestionsLoaded extends QuizzesState {
  final List<Question> questions;
  QuestionsLoaded(this.questions);
}

class QuizStarted extends QuizzesState {
  final StartQuizResponse start;
  QuizStarted(this.start);
}

class QuizSubmitted extends QuizzesState {
  final int score;
  QuizSubmitted(this.score);
}

class AttemptsLoaded extends QuizzesState {
  final List<Quiz> attempts;
  AttemptsLoaded(this.attempts);
}

class QuizOperationSuccess extends QuizzesState {
  final String message;
  QuizOperationSuccess(this.message);
}

class QuizError extends QuizzesState {
  final String message;
  QuizError(this.message);
}

class QuizWarning extends QuizzesState {
  final String message;
  QuizWarning(this.message);
}
