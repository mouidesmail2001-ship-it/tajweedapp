import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/bloc/lessons/lessons_bloc.dart';
import '../presentation/bloc/lessons/lessons_event.dart';
import '../presentation/bloc/lessons/lessons_state.dart';
import '../core/di/injection_container.dart';
import 'student_lesson_page.dart';

class StudentUnitLessonsPage extends StatelessWidget {
  final String unitId;
  final String unitTitle;

  const StudentUnitLessonsPage({
    super.key,
    required this.unitId,
    required this.unitTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LessonsBloc>(
      create: (_) =>
          LessonsBloc(sl())..add(LoadLessonsByUnit(unitId, isAdmin: false)),
      child: Scaffold(
        appBar: AppBar(title: Text(unitTitle)),
        body: BlocBuilder<LessonsBloc, LessonsState>(
          builder: (context, state) {
            if (state is LessonsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is LessonsLoaded) {
              final lessons = state.lessons;
              if (lessons.isEmpty) {
                return const Center(child: Text('No lessons available.'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemCount: lessons.length,
                itemBuilder: (context, index) {
                  final lesson = lessons[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text('${lesson.order}')),
                      title: Text(
                        lesson.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () async {
                        final refresh = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                StudentLessonPage(lessonId: lesson.id),
                          ),
                        );
                        if (refresh == true) {
                          // Reload accessible lessons after completion
                          // ignore: use_build_context_synchronously
                          context.read<LessonsBloc>().add(
                            LoadLessonsByUnit(unitId, isAdmin: false),
                          );
                        }
                      },
                    ),
                  );
                },
              );
            }
            if (state is LessonError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
