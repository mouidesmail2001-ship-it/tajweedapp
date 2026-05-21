import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/di/injection_container.dart';
import '../presentation/bloc/quizzes/quizzes_bloc.dart';
import '../presentation/bloc/quizzes/quizzes_event.dart';
import '../presentation/bloc/quizzes/quizzes_state.dart';
import 'quiz_taking_page.dart';
import '../domain/entities/quiz.dart';

class QuizStartPage extends StatelessWidget {
  final String quizId;
  final String quizTitle;
  final Quiz quiz;
  const QuizStartPage({
    super.key,
    required this.quizId,
    required this.quizTitle,
    required this.quiz,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuizzesBloc>(
      create: (_) => QuizzesBloc(sl()),
      child: Scaffold(
        appBar: AppBar(title: Text(quizTitle)),
        body: BlocConsumer<QuizzesBloc, QuizzesState>(
          listener: (context, state) {
            if (state is QuizStarted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      QuizTakingPage(start: state.start, quiz: quiz),
                ),
              );
            } else if (state is QuizWarning) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.amber.shade700,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            } else if (state is QuizError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          builder: (context, state) {
            final loading = state is QuizzesLoading;
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.quiz, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            'ابدأ الاختبار: $quizTitle',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: loading
                                ? null
                                : () => context.read<QuizzesBloc>().add(
                                    StartQuizEvent(quizId),
                                  ),
                            child: loading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('بدء الاختبار'),
                          ),
                          if (state is QuizError)
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                state.message,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
