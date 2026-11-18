import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import '../controllers/leave_controller.dart';
import '../models/leave_request.dart';

class LeaveCard extends StatelessWidget {
  const LeaveCard({
    super.key,
    required this.leave,
    required this.onAssign,
    required this.onApprove,
    required this.onReject,
    this.canManage = true,
  });

  final LeaveRequest leave;
  final VoidCallback onAssign;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final bool canManage;

  void _deleteLeave(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Leave Request'),
        content: Text('Are you sure you want to delete leave request for "${leave.facultyName}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              final error = await context.read<LeaveController>().deleteLeave(leave.id);
              if (!context.mounted) return;
              if (error != null) {
                AppToast.error(context, error);
              } else {
                AppToast.success(context, 'Leave request deleted successfully!');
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

    if (leave.isApproved) {
      statusColor = leave.hasSubstitute ? Colors.green : Colors.blue;
      statusIcon = leave.hasSubstitute ? Icons.verified_rounded : Icons.pending_actions_rounded;
    } else if (leave.isRejected) {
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
                    '${leave.facultyName} — ${leave.title}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.blue),
                  ),
                  const SizedBox(height: 4),
                  Text('Time: ${leave.dateLabel}'),
                  Text('Status: ${leave.statusLabel}', style: TextStyle(color: statusColor, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            if (canManage) ...[
              const SizedBox(width: 8),
              if (leave.isPending) ...[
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
              ] else if (leave.isApproved) ...[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.blue),
                  onPressed: onAssign,
                  child: Text(
                    leave.hasSubstitute ? 'Change Sub' : 'Assign Sub',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.delete_rounded, color: Colors.red, size: 20),
                tooltip: 'Delete',
                onPressed: () => _deleteLeave(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
