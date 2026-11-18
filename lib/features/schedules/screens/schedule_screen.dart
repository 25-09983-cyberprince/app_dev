import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_saver.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/app_user.dart';
import '../../reports/data/report_generator.dart';
import '../controllers/schedule_controller.dart';
import '../widgets/schedule_grid.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  String _selectedType = 'all';

  void _exportSchedules(BuildContext context) {
    final user = context.read<AuthController>().user;
    final isAdmin = user?.role == UserRole.admin;
    final schedules = context.read<ScheduleController>().all;
    final csv = ReportGenerator.generateScheduleCsv(
      schedules: schedules,
      user: user,
      isAdmin: isAdmin,
    );
    final dateStr = DateTime.now().toString().substring(0, 10);
    final filename = isAdmin
        ? 'Master_Schedules_Report_$dateStr.csv'
        : 'Faculty_Schedule_${user?.name.replaceAll(" ", "_")}_$dateStr.csv';

    downloadCsvFile(csv, filename);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Schedules report exported as "$filename"')),
    );
  }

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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Faculty Schedule Matrix',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.gold,
                side: const BorderSide(color: AppColors.gold),
              ),
              onPressed: () => _exportSchedules(context),
              icon: const Icon(Icons.file_download_rounded, size: 18),
              label: const Text('Export CSV'),
            ),
          ],
        ),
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
