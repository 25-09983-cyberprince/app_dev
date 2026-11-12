import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/schedule_controller.dart';
import '../models/faculty_schedule.dart';
import 'schedule_card.dart';

/// Responsive grid of schedule cards (1 / 2 / 3 columns by available width).
class ScheduleGrid extends StatelessWidget {
  const ScheduleGrid({super.key, required this.schedules});

  final List<FacultySchedule> schedules;

  @override
  Widget build(BuildContext context) {
    if (schedules.isEmpty) {
      return const Center(
        child: Text('No records match your request criteria.',
            style: TextStyle(color: Colors.white70)),
      );
    }
    final controller = context.read<ScheduleController>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final columns = w > 1100 ? 4 : (w > 750 ? 3 : (w > 480 ? 2 : 1));
        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 145,
          ),
          itemCount: schedules.length,
          itemBuilder: (context, i) => ScheduleCard(
            schedule: schedules[i],
            hasConflict: controller.hasConflict(schedules[i]),
          ),
        );
      },
    );
  }
}
