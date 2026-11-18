import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_saver.dart';
import '../../../core/widgets/app_toast.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/app_user.dart';
import '../../reports/data/report_generator.dart';
import '../../schedules/controllers/schedule_controller.dart';
import '../controllers/activity_controller.dart';
import '../models/activity_request.dart';
import '../widgets/activity_card.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  Future<void> _approve(BuildContext context, ActivityRequest act) async {
    final controller = context.read<ActivityController>();
    final error = await controller.approveActivity(act);
    if (!context.mounted) return;
    context.read<ScheduleController>().load(silent: true);
    if (error != null) {
      AppToast.error(context, error);
    } else {
      AppToast.success(context, 'Activity approved and added to schedule.');
    }
  }

  Future<void> _reject(BuildContext context, ActivityRequest act) async {
    final controller = context.read<ActivityController>();
    final error = await controller.rejectActivity(act);
    if (!context.mounted) return;
    if (error != null) {
      AppToast.error(context, error);
    } else {
      AppToast.warning(context, 'Activity request rejected.');
    }
  }

  void _exportActivities(BuildContext context) {
    final user = context.read<AuthController>().user;
    final isAdmin = user?.role == UserRole.admin;
    final activities = context.read<ActivityController>().activities;
    final csv = ReportGenerator.generateActivityCsv(
      activities: activities,
      user: user,
      isAdmin: isAdmin,
    );
    final dateStr = DateTime.now().toString().substring(0, 10);
    final filename = isAdmin
        ? 'Master_Activities_Report_$dateStr.csv'
        : 'Faculty_Activities_${user?.name.replaceAll(" ", "_")}_$dateStr.csv';

    downloadCsvFile(csv, filename);
    AppToast.success(context, 'Activities report exported as "$filename"');
  }

  void _createActivity(BuildContext context) {
    final titleController = TextEditingController();
    final nowStr = DateTime.now().toIso8601String().substring(0, 10);
    final startController = TextEditingController(text: '${nowStr}T13:00:00+08:00');
    final endController = TextEditingController(text: '${nowStr}T16:00:00+08:00');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Activity Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Activity Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: startController,
              decoration: const InputDecoration(labelText: 'Start At (ISO format e.g. 2025-05-10T13:00:00+08:00)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: endController,
              decoration: const InputDecoration(labelText: 'End At (ISO format e.g. 2025-05-10T16:00:00+08:00)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final title = titleController.text.trim();
              final start = startController.text.trim();
              final end = endController.text.trim();
              if (title.isEmpty || start.isEmpty || end.isEmpty) return;
              Navigator.pop(ctx);

              final error = await context.read<ActivityController>().createActivity(title, start, end);
              if (!context.mounted) return;
              if (error != null) {
                AppToast.error(context, error);
              } else {
                AppToast.success(context, 'Activity request submitted successfully.');
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activities = context.watch<ActivityController>().activities;
    final isAdmin = context.select<AuthController, bool>((a) => a.user?.role == UserRole.admin);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Text(isAdmin ? 'Faculty Activity Requests' : 'My Activity Requests',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.gold,
                    side: const BorderSide(color: AppColors.gold),
                  ),
                  onPressed: () => _exportActivities(context),
                  icon: const Icon(Icons.file_download_rounded, size: 18),
                  label: const Text('Export CSV'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.blue),
                  onPressed: () => _createActivity(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Create Activity'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: activities.isEmpty
              ? const Center(
                  child: Text('No activity requests found.',
                      style: TextStyle(color: Colors.white70)))
              : ListView.builder(
                  itemCount: activities.length,
                  itemBuilder: (context, i) => ActivityCard(
                    activity: activities[i],
                    canManage: isAdmin,
                    onApprove: () => _approve(context, activities[i]),
                    onReject: () => _reject(context, activities[i]),
                  ),
                ),
        ),
      ],
    );
  }
}
