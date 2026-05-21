import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/bloc/notifications/notifications_bloc.dart';
import '../presentation/bloc/notifications/notifications_event.dart';
import '../presentation/bloc/notifications/notifications_state.dart';
import '../widgets/islamic_background.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<NotificationsBloc>().add(LoadMyNotifications());
    return Scaffold(
      appBar: AppBar(title: const Text('إشعاراتي')),
      body: IslamicBackground(
        child: BlocConsumer<NotificationsBloc, NotificationsState>(
          listener: (context, state) {
            if (state is NotificationOperationSuccess) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            } else if (state is MyNotificationsLoaded) {
              final warnings = state.list
                  .where((n) => n.type == 'Warning' && !n.isRead)
                  .toList();
              if (warnings.isNotEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(warnings.first.message),
                    backgroundColor: Colors.orangeAccent,
                  ),
                );
              }
            }
          },
          builder: (context, state) {
            if (state is NotificationsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is NotificationsError) {
              return Center(child: Text(state.message));
            } else if (state is MyNotificationsLoaded) {
              if (state.list.isEmpty) {
                return const Center(child: Text('لا توجد إشعارات'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemCount: state.list.length,
                itemBuilder: (context, index) {
                  final n = state.list[index];
                  final type = n.type;
                  Color tone;
                  IconData icon;
                  if (type == 'Warning') {
                    tone = Colors.orange;
                    icon = Icons.warning_amber;
                  } else if (type == 'Success') {
                    tone = Colors.green;
                    icon = Icons.check_circle;
                  } else {
                    tone = Colors.blue;
                    icon = Icons.info;
                  }
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: tone.withValues(alpha: 0.15),
                        foregroundColor: tone,
                        child: Icon(icon),
                      ),
                      title: Text(n.title),
                      subtitle: Text(n.message),
                      trailing: n.isRead
                          ? Icon(Icons.mark_email_read, color: tone)
                          : Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Icon(
                                  Icons.fiber_manual_record,
                                  color: Colors.red,
                                  size: 10,
                                ),
                                IconButton(
                                  icon: const Icon(Icons.mark_email_unread),
                                  onPressed: () {
                                    context.read<NotificationsBloc>().add(
                                      MarkNotificationRead(n.id),
                                    );
                                  },
                                ),
                              ],
                            ),
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
