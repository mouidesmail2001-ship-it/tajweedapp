import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/bloc/lessons/lessons_bloc.dart';
import '../presentation/bloc/lessons/lessons_event.dart';
import '../presentation/bloc/lessons/lessons_state.dart';
import '../core/di/injection_container.dart';
import 'lesson_form_page.dart';
import 'quizzes_management_page.dart';

class LessonsManagementPage extends StatelessWidget {
  final String unitId;
  final String unitTitle;

  const LessonsManagementPage({
    super.key,
    required this.unitId,
    required this.unitTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LessonsBloc>(
      create: (_) =>
          LessonsBloc(sl())..add(LoadLessonsByUnit(unitId, isAdmin: true)),
      child: Scaffold(
        appBar: AppBar(title: Text('Lessons: $unitTitle')),
        body: BlocConsumer<LessonsBloc, LessonsState>(
          listener: (context, state) {
            if (state is LessonError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
            if (state is LessonOperationSuccess) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is LessonsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is LessonsLoaded) {
              final lessons = state.lessons;
              if (lessons.isEmpty) {
                return const Center(child: Text('No lessons found.'));
              }
              final maxOrder = lessons
                  .map((e) => e.order)
                  .fold<int>(0, (p, c) => c > p ? c : p);
              return ListView.builder(
                itemCount: lessons.length,
                itemBuilder: (context, index) {
                  final lesson = lessons[index];
                  final isLast = lesson.order >= maxOrder;
                  return Card(
                    child: ListTile(
                      title: Text('${lesson.order}. ${lesson.title}'),
                      subtitle: Text(
                        lesson.isPublished ? 'Published' : 'Draft',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.quiz),
                            tooltip: 'الاختبارات الكتابية',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => QuizzesManagementPage(
                                    lessonId: lesson.id,
                                    lessonTitle: lesson.title,
                                  ),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: Icon(
                              lesson.isPublished
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: lesson.isPublished
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                            onPressed: () {
                              context.read<LessonsBloc>().add(
                                TogglePublishEvent(lesson.id, unitId),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LessonFormPage(
                                    unitId: unitId,
                                    lessonId: lesson.id,
                                  ),
                                ),
                              ).then((_) {
                                if (context.mounted) {
                                  context.read<LessonsBloc>().add(
                                    LoadLessonsByUnit(unitId, isAdmin: true),
                                  );
                                }
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              context.read<LessonsBloc>().add(
                                DeleteLessonEvent(lesson.id, unitId),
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
                    builder: (_) => LessonFormPage(unitId: unitId),
                  ),
                ).then((_) {
                  if (context.mounted) {
                    context.read<LessonsBloc>().add(
                      LoadLessonsByUnit(unitId, isAdmin: true),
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
