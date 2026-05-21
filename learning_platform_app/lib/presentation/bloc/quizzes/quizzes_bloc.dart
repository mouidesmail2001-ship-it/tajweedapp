import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../../domain/repositories/quizzes_repository.dart';
import '../../../domain/entities/create_quiz_dto.dart';
import '../../../domain/entities/submit_answer_item.dart';
import 'quizzes_event.dart';
import 'quizzes_state.dart';

class QuizzesBloc extends Bloc<QuizzesEvent, QuizzesState> {
  final QuizzesRepository repo;
  QuizzesBloc(this.repo) : super(QuizzesInitial()) {
    on<LoadQuizzesByLessonAdmin>(_onLoadQuizzesAdmin);
    on<CreateQuizEvent>(_onCreateQuiz);
    on<UpdateQuizEvent>(_onUpdateQuiz);
    on<DeleteQuizEvent>(_onDeleteQuiz);
    on<LoadQuestionsAdmin>(_onLoadQuestionsAdmin);
    on<CreateQuestionEvent>(_onCreateQuestion);
    on<UpdateQuestionEvent>(_onUpdateQuestion);
    on<DeleteQuestionEvent>(_onDeleteQuestion);
    on<LoadAvailableQuizzesEvent>(_onLoadAvailable);
    on<StartQuizEvent>(_onStartQuiz);
    on<SubmitQuizEvent>(_onSubmitQuiz);
    on<LoadMyAttemptsEvent>(_onLoadMyAttempts);
  }

  Future<void> _onLoadQuizzesAdmin(
    LoadQuizzesByLessonAdmin event,
    Emitter<QuizzesState> emit,
  ) async {
    emit(QuizzesLoading());
    try {
      final list = await repo.getQuizzesByLesson(event.lessonId);
      emit(QuizzesLoaded(list));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onCreateQuiz(
    CreateQuizEvent event,
    Emitter<QuizzesState> emit,
  ) async {
    emit(QuizzesLoading());
    try {
      await repo.createQuiz(
        CreateQuizDto(
          title: event.title,
          description: event.description,
          lessonId: event.lessonId,
          timeLimit: event.timeLimit,
          passingScore: event.passingScore,
          isActive: event.isActive,
          maxAttempts: event.maxAttempts,
        ),
      );
      emit(QuizOperationSuccess("Quiz created"));
      add(LoadQuizzesByLessonAdmin(event.lessonId));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onUpdateQuiz(
    UpdateQuizEvent event,
    Emitter<QuizzesState> emit,
  ) async {
    emit(QuizzesLoading());
    try {
      await repo.updateQuiz(
        event.id,
        CreateQuizDto(
          title: event.title,
          description: event.description,
          lessonId: event.lessonId,
          timeLimit: event.timeLimit,
          passingScore: event.passingScore,
          isActive: event.isActive,
          maxAttempts: event.maxAttempts,
        ),
      );
      emit(QuizOperationSuccess("Quiz updated"));
      add(LoadQuizzesByLessonAdmin(event.lessonId));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onDeleteQuiz(
    DeleteQuizEvent event,
    Emitter<QuizzesState> emit,
  ) async {
    try {
      await repo.deleteQuiz(event.id);
      add(LoadQuizzesByLessonAdmin(event.lessonId));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onLoadQuestionsAdmin(
    LoadQuestionsAdmin event,
    Emitter<QuizzesState> emit,
  ) async {
    emit(QuizzesLoading());
    try {
      final qs = await repo.getQuestionsByQuiz(event.quizId);
      emit(QuestionsLoaded(qs));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onCreateQuestion(
    CreateQuestionEvent event,
    Emitter<QuizzesState> emit,
  ) async {
    emit(QuizzesLoading());
    try {
      await repo.createQuestion(
        quizId: event.quizId,
        questionText: event.questionText,
        options: event.options,
        correctAnswerIndex: event.correctAnswerIndex,
        points: event.points,
      );
      emit(QuizOperationSuccess("Question created"));
      add(LoadQuestionsAdmin(event.quizId));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onUpdateQuestion(
    UpdateQuestionEvent event,
    Emitter<QuizzesState> emit,
  ) async {
    emit(QuizzesLoading());
    try {
      await repo.updateQuestion(
        event.id,
        quizId: event.quizId,
        questionText: event.questionText,
        options: event.options,
        correctAnswerIndex: event.correctAnswerIndex,
        points: event.points,
      );
      emit(QuizOperationSuccess("Question updated"));
      add(LoadQuestionsAdmin(event.quizId));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onDeleteQuestion(
    DeleteQuestionEvent event,
    Emitter<QuizzesState> emit,
  ) async {
    try {
      await repo.deleteQuestion(event.id);
      add(LoadQuestionsAdmin(event.quizId));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onLoadAvailable(
    LoadAvailableQuizzesEvent event,
    Emitter<QuizzesState> emit,
  ) async {
    emit(QuizzesLoading());
    try {
      final list = await repo.getAvailableQuizzes(event.lessonId);
      emit(QuizzesLoaded(list));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onStartQuiz(
    StartQuizEvent event,
    Emitter<QuizzesState> emit,
  ) async {
    emit(QuizzesLoading());
    try {
      final start = await repo.startQuiz(event.quizId);
      emit(QuizStarted(start));
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 403) {
        final data = e.response?.data;
        String msg = 'لقد وصلت إلى الحد الأقصى لمحاولات هذا الاختبار';
        if (data is Map && data['message'] != null) {
          msg = data['message'].toString();
        }
        emit(QuizWarning(msg));
      } else {
        emit(QuizError(e.toString()));
      }
    }
  }

  Future<void> _onSubmitQuiz(
    SubmitQuizEvent event,
    Emitter<QuizzesState> emit,
  ) async {
    emit(QuizzesLoading());
    try {
      final answers = event.answers
          .map(
            (x) => SubmitAnswerItem(
              questionId: x['questionId']?.toString() ?? '',
              selectedAnswerIndex:
                  int.tryParse(x['selectedAnswerIndex']?.toString() ?? '0') ??
                  0,
            ),
          )
          .toList();
      final score = await repo.submitQuiz(event.attemptId, answers);
      emit(QuizSubmitted(score));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }

  Future<void> _onLoadMyAttempts(
    LoadMyAttemptsEvent event,
    Emitter<QuizzesState> emit,
  ) async {
    emit(QuizzesLoading());
    try {
      final list = await repo.getMyAttempts();
      emit(AttemptsLoaded(list));
    } catch (e) {
      emit(QuizError(e.toString()));
    }
  }
}
