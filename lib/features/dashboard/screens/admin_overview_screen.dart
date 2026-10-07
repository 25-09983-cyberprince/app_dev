import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/metric_tile.dart';
import '../../leaves/controllers/leave_controller.dart';
import '../../schedules/controllers/schedule_controller.dart';
import '../../schedules/widgets/schedule_grid.dart';

class AdminOverviewScreen extends StatelessWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final schedules = context.watch<ScheduleController>();
    final leaves = context.watch<LeaveController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            MetricTile(
              label: 'Synced Trackers',
              value: '${schedules.all.length}',
              icon: Icons.sync_rounded,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            MetricTile(
              label: 'Conflicts Found',
              value: '${schedules.conflictCount}',
              icon: Icons.report_problem_rounded,
              color: Colors.orangeAccent,
            ),
            const SizedBox(width: 12),
            MetricTile(
              label: 'Substitutes Set',
              value: '${leaves.substitutesAssigned}',
              icon: Icons.people_alt_rounded,
              color: AppColors.gold,
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Real-Time Tracking Operational Monitor',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Expanded(child: ScheduleGrid(schedules: schedules.filtered)),
      ],
    );
  }
}
