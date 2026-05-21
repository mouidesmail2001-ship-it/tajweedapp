import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/bloc/units/units_bloc.dart';
import '../presentation/bloc/units/units_event.dart';
import '../presentation/bloc/units/units_state.dart';
import '../core/di/injection_container.dart';
import '../domain/repositories/units_repository.dart';
import 'student_unit_lessons_page.dart';
import '../widgets/islamic_background.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UnitsBloc>(
      create: (_) => UnitsBloc(sl<UnitsRepository>())..add(LoadUnits()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التعلّم'),
          actions: [
            IconButton(
              icon: const Icon(Icons.insights),
              tooltip: 'التقدم',
              onPressed: () => Navigator.pushNamed(context, '/progress'),
            ),
            IconButton(
              icon: const Icon(Icons.workspace_premium),
              tooltip: 'الشهادات',
              onPressed: () => Navigator.pushNamed(context, '/certificates'),
            ),
            IconButton(
              icon: const Icon(Icons.notifications),
              tooltip: 'الإشعارات',
              onPressed: () => Navigator.pushNamed(context, '/notifications'),
            ),
          ],
        ),
        body: IslamicBackground(
          child: BlocConsumer<UnitsBloc, UnitsState>(
            listener: (context, state) {
              if (state is UnitsError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is UnitsLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is UnitsLoaded) {
                final units = state.units.where((u) => u.isActive).toList();
                if (units.isEmpty) {
                  return const Center(child: Text('No active units found.'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16.0),
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemCount: units.length,
                  itemBuilder: (context, index) {
                    final unit = units[index];
                    final isLocked = !unit.isAccessible;

                    return Card(
                      color: isLocked ? Colors.grey.shade50 : null,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isLocked ? Colors.grey.shade200 : null,
                          child: Icon(
                            isLocked ? Icons.lock_outline : Icons.menu_book,
                            color: isLocked ? Colors.grey : null,
                          ),
                        ),
                        title: Text(
                          unit.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: isLocked ? Colors.grey : null,
                              ),
                        ),
                        subtitle: Text(
                          isLocked ? 'أكمل الوحدة السابقة للفتح' : unit.description,
                          style: TextStyle(color: isLocked ? Colors.grey : null),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: isLocked ? Colors.grey.shade300 : null,
                        ),
                        onTap: isLocked
                            ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('يجب إكمال الوحدة السابقة أولاً'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => StudentUnitLessonsPage(
                                      unitId: unit.id,
                                      unitTitle: unit.title,
                                    ),
                                  ),
                                );
                              },
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
