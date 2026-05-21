import '../../../domain/entities/app_notification.dart';

abstract class NotificationsState {}
class NotificationsInitial extends NotificationsState {}
class NotificationsLoading extends NotificationsState {}
class NotificationsError extends NotificationsState {
  final String message;
  NotificationsError(this.message);
}
class MyNotificationsLoaded extends NotificationsState {
  final List<AppNotification> list;
  MyNotificationsLoaded(this.list);
}
class NotificationOperationSuccess extends NotificationsState {
  final String message;
  NotificationOperationSuccess(this.message);
}

