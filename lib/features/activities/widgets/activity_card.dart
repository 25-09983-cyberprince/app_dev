import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../controllers/activity_controller.dart';
import '../models/activity_request.dart';

class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.onApprove,
    required this.onReject,
    required this.canManage,
  });

  final ActivityRequest activity;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final bool canManage;

  void _deleteActivity(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Activity Request'),
        content: Text('Are you sure you want to delete activity "${activity.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              final error = await context.read<ActivityController>().deleteActivity(activity.id);
              if (!context.mounted) return;
              if (error != null) {
                AppToast.error(context, error);
              } else {
                AppToast.success(context, 'Activity deleted successfully!');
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
    Color statusColor = Colors.orange;
    IconData statusIcon = Icons.hourglass_empty_rounded;

    if (activity.isApproved) {
      statusColor = Colors.green;
      statusIcon = Icons.verified_rounded;
    } else if (activity.isRejected) {
      statusColor = Colors.redAccent;
      statusIcon = Icons.cancel_rounded;
    }

    return Card(
      color: Colors.white.withValues(alpha: 0.92),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(statusIcon, color: statusColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${activity.facultyName} — ${activity.title}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.blue),
                  ),
                  const SizedBox(height: 4),
                  Text('Start: ${activity.startAt}'),
                  Text('End: ${activity.endAt}'),
                  Text('Status: ${activity.rawStatus}', style: TextStyle(color: statusColor, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            if (canManage) ...[
              if (activity.isPending) ...[
                const SizedBox(width: 4),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                  onPressed: onReject,
                  child: const Text('Reject', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 4),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  onPressed: onApprove,
                  child: const Text('Approve', style: TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ],
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.delete_rounded, color: Colors.red, size: 20),
                tooltip: 'Delete',
                onPressed: () => _deleteActivity(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
