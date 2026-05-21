abstract class NotificationsEvent {}
class LoadMyNotifications extends NotificationsEvent {}
class MarkNotificationRead extends NotificationsEvent {
  final String id;
  MarkNotificationRead(this.id);
}
class CreateNotificationEvent extends NotificationsEvent {
  final String? recipientId;
  final String title;
  final String message;
  final String type;
  CreateNotificationEvent({this.recipientId, required this.title, required this.message, this.type = 'General'});
}

