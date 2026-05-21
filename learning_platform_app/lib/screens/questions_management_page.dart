import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/di/injection_container.dart';
import '../domain/entities/question.dart';
import '../presentation/bloc/quizzes/quizzes_bloc.dart';
import '../presentation/bloc/quizzes/quizzes_event.dart';
import '../presentation/bloc/quizzes/quizzes_state.dart';
import 'question_form_page.dart';

class QuestionsManagementPage extends StatelessWidget {
  final String quizId;
  final String quizTitle;
  const QuestionsManagementPage({
    super.key,
    required this.quizId,
    required this.quizTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuizzesBloc>(
      create: (_) => QuizzesBloc(sl())..add(LoadQuestionsAdmin(quizId)),
      child: Scaffold(
        appBar: AppBar(title: Text('Questions: $quizTitle')),
        body: BlocBuilder<QuizzesBloc, QuizzesState>(
          builder: (context, state) {
            if (state is QuizzesLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is QuestionsLoaded) {
              final qs = state.questions;
              if (qs.isEmpty) {
                return const Center(child: Text('No questions found.'));
              }
              return ListView.builder(
                itemCount: qs.length,
                itemBuilder: (context, index) {
                  final Question q = qs[index];
                  return Card(
                    child: ListTile(
                      title: Text(q.questionText),
                      subtitle: Text('Points: ${q.points}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => QuestionFormPage(
                                    quizId: quizId,
                                    question: q,
                                  ),
                                ),
                              ).then((_) {
                                if (context.mounted) {
                                  context.read<QuizzesBloc>().add(
                                    LoadQuestionsAdmin(quizId),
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
                                DeleteQuestionEvent(q.id, quizId),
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
            if (state is QuizError) {
              return Center(child: Text(state.message));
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
                        QuestionFormPage(quizId: quizId, question: null),
                  ),
                ).then((_) {
                  if (context.mounted) {
                    context.read<QuizzesBloc>().add(LoadQuestionsAdmin(quizId));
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
