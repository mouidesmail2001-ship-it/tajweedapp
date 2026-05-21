import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/bloc/units/units_bloc.dart';
import '../presentation/bloc/units/units_event.dart';
import '../presentation/bloc/units/units_state.dart';
import '../domain/repositories/units_repository.dart';
import '../core/di/injection_container.dart';
import '../domain/entities/unit.dart';
import 'lessons_management_page.dart';

class UnitsManagementPage extends StatelessWidget {
  const UnitsManagementPage({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider<UnitsBloc>(
      create: (_) => UnitsBloc(sl<UnitsRepository>())..add(LoadUnits()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Units')),
        body: BlocBuilder<UnitsBloc, UnitsState>(
          builder: (context, state) {
            if (state is UnitsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is UnitsLoaded) {
              final units = state.units;
              return ListView.builder(
                itemCount: units.length,
                itemBuilder: (context, index) {
                  final unit = units[index];
                  return Card(
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LessonsManagementPage(
                              unitId: unit.id,
                              unitTitle: unit.title,
                            ),
                          ),
                        );
                      },
                      title: Text('${unit.order}. ${unit.title}'),
                      subtitle: Text(unit.description),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              _showUnitDialog(context, unit: unit);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              context.read<UnitsBloc>().add(
                                DeleteUnitEvent(unit.id),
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
            if (state is UnitsError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox.shrink();
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            _showUnitDialog(context);
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  void _showUnitDialog(BuildContext context, {Unit? unit}) {
    final titleController = TextEditingController(text: unit?.title ?? '');
    final descriptionController = TextEditingController(
      text: unit?.description ?? '',
    );
    final orderController = TextEditingController(
      text: unit?.order.toString() ?? '',
    );
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(unit == null ? 'Create Unit' : 'Update Unit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextField(
                controller: orderController,
                decoration: const InputDecoration(labelText: 'Order'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text.trim();
                final description = descriptionController.text.trim();
                final order = int.tryParse(orderController.text.trim()) ?? 0;
                if (unit == null) {
                  context.read<UnitsBloc>().add(
                    CreateUnitEvent(title, description, order),
                  );
                } else {
                  context.read<UnitsBloc>().add(
                    UpdateUnitEvent(unit.id, title, description, order),
                  );
                }
                Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
