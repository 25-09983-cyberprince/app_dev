import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/leave_request.dart';

class LeaveCard extends StatelessWidget {
  const LeaveCard({
    super.key,
    required this.leave,
    required this.onAssign,
    this.canAssign = true,
  });

  final LeaveRequest leave;
  final VoidCallback onAssign;
  final bool canAssign;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withValues(alpha: 0.92),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              leave.hasSubstitute ? Icons.verified_rounded : Icons.emergency_rounded,
              color: leave.hasSubstitute ? Colors.green : Colors.redAccent,
            ),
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
                  Text('Status: ${leave.status}'),
                ],
              ),
            ),
            if (canAssign) ...[
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.blue),
                onPressed: onAssign,
                child: Text(
                  leave.hasSubstitute ? 'Change' : 'Assign Sub',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
