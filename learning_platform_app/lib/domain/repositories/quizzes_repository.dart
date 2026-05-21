import '../entities/quiz.dart';
import '../entities/question.dart';
import '../entities/create_quiz_dto.dart';
import '../entities/start_quiz_response.dart';
import '../entities/submit_answer_item.dart';

abstract class QuizzesRepository {
  Future<List<Quiz>> getQuizzesByLesson(String lessonId);
  Future<Quiz> createQuiz(CreateQuizDto dto);
  Future<Quiz> updateQuiz(String id, CreateQuizDto dto);
  Future<void> deleteQuiz(String id);

  Future<List<Question>> getQuestionsByQuiz(String quizId);
  Future<Question> createQuestion({
    required String quizId,
    required String questionText,
    required List<QuestionOption> options,
    required int correctAnswerIndex,
    required int points,
  });
  Future<Question> updateQuestion(
    String id, {
    required String quizId,
    required String questionText,
    required List<QuestionOption> options,
    required int correctAnswerIndex,
    required int points,
  });
  Future<void> deleteQuestion(String id);

  Future<List<Quiz>> getAvailableQuizzes(String lessonId);
  Future<StartQuizResponse> startQuiz(String quizId);
  Future<int> submitQuiz(String attemptId, List<SubmitAnswerItem> answers);
  Future<List<Quiz>> getMyAttempts();
}
