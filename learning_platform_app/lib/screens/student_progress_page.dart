import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/bloc/analytics/analytics_bloc.dart';
import '../presentation/bloc/analytics/analytics_event.dart';
import '../presentation/bloc/analytics/analytics_state.dart';
import '../widgets/islamic_background.dart';

class StudentProgressPage extends StatelessWidget {
  const StudentProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<AnalyticsBloc>().add(LoadMyProgress());
    return Scaffold(
      appBar: AppBar(title: const Text('تقدم الطالب')),
      body: IslamicBackground(
        child: BlocBuilder<AnalyticsBloc, AnalyticsState>(
          builder: (context, state) {
            if (state is AnalyticsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is AnalyticsError) {
              return Center(child: Text(state.message));
            } else if (state is MyProgressLoaded) {
              if (state.list.isEmpty) {
                return const Center(child: Text('لا يوجد تقدم مسجل'));
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemCount: state.list.length,
                itemBuilder: (context, index) {
                  final sp = state.list[index];
                  final pct = sp.progressPercentage.toDouble();
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'وحدة: ${sp.unitTitle}',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              Text('${pct.toStringAsFixed(0)}%'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: pct / 100,
                            minHeight: 8,
                          ),
                          const SizedBox(height: 8),
                          Text('الدروس المكتملة: ${sp.completedLessonsCount}/${sp.totalLessonsCount}'),
                          Text('الحالة: ${sp.status}'),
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
