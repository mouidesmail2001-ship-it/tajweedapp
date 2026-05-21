import '../entities/app_notification.dart';
import '../entities/student_recipient.dart';

abstract class NotificationsRepository {
  Future<List<AppNotification>> getMyNotifications();
  Future<void> createNotification({
    String? recipientId,
    required String title,
    required String message,
    String type = 'General',
  });
  Future<void> markAsRead(String id);
  Future<List<StudentRecipient>> getStudents();
}
