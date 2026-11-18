import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../../reports/screens/reports_screen.dart';
import '../models/notification_item.dart';

class AppHeader extends StatefulWidget {
  const AppHeader({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  List<NotificationItem> _notifications = [];

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    if (!mounted) return;
    try {
      final api = context.read<ApiClient>();
      final data = await api.get('/notifications') as List<dynamic>;
      if (!mounted) return;
      setState(() {
        _notifications = data.map((e) => NotificationItem.fromJson(e as Map<String, dynamic>)).toList();
      });
    } catch (_) {}
  }

  Future<void> _markRead(String id) async {
    try {
      final api = context.read<ApiClient>();
      await api.post('/notifications/$id/read');
      await _fetchNotifications();
      if (mounted) {
        AppToast.info(context, 'Notification marked as read.');
      }
    } catch (_) {}
  }

  void _showReportsHub(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: const EdgeInsets.all(16),
        content: const SizedBox(
          width: 700,
          height: 550,
          child: ReportsScreen(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showNotificationHub(BuildContext context) {
    _fetchNotifications();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.notifications_rounded, color: AppColors.blue),
              SizedBox(width: 8),
              Text('Real-Time Notification Hub'),
            ],
          ),
          content: SizedBox(
            width: 400,
            height: 400,
            child: _notifications.isEmpty
                ? const Center(child: Text('No notifications yet.'))
                : ListView.builder(
                    itemCount: _notifications.length,
                    itemBuilder: (context, i) {
                      final n = _notifications[i];
                      return Card(
                        color: n.read ? Colors.grey.shade100 : Colors.amber.shade50,
                        child: ListTile(
                          title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(n.message, style: const TextStyle(fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(n.createdAt, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                          trailing: n.read
                              ? const Icon(Icons.check, size: 16, color: Colors.green)
                              : TextButton(
                                  onPressed: () async {
                                    await _markRead(n.id);
                                    setDialogState(() {});
                                  },
                                  child: const Text('Mark Read', style: TextStyle(fontSize: 11)),
                                ),
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.read).length;

    return Row(
      children: [
        Image.asset(
          'assets/images/Logo.png',
          height: 38,
          width: 38,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.calendar_month_rounded,
            color: AppColors.gold,
            size: 32,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  AppStrings.collegeName,
                  style: TextStyle(
                      color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
              ),
              Text(
                AppStrings.dashboardSubtitle,
                style: TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.w500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.assessment_rounded, color: Colors.white70),
          tooltip: 'Reports & Export',
          onPressed: () => _showReportsHub(context),
        ),
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_rounded, color: Colors.white70),
              tooltip: 'Notifications',
              onPressed: () => _showNotificationHub(context),
            ),
            if (unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  child: Text(
                    unreadCount.toString(),
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: Colors.white70),
          tooltip: 'Sign out',
          onPressed: widget.onLogout,
        ),
      ],
    );
  }
}
