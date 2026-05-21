import 'package:dio/dio.dart';
import '../../domain/entities/quiz.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/create_quiz_dto.dart';
import '../../domain/entities/start_quiz_response.dart';
import '../../domain/entities/submit_answer_item.dart';

class QuizzesRemoteDataSource {
  final Dio dio;
  QuizzesRemoteDataSource(this.dio);

  Future<List<Quiz>> getQuizzesByLesson(String lessonId) async {
    final res = await dio.get('Quizzes/by-lesson/$lessonId');
    return (res.data as List).map((e) => Quiz.fromJson(e)).toList();
  }

  Future<Quiz> createQuiz(CreateQuizDto dto) async {
    final res = await dio.post('Quizzes', data: dto.toJson());
    return Quiz.fromJson(res.data);
  }

  Future<Quiz> updateQuiz(String id, CreateQuizDto dto) async {
    final res = await dio.put('Quizzes/$id', data: dto.toJson());
    return Quiz.fromJson(res.data);
  }

  Future<void> deleteQuiz(String id) async {
    await dio.delete('Quizzes/$id');
  }

  Future<List<Question>> getQuestionsByQuiz(String quizId) async {
    final res = await dio.get('Questions/$quizId/list');
    return (res.data as List).map((e) => Question.fromJson(e)).toList();
  }

  Future<Question> createQuestion({
    required String quizId,
    required String questionText,
    required List<QuestionOption> options,
    required int correctAnswerIndex,
    required int points,
  }) async {
    final body = {
      'quizId': quizId,
      'questionText': questionText,
      'options': options.map((e) => e.toJson()).toList(),
      'correctAnswerIndex': correctAnswerIndex,
      'points': points,
    };
    final res = await dio.post('Questions', data: body);
    return Question.fromJson(res.data);
  }

  Future<Question> updateQuestion(
    String id, {
    required String quizId,
    required String questionText,
    required List<QuestionOption> options,
    required int correctAnswerIndex,
    required int points,
  }) async {
    final body = {
      'quizId': quizId,
      'questionText': questionText,
      'options': options.map((e) => e.toJson()).toList(),
      'correctAnswerIndex': correctAnswerIndex,
      'points': points,
    };
    final res = await dio.put('Questions/$id', data: body);
    return Question.fromJson(res.data);
  }

  Future<void> deleteQuestion(String id) async {
    await dio.delete('Questions/$id');
  }

  Future<String> uploadAudio(String filePath) async {
    final fileName = filePath.split('/').last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
    });
    final res = await dio.post('OralTests/upload-reference', data: formData);
    return res.data['url'] as String;
  }

  Future<List<Quiz>> getAvailableQuizzes(String lessonId) async {
    final res = await dio.get('Quizzes/available/$lessonId');
    return (res.data as List).map((e) => Quiz.fromJson(e)).toList();
  }

  Future<StartQuizResponse> startQuiz(String quizId) async {
    final res = await dio.post('QuizAttempts/start/$quizId');
    return StartQuizResponse.fromJson(res.data);
  }

  Future<int> submitQuiz(
    String attemptId,
    List<SubmitAnswerItem> answers,
  ) async {
    final body = {'answers': answers.map((e) => e.toJson()).toList()};
    final res = await dio.post('QuizAttempts/$attemptId/submit', data: body);
    final data = res.data;
    final score = data is Map<String, dynamic> ? data['score'] : null;
    return int.tryParse(score?.toString() ?? '0') ?? 0;
  }

  Future<List<Quiz>> getMyAttempts() async {
    final res = await dio.get('QuizAttempts/my-attempts');
    return (res.data as List).map((e) => Quiz.fromJson(e)).toList();
  }
}
