import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/bloc/lessons/lessons_bloc.dart';
import '../presentation/bloc/lessons/lessons_event.dart';
import '../presentation/bloc/lessons/lessons_state.dart';
import '../core/di/injection_container.dart';
import '../domain/entities/create_lesson_dto.dart';

class LessonFormPage extends StatefulWidget {
  final String unitId;
  final String? lessonId;

  const LessonFormPage({super.key, required this.unitId, this.lessonId});

  @override
  State<LessonFormPage> createState() => _LessonFormPageState();
}

class _LessonFormPageState extends State<LessonFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _orderController = TextEditingController();
  bool _isPublished = false;
  List<LessonContentDto> _contents = [];

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LessonsBloc>(
      create: (_) {
        final bloc = LessonsBloc(sl());
        if (widget.lessonId != null) {
          bloc.add(LoadLessonDetail(widget.lessonId!, isAdmin: true));
        }
        return bloc;
      },
      child: BlocConsumer<LessonsBloc, LessonsState>(
        listener: (context, state) {
          if (state is LessonOperationSuccess) {
            Navigator.pop(context);
          }
          if (state is LessonDetailLoaded) {
            final l = state.lesson;
            _titleController.text = l.title;
            _descController.text = l.description;
            _orderController.text = l.order.toString();
            _isPublished = l.isPublished;
            _contents = l.contents
                .map(
                  (c) => LessonContentDto(
                    title: c.title,
                    contentType: c.contentType,
                    content: c.content,
                    order: c.order,
                  ),
                )
                .toList();
            setState(() {});
          }
        },
        builder: (context, state) {
          if (state is LessonsLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(
                widget.lessonId == null ? 'New Lesson' : 'Edit Lesson',
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    TextFormField(
                      controller: _descController,
                      minLines: 12,
                      maxLines: 24,
                      textAlign: TextAlign.start,
                      decoration: const InputDecoration(
                        labelText: 'محتوى الدرس',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                        contentPadding: EdgeInsets.all(12),
                        hintText: 'اكتب محتوى الدرس بأسطر مرتبة هنا',
                        filled: true,
                        fillColor: Color(0xFFF3F5F9),
                      ),
                    ),
                    TextFormField(
                      controller: _orderController,
                      decoration: const InputDecoration(labelText: 'Order'),
                      keyboardType: TextInputType.number,
                    ),
                    SwitchListTile(
                      title: const Text('Published'),
                      value: _isPublished,
                      onChanged: (v) => setState(() => _isPublished = v),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Contents',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ..._contents.asMap().entries.map((entry) {
                      final index = entry.key;
                      final c = entry.value;
                      return Card(
                        child: ListTile(
                          title: Text(
                            '${c.order}. ${c.title} (${c.contentType})',
                          ),
                          subtitle: Text(
                            c.content,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              setState(() {
                                _contents.removeAt(index);
                              });
                            },
                          ),
                        ),
                      );
                    }),
                    ElevatedButton(
                      onPressed: _addContentDialog,
                      child: const Text('Add Content'),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final dto = CreateLessonDto(
                            title: _titleController.text,
                            description: _descController.text,
                            order: int.tryParse(_orderController.text) ?? 0,
                            isPublished: _isPublished,
                            unitId: widget.unitId,
                            contents: _contents,
                          );

                          if (widget.lessonId == null) {
                            context.read<LessonsBloc>().add(
                              CreateLessonEvent(dto),
                            );
                          } else {
                            context.read<LessonsBloc>().add(
                              UpdateLessonEvent(widget.lessonId!, dto),
                            );
                          }
                        }
                      },
                      child: Text(
                        widget.lessonId == null ? 'Create' : 'Update',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _addContentDialog() {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Add Content'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  TextField(
                    controller: contentCtrl,
                    minLines: 1,
                    maxLines: 1,
                    decoration: const InputDecoration(
                      labelText: 'رابط الفيديو',
                      hintText: 'مثال: https://youtu.be/XXXX أو https://.../video.mp4',
                      border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                      contentPadding: EdgeInsets.all(12),
                      filled: true,
                      fillColor: Color(0xFFF3F5F9),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _contents.add(
                      LessonContentDto(
                        title: titleCtrl.text,
                        contentType: 'video',
                        content: contentCtrl.text,
                        order: _contents.length + 1,
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );
  }
}
