import 'package:flutter/material.dart';
import '../domain/entities/question.dart';
import '../domain/entities/quiz.dart';
import '../core/di/injection_container.dart';
import '../domain/repositories/lessons_repository.dart';
import 'student_lesson_page.dart';

class QuizResultPage extends StatelessWidget {
  final int score;
  final int totalPoints;
  final List<Question> questions;
  final List<int?> selections;
  final Quiz quiz;
  const QuizResultPage({
    super.key,
    required this.score,
    required this.totalPoints,
    required this.questions,
    required this.selections,
    required this.quiz,
  });

  @override
  Widget build(BuildContext context) {
    final percent = totalPoints == 0
        ? 0
        : ((score / totalPoints) * 100).round();
    return Scaffold(
      appBar: AppBar(title: const Text('نتيجة الاختبار')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.emoji_events, size: 40),
                            const SizedBox(width: 12),
                            Text(
                              'نتيجتك: $percent%',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'المجموع: $score من $totalPoints',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'الإجابات الصحيحة بعد الانتهاء',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: questions.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final q = questions[index];
                            final selected = selections.length > index
                                ? selections[index]
                                : null;
                            final isCorrect = selected != null &&
                                selected == q.correctAnswerIndex;
                            final selectedOption = (selected != null &&
                                    selected >= 0 &&
                                    selected < q.options.length)
                                ? q.options[selected]
                                : null;
                            final correctOption =
                                (q.correctAnswerIndex >= 0 &&
                                        q.correctAnswerIndex <
                                            q.options.length)
                                    ? q.options[q.correctAnswerIndex]
                                    : null;
                            
                            return Container(
                              decoration: BoxDecoration(
                                border:
                                    Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${index + 1}. ${q.questionText}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          isCorrect
                                              ? Icons.check_circle
                                              : Icons.cancel,
                                          color: isCorrect
                                              ? Colors.green
                                              : Colors.red,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          isCorrect
                                              ? 'إجابة صحيحة'
                                              : 'إجابة خاطئة',
                                          style: TextStyle(
                                            color: isCorrect
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text('إجابتك: ${selectedOption?.text ?? 'لم تجب'}'),
                                    const SizedBox(height: 4),
                                    Text('الإجابة الصحيحة: ${correctOption?.text ?? ''}'),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (percent >= quiz.passingScore)
                              FilledButton.tonal(
                                onPressed: () async {
                                  final repo = sl<LessonsRepository>();
                                  final current =
                                      await repo.getStudentLessonById(
                                    quiz.lessonId,
                                  );
                                  final lessons = await repo
                                      .getPublishedLessonsByUnit(
                                          current.unitId);
                                  lessons.sort((a, b) =>
                                      a.order.compareTo(b.order));
                                  final idx = lessons.indexWhere(
                                    (l) => l.id == current.id,
                                  );
                                  if (idx >= 0 &&
                                      idx + 1 < lessons.length) {
                                    final next = lessons[idx + 1];
                                    if (context.mounted) {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => StudentLessonPage(
                                              lessonId: next.id),
                                        ),
                                      );
                                    }
                                  } else {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('لا يوجد درس تالٍ'),
                                        ),
                                      );
                                    }
                                  }
                                },
                                child: const Text('الدرس التالي'),
                              ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('رجوع'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  
}
}
