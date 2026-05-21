import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/video_embed_stub.dart'
    if (dart.library.html) '../widgets/video_embed_web.dart';
import '../presentation/bloc/lessons/lessons_bloc.dart';
import '../presentation/bloc/lessons/lessons_event.dart';
import '../presentation/bloc/lessons/lessons_state.dart';
import '../core/di/injection_container.dart';
import '../domain/entities/lesson_content.dart';
import 'available_quizzes_page.dart';
import '../widgets/islamic_background.dart';
import '../domain/repositories/lessons_repository.dart';

class StudentLessonPage extends StatelessWidget {
  final String lessonId;

  const StudentLessonPage({super.key, required this.lessonId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LessonsBloc>(
      create: (_) => LessonsBloc(sl())..add(LoadLessonDetail(lessonId)),
      child: Scaffold(
        appBar: AppBar(title: const Text('Lesson')),
        body: IslamicBackground(
          child: BlocConsumer<LessonsBloc, LessonsState>(
            listener: (context, state) {
              if (state is LessonOperationSuccess) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
                Navigator.pop(context, true);
              }
            },
            builder: (context, state) {
              if (state is LessonsLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is LessonDetailLoaded) {
                final lesson = state.lesson;
                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16.0),
                        children: [
                          Text(
                            lesson.title,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 900),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'محتوى الدرس',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.black12),
                                      borderRadius: BorderRadius.zero,
                                      color: const Color(0xFFF3F5F9),
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    child: Text(
                                      lesson.description,
                                      textAlign: TextAlign.start,
                                      style: const TextStyle(height: 1.6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(),
                          ...lesson.contents.map(
                            (c) => _buildContentItem(context, c),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: FilledButton.tonal(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AvailableQuizzesPage(
                                lessonId: lessonId,
                                lessonTitle: lesson.title,
                              ),
                            ),
                          );
                          if (result == true) {
                            Navigator.pop(context, true);
                          }
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: const Text('الانتقال إلى الاختبارات'),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              }
              if (state is LessonError) {
                return Center(child: Text(state.message));
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContentItem(BuildContext context, LessonContent content) {
    IconData icon;
    if (content.contentType == 'text') {
      icon = Icons.description;
    } else if (content.contentType == 'image') {
      icon = Icons.image;
    } else if (content.contentType == 'video') {
      icon = Icons.videocam;
    } else {
      icon = Icons.audiotrack;
    }
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(child: Icon(icon)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    content.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (content.contentType == 'text')
              Text(content.content)
            else if (content.contentType == 'image')
              Image.network(
                content.content,
                errorBuilder: (c, e, s) => const Text('Image Error'),
              )
            else if (content.contentType == 'video')
              _buildVideo(content.content)
            else
              Text('[Audio: ${content.content}]'),
          ],
        ),
      ),
    );
  }

  Widget _buildVideo(String url) {
    final id = _extractYouTubeId(url);
    if (id != null) return buildYouTubeEmbed(id);
    if (_looksLikeMedia(url)) return buildDirectVideoEmbed(url);
    return SelectableText(url);
  }

  String? _extractYouTubeId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.host.contains('youtube.com')) {
      return uri.queryParameters['v'];
    }
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.last : null;
    }
    return null;
  }

  bool _looksLikeMedia(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.ogg');
  }
}
