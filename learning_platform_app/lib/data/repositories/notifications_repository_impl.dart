import '../../domain/entities/app_notification.dart';
import '../../domain/entities/student_recipient.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_data_source.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource remote;
  NotificationsRepositoryImpl(this.remote);

  @override
  Future<void> createNotification({
    String? recipientId,
    required String title,
    required String message,
    String type = 'General',
  }) => remote.createNotification(
        recipientId: recipientId,
        title: title,
        message: message,
        type: type,
      );

  @override
  Future<List<AppNotification>> getMyNotifications() => remote.getMyNotifications();

  @override
  Future<void> markAsRead(String id) => remote.markAsRead(id);

  @override
  Future<List<StudentRecipient>> getStudents() => remote.getStudents();
}
