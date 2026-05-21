import 'package:flutter/material.dart';
import '../domain/entities/start_quiz_response.dart';
import '../domain/entities/quiz.dart';
import '../domain/entities/question.dart';
import '../domain/entities/submit_answer_item.dart';
import 'quiz_result_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/di/injection_container.dart';
import '../presentation/bloc/quizzes/quizzes_bloc.dart';
import '../presentation/bloc/quizzes/quizzes_event.dart';
import '../presentation/bloc/quizzes/quizzes_state.dart';
import 'package:audioplayers/audioplayers.dart';

class QuizTakingPage extends StatefulWidget {
  final StartQuizResponse start;
  final Quiz quiz;
  const QuizTakingPage({super.key, required this.start, required this.quiz});

  @override
  State<QuizTakingPage> createState() => _QuizTakingPageState();
}

class _QuizTakingPageState extends State<QuizTakingPage> {
  late List<int?> selections;
  final _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    selections = List<int?>.filled(widget.start.questions.length, null);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuizzesBloc>(
      create: (_) => QuizzesBloc(sl()),
      child: Scaffold(
        appBar: AppBar(title: Text(widget.start.title)),
        body: BlocConsumer<QuizzesBloc, QuizzesState>(
          listener: (context, state) {
            if (state is QuizSubmitted) {
              final totalPoints = widget.start.questions.fold<int>(
                0,
                (sum, q) => sum + q.points,
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => QuizResultPage(
                    score: state.score,
                    totalPoints: totalPoints,
                    questions: widget.start.questions,
                    selections: selections,
                    quiz: widget.quiz,
                  ),
                ),
              );
            }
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
            final loading = state is QuizzesLoading;
            return AbsorbPointer(
              absorbing: loading,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemCount: widget.start.questions.length + 1,
                itemBuilder: (context, index) {
                  if (index == widget.start.questions.length) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            FilledButton(
                              onPressed: () {
                                final answers = <SubmitAnswerItem>[];
                                for (
                                  int i = 0;
                                  i < widget.start.questions.length;
                                  i++
                                ) {
                                  final sel = selections[i];
                                  if (sel == null) continue;
                                  answers.add(
                                    SubmitAnswerItem(
                                      questionId: widget.start.questions[i].id,
                                      selectedAnswerIndex: sel,
                                    ),
                                  );
                                }
                                context.read<QuizzesBloc>().add(
                                  SubmitQuizEvent(
                                    widget.start.attemptId,
                                    answers.map((e) => e.toJson()).toList(),
                                  ),
                                );
                              },
                              child: loading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('تسليم'),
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
                    );
                  }
                  final q = widget.start.questions[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${index + 1}. ${q.questionText}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          for (int i = 0; i < q.options.length; i++)
                            _buildOption(index, i, q.options[i]),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOption(int qIndex, int optIndex, QuestionOption option) {
    final audioUrl = option.audioUrl ?? '';
    final label = option.text;
    final showAudio = audioUrl.isNotEmpty && audioUrl.startsWith('http');
    return RadioListTile<int>(
      title: Row(
        children: [
          Expanded(child: Text(label)),
          if (showAudio)
            IconButton(
              tooltip: 'تشغيل المقطع',
              onPressed: () async {
                try {
                  await _player.stop();
                  await _player.play(UrlSource(audioUrl));
                } catch (_) {}
              },
              icon: const Icon(Icons.play_arrow),
            ),
        ],
      ),
      value: optIndex,
      groupValue: selections[qIndex],
      onChanged: (v) => setState(() => selections[qIndex] = v),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
