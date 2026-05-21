import 'package:dio/dio.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/student_recipient.dart';

class NotificationsRemoteDataSource {
  final Dio dio;
  NotificationsRemoteDataSource(this.dio);

  Future<List<AppNotification>> getMyNotifications() async {
    final res = await dio.get('Notifications/my');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(AppNotification.fromJson).toList();
  }

  Future<void> createNotification({
    String? recipientId,
    required String title,
    required String message,
    String type = 'General',
  }) async {
    final body = {
      'recipientId': recipientId,
      'title': title,
      'message': message,
      'type': type,
    };
    await dio.post('Notifications', data: body);
  }

  Future<void> markAsRead(String id) async {
    await dio.post('Notifications/$id/read');
  }

  Future<List<StudentRecipient>> getStudents() async {
    final res = await dio.get('Notifications/students');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(StudentRecipient.fromJson).toList();
  }
}
