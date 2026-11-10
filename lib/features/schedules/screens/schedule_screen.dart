import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/schedule_controller.dart';
import '../widgets/schedule_grid.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  String _selectedType = 'all';

  @override
  Widget build(BuildContext context) {
    final schedulesController = context.watch<ScheduleController>();
    final allFiltered = schedulesController.filtered;

    final displayedSchedules = _selectedType == 'all'
        ? allFiltered
        : allFiltered.where((s) => s.type.name == _selectedType).toList();

    final categories = [
      {'key': 'all', 'label': 'All Schedules', 'icon': Icons.calendar_month_rounded},
      {'key': 'classSession', 'label': 'Class Sessions', 'icon': Icons.school_rounded},
      {'key': 'meeting', 'label': 'Meetings', 'icon': Icons.groups_rounded},
      {'key': 'seminar', 'label': 'Seminars', 'icon': Icons.co_present_rounded},
      {'key': 'activity', 'label': 'Activities', 'icon': Icons.celebration_rounded},
      {'key': 'leave', 'label': 'Leaves', 'icon': Icons.door_front_door_rounded},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Faculty Schedule Matrix',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final cat in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(cat['icon'] as IconData, size: 16, color: _selectedType == cat['key'] ? AppColors.blue : Colors.white70),
                    label: Text(cat['label'] as String),
                    selected: _selectedType == cat['key'],
                    selectedColor: AppColors.gold,
                    backgroundColor: AppColors.blue.withValues(alpha: 0.6),
                    labelStyle: TextStyle(
                      color: _selectedType == cat['key'] ? AppColors.blue : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    onSelected: (_) => setState(() => _selectedType = cat['key'] as String),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(child: ScheduleGrid(schedules: displayedSchedules)),
      ],
    );
  }
}
