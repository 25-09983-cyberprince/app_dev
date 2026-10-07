import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/schedule_controller.dart';
import '../widgets/schedule_grid.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final schedules = context.watch<ScheduleController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Faculty Schedule Matrix',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Expanded(child: ScheduleGrid(schedules: schedules.filtered)),
      ],
    );
  }
}
