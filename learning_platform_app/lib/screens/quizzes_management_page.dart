import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/di/injection_container.dart';
import '../domain/entities/quiz.dart';
import '../presentation/bloc/quizzes/quizzes_bloc.dart';
import '../presentation/bloc/quizzes/quizzes_event.dart';
import '../presentation/bloc/quizzes/quizzes_state.dart';
import 'quiz_form_page.dart';
import 'questions_management_page.dart';

class QuizzesManagementPage extends StatelessWidget {
  final String lessonId;
  final String lessonTitle;
  const QuizzesManagementPage({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuizzesBloc>(
      create: (_) => QuizzesBloc(sl())..add(LoadQuizzesByLessonAdmin(lessonId)),
      child: Scaffold(
        appBar: AppBar(title: Text('Quizzes: $lessonTitle')),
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
            if (state is QuizOperationSuccess) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is QuizzesLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is QuizzesLoaded) {
              final quizzes = state.quizzes;

              if (quizzes.isEmpty) {
                return const Center(child: Text('لا توجد اختبارات مضافة'));
              }
              return ListView.builder(
                itemCount: quizzes.length,
                itemBuilder: (context, index) {
                  final Quiz q = quizzes[index];
                  return Card(
                    child: ListTile(
                      title: Text(q.title),
                      subtitle: Text(
                        'Active: ${q.isActive} • Pass: ${q.passingScore}',
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuestionsManagementPage(
                              quizId: q.id,
                              quizTitle: q.title,
                            ),
                          ),
                        );
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      QuizFormPage(lessonId: lessonId, quiz: q),
                                ),
                              ).then((_) {
                                if (context.mounted) {
                                  context.read<QuizzesBloc>().add(
                                    LoadQuizzesByLessonAdmin(lessonId),
                                  );
                                }
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.redAccent,
                            ),
                            onPressed: () {
                              context.read<QuizzesBloc>().add(
                                DeleteQuizEvent(q.id, lessonId),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        QuizFormPage(lessonId: lessonId, quiz: null),
                  ),
                ).then((_) {
                  if (context.mounted) {
                    context.read<QuizzesBloc>().add(
                      LoadQuizzesByLessonAdmin(lessonId),
                    );
                  }
                });
              },
              child: const Icon(Icons.add),
            );
          },
        ),
      ),
    );
  }
}
