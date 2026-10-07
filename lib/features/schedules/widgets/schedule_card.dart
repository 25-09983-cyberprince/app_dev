import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/time_utils.dart';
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

  @override
  Widget build(BuildContext context) {
    return Container(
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
                hasConflict
                    ? const Tooltip(
                        message: 'Schedule conflict',
                        child: Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 22),
                      )
                    : const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 18),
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
    );
  }
}
