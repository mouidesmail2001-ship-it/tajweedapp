import 'package:flutter/material.dart';
import 'units_management_page.dart';
import 'admin_create_notification_page.dart';
import '../widgets/islamic_background.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة تحكم المدير')),
      body: IslamicBackground(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 800 ? 3 : 1,
                childAspectRatio: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                shrinkWrap: true,
                children: [
                  _DashboardCard(
                    icon: Icons.library_books,
                    title: 'إدارة الوحدات',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const UnitsManagementPage()));
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.notifications_active,
                    title: 'إنشاء إشعار',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminCreateNotificationPage()));
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _DashboardCard({required this.icon, required this.title, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                child: Icon(icon),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
              FilledButton.tonal(onPressed: onTap, child: const Text('فتح')),
            ],
          ),
        ),
      ),
    );
  }
}
