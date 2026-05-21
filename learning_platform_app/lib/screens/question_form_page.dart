import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/di/injection_container.dart';
import '../domain/entities/question.dart';
import '../presentation/bloc/quizzes/quizzes_bloc.dart';
import '../presentation/bloc/quizzes/quizzes_event.dart';
import '../presentation/bloc/quizzes/quizzes_state.dart';
import '../widgets/audio_recorder_widget.dart';

class QuestionFormPage extends StatefulWidget {
  final String quizId;
  final Question? question;
  const QuestionFormPage({
    super.key,
    required this.quizId,
    required this.question,
  });

  @override
  State<QuestionFormPage> createState() => _QuestionFormPageState();
}

class _QuestionFormPageState extends State<QuestionFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _questionText;
  late List<TextEditingController> _optionTexts;
  late List<TextEditingController> _optionAudios;
  late TextEditingController _correctIndex;
  late TextEditingController _points;

  @override
  void initState() {
    super.initState();
    _questionText = TextEditingController(
      text: widget.question?.questionText ?? '',
    );

    final initOptions =
        widget.question?.options ??
        [
          QuestionOption(text: ''),
          QuestionOption(text: ''),
          QuestionOption(text: ''),
          QuestionOption(text: ''),
        ];

    _optionTexts = initOptions
        .map((e) => TextEditingController(text: e.text))
        .toList();
    _optionAudios = initOptions
        .map((e) => TextEditingController(text: e.audioUrl ?? ''))
        .toList();

    _correctIndex = TextEditingController(
      text: (widget.question?.correctAnswerIndex ?? 0).toString(),
    );
    _points = TextEditingController(
      text: (widget.question?.points ?? 1).toString(),
    );
  }

  @override
  void dispose() {
    _questionText.dispose();
    for (var c in _optionTexts) {
      c.dispose();
    }
    for (var c in _optionAudios) {
      c.dispose();
    }
    _correctIndex.dispose();
    _points.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuizzesBloc>(
      create: (_) => QuizzesBloc(sl()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.question == null ? 'إنشاء سؤال' : 'تعديل سؤال'),
        ),
        body: BlocConsumer<QuizzesBloc, QuizzesState>(
          listener: (context, state) {
            if (state is QuizOperationSuccess) {
              Navigator.pop(context);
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
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      TextFormField(
                        controller: _questionText,
                        decoration: const InputDecoration(
                          labelText: 'نص السؤال',
                          hintText:
                              'مثال: اختر القراءة الصحيحة للكلمة المسموعة',
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'مطلوب' : null,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'خيارات الإجابة:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      for (int i = 0; i < _optionTexts.length; i++)
                        Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _optionTexts[i],
                                  decoration: InputDecoration(
                                    labelText: 'نص الخيار ${i + 1}',
                                    prefixIcon: const Icon(Icons.text_fields),
                                  ),
                                  validator: (v) =>
                                      (v == null || v.isEmpty) ? 'مطلوب' : null,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _optionAudios[i],
                                        decoration: InputDecoration(
                                          labelText:
                                              'رابط الصوت للخيار ${i + 1} (اختياري)',
                                          hintText: 'https://...',
                                          prefixIcon: const Icon(
                                            Icons.audiotrack,
                                          ),
                                        ),
                                      ),
                                    ),
                                    AudioRecorderWidget(
                                      initialUrl: _optionAudios[i].text,
                                      onUploadComplete: (url) {
                                        setState(() {
                                          _optionAudios[i].text = url;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _correctIndex,
                        decoration: const InputDecoration(
                          labelText: 'رقم الإجابة الصحيحة (يبدأ من 0)',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      TextFormField(
                        controller: _points,
                        decoration: const InputDecoration(labelText: 'النقاط'),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) return;
                          final bloc = context.read<QuizzesBloc>();

                          final List<QuestionOption> options = [];
                          for (int i = 0; i < _optionTexts.length; i++) {
                            options.add(
                              QuestionOption(
                                text: _optionTexts[i].text,
                                audioUrl: _optionAudios[i].text.isEmpty
                                    ? null
                                    : _optionAudios[i].text,
                              ),
                            );
                          }

                          final correct = int.tryParse(_correctIndex.text) ?? 0;
                          final points = int.tryParse(_points.text) ?? 1;

                          if (widget.question == null) {
                            bloc.add(
                              CreateQuestionEvent(
                                quizId: widget.quizId,
                                questionText: _questionText.text,
                                options: options,
                                correctAnswerIndex: correct,
                                points: points,
                              ),
                            );
                          } else {
                            bloc.add(
                              UpdateQuestionEvent(
                                id: widget.question!.id,
                                quizId: widget.quizId,
                                questionText: _questionText.text,
                                options: options,
                                correctAnswerIndex: correct,
                                points: points,
                              ),
                            );
                          }
                        },
                        child: Text(
                          widget.question == null ? 'إنشاء' : 'تعديل',
                        ),
                      ),
                      if (loading)
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                    ],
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
