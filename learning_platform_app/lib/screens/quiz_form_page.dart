import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/di/injection_container.dart';
import '../domain/entities/quiz.dart';
import '../presentation/bloc/quizzes/quizzes_bloc.dart';
import '../presentation/bloc/quizzes/quizzes_event.dart';
import '../presentation/bloc/quizzes/quizzes_state.dart';

class QuizFormPage extends StatefulWidget {
  final String lessonId;
  final Quiz? quiz;
  const QuizFormPage({super.key, required this.lessonId, required this.quiz});

  @override
  State<QuizFormPage> createState() => _QuizFormPageState();
}

class _QuizFormPageState extends State<QuizFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _title;
  late TextEditingController _description;
  late TextEditingController _passingScore;
  bool _isActive = true;
  late TextEditingController _maxAttempts;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.quiz?.title ?? '');
    _description = TextEditingController(text: widget.quiz?.description ?? '');
    _passingScore = TextEditingController(
      text: widget.quiz != null ? widget.quiz!.passingScore.toString() : '50',
    );
    _isActive = widget.quiz?.isActive ?? true;
    _maxAttempts = TextEditingController(
      text: widget.quiz != null ? widget.quiz!.maxAttempts.toString() : '3',
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _passingScore.dispose();
    _maxAttempts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuizzesBloc>(
      create: (_) => QuizzesBloc(sl()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.quiz == null ? 'Create Quiz' : 'Edit Quiz'),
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
                        controller: _title,
                        decoration: const InputDecoration(labelText: 'Title'),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Required' : null,
                      ),
                      TextFormField(
                        controller: _passingScore,
                        decoration: const InputDecoration(
                          labelText: 'Passing Score',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      SwitchListTile(
                        value: _isActive,
                        onChanged: (v) => setState(() => _isActive = v),
                        title: const Text('Active'),
                      ),
                      TextFormField(
                        controller: _maxAttempts,
                        decoration: const InputDecoration(
                          labelText: 'Max Attempts',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          if (!_formKey.currentState!.validate()) return;
                          final bloc = context.read<QuizzesBloc>();
                          final tl = 0;
                          final ps = int.tryParse(_passingScore.text) ?? 0;
                          final ma = int.tryParse(_maxAttempts.text) ?? 1;
                          if (widget.quiz == null) {
                            bloc.add(
                              CreateQuizEvent(
                                lessonId: widget.lessonId,
                                title: _title.text,
                                description: _description.text,
                                timeLimit: tl,
                                passingScore: ps,
                                isActive: _isActive,
                                maxAttempts: ma,
                              ),
                            );
                          } else {
                            bloc.add(
                              UpdateQuizEvent(
                                id: widget.quiz!.id,
                                lessonId: widget.lessonId,
                                title: _title.text,
                                description: _description.text,
                                timeLimit: tl,
                                passingScore: ps,
                                isActive: _isActive,
                                maxAttempts: ma,
                              ),
                            );
                          }
                        },
                        child: Text(widget.quiz == null ? 'Create' : 'Update'),
                      ),
                      if (loading)
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (state is QuizError)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            state.message,
                            style: const TextStyle(color: Colors.red),
                          ),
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
