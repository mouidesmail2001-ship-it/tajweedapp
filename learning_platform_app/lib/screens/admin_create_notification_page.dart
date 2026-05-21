import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/bloc/notifications/notifications_bloc.dart';
import '../presentation/bloc/notifications/notifications_event.dart';
import '../presentation/bloc/notifications/notifications_state.dart';
import '../core/di/injection_container.dart';
import '../domain/repositories/notifications_repository.dart';
import '../domain/entities/student_recipient.dart';

class AdminCreateNotificationPage extends StatefulWidget {
  const AdminCreateNotificationPage({super.key});
  @override
  State<AdminCreateNotificationPage> createState() => _AdminCreateNotificationPageState();
}

class _AdminCreateNotificationPageState extends State<AdminCreateNotificationPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  String _type = 'Warning';
  List<StudentRecipient> _students = [];
  String? _selectedStudentId; // null => عام

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    try {
      final repo = sl<NotificationsRepository>();
      final list = await repo.getStudents();
      setState(() {
        _students = list;
      });
    } catch (e) {
      // يمكن لاحقاً عرض خطأ لطيف
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء إشعار')),
      body: BlocListener<NotificationsBloc, NotificationsState>(
        listener: (context, state) {
          if (state is NotificationOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            Navigator.pop(context);
          } else if (state is NotificationsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.redAccent),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String?>(
                  initialValue: _selectedStudentId,
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('عام (يظهر لكل الطلاب)'),
                    ),
                    ..._students.map((s) => DropdownMenuItem<String?>(
                          value: s.id,
                          child: Text(s.name.isEmpty ? s.id : s.name),
                        )),
                  ],
                  onChanged: (v) => setState(() => _selectedStudentId = v),
                  decoration: const InputDecoration(
                    labelText: 'اختر الطالب (اختياري)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'العنوان',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'العنوان مطلوب' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    labelText: 'الرسالة',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'الرسالة مطلوبة' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  items: const [
                    DropdownMenuItem(value: 'Warning', child: Text('تحذير')),
                    DropdownMenuItem(value: 'General', child: Text('عام')),
                  ],
                  onChanged: (v) => setState(() => _type = v ?? 'Warning'),
                  decoration: const InputDecoration(
                    labelText: 'النوع',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState?.validate() == true) {
                        context.read<NotificationsBloc>().add(
                              CreateNotificationEvent(
                                recipientId: _selectedStudentId,
                                title: _titleController.text.trim(),
                                message: _messageController.text.trim(),
                                type: _type,
                              ),
                            );
                      }
                    },
                    child: const Text('إنشاء'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
