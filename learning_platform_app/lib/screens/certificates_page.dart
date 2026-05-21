import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../presentation/bloc/certificates/certificates_bloc.dart';
import '../presentation/bloc/certificates/certificates_event.dart';
import '../presentation/bloc/certificates/certificates_state.dart';

class CertificatesPage extends StatelessWidget {
  const CertificatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<CertificatesBloc>().add(LoadMyCertificates());
    return Scaffold(
      appBar: AppBar(title: const Text('شهاداتي')),
      body: BlocBuilder<CertificatesBloc, CertificatesState>(
        builder: (context, state) {
          if (state is CertificatesLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CertificatesError) {
            return Center(child: Text(state.message));
          } else if (state is MyCertificatesLoaded) {
            if (state.list.isEmpty) {
              return const Center(child: Text('لا توجد شهادات حالياً'));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemCount: state.list.length,
              itemBuilder: (context, index) {
                final c = state.list[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.workspace_premium),
                    ),
                    title: Text(c.title),
                    subtitle: Text('تاريخ الإصدار: ${c.issuedAt}'),
                    trailing: c.downloadUrl != null
                        ? IconButton(
                            icon: const Icon(Icons.file_download),
                            onPressed: () {},
                          )
                        : null,
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
