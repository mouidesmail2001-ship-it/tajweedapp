import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/notifications_repository.dart';
import 'notifications_event.dart';
import 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsRepository repo;
  NotificationsBloc(this.repo) : super(NotificationsInitial()) {
    on<LoadMyNotifications>(_onLoad);
    on<MarkNotificationRead>(_onMarkRead);
    on<CreateNotificationEvent>(_onCreate);
  }

  Future<void> _onLoad(LoadMyNotifications event, Emitter<NotificationsState> emit) async {
    emit(NotificationsLoading());
    try {
      final list = await repo.getMyNotifications();
      emit(MyNotificationsLoaded(list));
    } catch (e) {
      emit(NotificationsError(e.toString()));
    }
  }

  Future<void> _onMarkRead(MarkNotificationRead event, Emitter<NotificationsState> emit) async {
    try {
      await repo.markAsRead(event.id);
      emit(NotificationOperationSuccess('تم التعليم كمقروء'));
      final list = await repo.getMyNotifications();
      emit(MyNotificationsLoaded(list));
    } catch (e) {
      emit(NotificationsError(e.toString()));
    }
  }

  Future<void> _onCreate(CreateNotificationEvent event, Emitter<NotificationsState> emit) async {
    try {
      await repo.createNotification(
        recipientId: event.recipientId,
        title: event.title,
        message: event.message,
        type: event.type,
      );
      emit(NotificationOperationSuccess('تم إنشاء الإشعار'));
    } catch (e) {
      emit(NotificationsError(e.toString()));
    }
  }
}
