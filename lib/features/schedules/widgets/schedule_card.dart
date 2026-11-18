import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/time_utils.dart';
import '../../../core/widgets/app_toast.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/app_user.dart';
import '../controllers/schedule_controller.dart';
import '../models/faculty_schedule.dart';

class ScheduleCard extends StatelessWidget {
  const ScheduleCard({super.key, required this.schedule, required this.hasConflict});

  final FacultySchedule schedule;
  final bool hasConflict;

  IconData get _icon => switch (schedule.type) {
        ScheduleType.classSession => Icons.school_rounded,
        ScheduleType.meeting => Icons.groups_rounded,
        ScheduleType.leave => Icons.door_front_door_rounded,
        ScheduleType.seminar => Icons.co_present_rounded,
        ScheduleType.activity => Icons.celebration_rounded,
      };

  void _showDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(_icon, color: AppColors.blue),
            const SizedBox(width: 8),
            Expanded(child: Text(schedule.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Type: ${schedule.type.label}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            Text('Faculty / Assigned: ${schedule.facultyName}', style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 8),
            Text('Time: ${formatRange(schedule.start, schedule.end, allDay: schedule.allDay)}', style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 8),
            Text('Status: ${schedule.status}', style: const TextStyle(fontSize: 14)),
            if (hasConflict) ...[
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                  SizedBox(width: 6),
                  Text('Schedule conflict detected!', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  void _editSchedule(BuildContext context) {
    final titleController = TextEditingController(text: schedule.title);
    String type = schedule.type.name;
    final startController = TextEditingController(text: schedule.start.toIso8601String());
    final endController = TextEditingController(text: schedule.end.toIso8601String());
    bool allDay = schedule.allDay;
    const String status = 'Active';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Schedule'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'classSession', child: Text('Class Session')),
                    DropdownMenuItem(value: 'meeting', child: Text('Meeting')),
                    DropdownMenuItem(value: 'seminar', child: Text('Seminar')),
                    DropdownMenuItem(value: 'activity', child: Text('Activity')),
                    DropdownMenuItem(value: 'leave', child: Text('Leave')),
                  ],
                  onChanged: (v) => setDialogState(() => type = v!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: startController,
                  decoration: const InputDecoration(labelText: 'Start At (ISO)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: endController,
                  decoration: const InputDecoration(labelText: 'End At (ISO)'),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('All Day'),
                  value: allDay,
                  onChanged: (v) => setDialogState(() => allDay = v),
                ),
              ],
            ),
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

                final error = await context.read<ScheduleController>().updateSchedule(
                      id: schedule.id,
                      title: title,
                      type: type,
                      startAt: start,
                      endAt: end,
                      allDay: allDay,
                      status: status,
                    );
                if (!context.mounted) return;
                if (error != null) {
                  AppToast.error(context, error);
                } else {
                  AppToast.success(context, 'Schedule updated successfully!');
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteSchedule(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Schedule'),
        content: Text('Are you sure you want to delete "${schedule.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              final error = await context.read<ScheduleController>().deleteSchedule(schedule.id);
              if (!context.mounted) return;
              if (error != null) {
                AppToast.error(context, error);
              } else {
                AppToast.success(context, 'Schedule deleted successfully!');
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.select<AuthController, bool>((a) => a.user?.role == UserRole.admin);

    return InkWell(
      onTap: () => _showDetails(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.blue,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_icon, size: 12, color: AppColors.gold),
                        const SizedBox(width: 4),
                        Text(
                          schedule.type.label.toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isAdmin) ...[
                        InkWell(
                          onTap: () => _editSchedule(context),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.edit_rounded, color: AppColors.blue, size: 16),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: () => _deleteSchedule(context),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.delete_rounded, color: Colors.red, size: 16),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      hasConflict
                          ? const Tooltip(
                              message: 'Schedule conflict',
                              child: Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 22),
                            )
                          : const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 18),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.blue, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Faculty: ${schedule.facultyName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black87, fontSize: 12),
                  ),
                  const Divider(color: Colors.black12, height: 10, thickness: 0.5),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, color: Colors.black54, size: 13),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          formatRange(schedule.start, schedule.end, allDay: schedule.allDay),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
