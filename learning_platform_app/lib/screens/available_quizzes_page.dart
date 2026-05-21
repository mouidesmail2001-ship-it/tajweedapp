import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/di/injection_container.dart';
import '../presentation/bloc/quizzes/quizzes_bloc.dart';
import '../presentation/bloc/quizzes/quizzes_event.dart';
import '../presentation/bloc/quizzes/quizzes_state.dart';
import '../domain/entities/quiz.dart';
import 'quiz_start_page.dart';

class AvailableQuizzesPage extends StatelessWidget {
  final String lessonId;
  final String lessonTitle;
  const AvailableQuizzesPage({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuizzesBloc>(
      create: (_) =>
          QuizzesBloc(sl())..add(LoadAvailableQuizzesEvent(lessonId)),
      child: Scaffold(
        appBar: AppBar(title: Text('الاختبارات المتاحة: $lessonTitle')),
        body: BlocConsumer<QuizzesBloc, QuizzesState>(
          listener: (context, state) {
            if (state is QuizError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is QuizzesLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is QuizzesLoaded) {
              final list = state.quizzes;
              if (list.isEmpty) {
                return const Center(child: Text('لا توجد اختبارات متاحة'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final Quiz q = list[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const CircleAvatar(child: Icon(Icons.quiz)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  q.title,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    Chip(
                                      label: Text('النجاح: ${q.passingScore}'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          FilledButton(
                            onPressed: () async {
                              final done = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => QuizStartPage(
                                    quizId: q.id,
                                    quizTitle: q.title,
                                    quiz: q,
                                  ),
                                ),
                              );
                              if (done == true) {
                                Navigator.pop(context, true);
                              }
                            },
                            child: const Text('بدء'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
            if (state is QuizError) {
              return const SizedBox.shrink();
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
