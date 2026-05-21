import '../../domain/entities/quiz.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/create_quiz_dto.dart';
import '../../domain/entities/start_quiz_response.dart';
import '../../domain/entities/submit_answer_item.dart';
import '../../domain/repositories/quizzes_repository.dart';
import '../datasources/quizzes_remote_data_source.dart';

class QuizzesRepositoryImpl implements QuizzesRepository {
  final QuizzesRemoteDataSource remote;
  QuizzesRepositoryImpl(this.remote);

  @override
  Future<Quiz> createQuiz(CreateQuizDto dto) => remote.createQuiz(dto);

  @override
  Future<void> deleteQuiz(String id) => remote.deleteQuiz(id);

  @override
  Future<List<Quiz>> getQuizzesByLesson(String lessonId) => remote.getQuizzesByLesson(lessonId);

  @override
  Future<Quiz> updateQuiz(String id, CreateQuizDto dto) => remote.updateQuiz(id, dto);

  @override
  Future<List<Question>> getQuestionsByQuiz(String quizId) => remote.getQuestionsByQuiz(quizId);

  @override
  Future<Question> createQuestion({
    required String quizId,
    required String questionText,
    required List<QuestionOption> options,
    required int correctAnswerIndex,
    required int points,
  }) => remote.createQuestion(
        quizId: quizId,
        questionText: questionText,
        options: options,
        correctAnswerIndex: correctAnswerIndex,
        points: points,
      );

  @override
  Future<Question> updateQuestion(
    String id, {
    required String quizId,
    required String questionText,
    required List<QuestionOption> options,
    required int correctAnswerIndex,
    required int points,
  }) => remote.updateQuestion(
        id,
        quizId: quizId,
        questionText: questionText,
        options: options,
        correctAnswerIndex: correctAnswerIndex,
        points: points,
      );

  @override
  Future<void> deleteQuestion(String id) => remote.deleteQuestion(id);

  @override
  Future<List<Quiz>> getAvailableQuizzes(String lessonId) => remote.getAvailableQuizzes(lessonId);

  @override
  Future<StartQuizResponse> startQuiz(String quizId) => remote.startQuiz(quizId);

  @override
  Future<int> submitQuiz(String attemptId, List<SubmitAnswerItem> answers) =>
      remote.submitQuiz(attemptId, answers);

  @override
  Future<List<Quiz>> getMyAttempts() => remote.getMyAttempts();
}
