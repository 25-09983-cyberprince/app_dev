import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_saver.dart';
import '../../../core/widgets/metric_tile.dart';
import '../../activities/controllers/activity_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../leaves/controllers/leave_controller.dart';
import '../../leaves/models/leave_request.dart';
import '../../reports/data/report_generator.dart';
import '../../schedules/controllers/schedule_controller.dart';
import '../../schedules/widgets/schedule_grid.dart';

class AdminOverviewScreen extends StatefulWidget {
  const AdminOverviewScreen({super.key});

  @override
  State<AdminOverviewScreen> createState() => _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends State<AdminOverviewScreen> {
  String _selectedType = 'all';

  void _showCreateScheduleDialog(BuildContext context) {
    final facultyList = context.read<LeaveController>().faculty;
    showDialog(
      context: context,
      builder: (ctx) => CreateScheduleDialog(facultyList: facultyList),
    );
  }

  void _exportMasterReport(BuildContext context) {
    final user = context.read<AuthController>().user;
    final schedules = context.read<ScheduleController>().all;
    final leaves = context.read<LeaveController>().leaves;
    final activities = context.read<ActivityController>().activities;

    final csv = ReportGenerator.generateScheduleCsv(
      schedules: schedules,
      user: user,
      isAdmin: true,
    );
    final dateStr = DateTime.now().toString().substring(0, 10);
    final filename = 'Master_Schedules_Report_$dateStr.csv';

    downloadCsvFile(csv, filename);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Master report exported as "$filename"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final schedules = context.watch<ScheduleController>();
    final leaves = context.watch<LeaveController>();
    final allFiltered = schedules.filtered;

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
        LayoutBuilder(
          builder: (context, constraints) {
            final isSmall = constraints.maxWidth < 450;
            if (isSmall) {
              return Column(
                children: [
                  Row(
                    children: [
                      MetricTile(
                        label: 'Synced Trackers',
                        value: '${schedules.all.length}',
                        icon: Icons.sync_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      MetricTile(
                        label: 'Conflicts Found',
                        value: '${schedules.conflictCount}',
                        icon: Icons.report_problem_rounded,
                        color: Colors.orangeAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      MetricTile(
                        label: 'Substitutes Set',
                        value: '${leaves.substitutesAssigned}',
                        icon: Icons.people_alt_rounded,
                        color: AppColors.gold,
                      ),
                    ],
                  ),
                ],
              );
            }
            return Row(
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
            );
          },
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            const Text(
              'Real-Time Tracking Operational Monitor',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.gold,
                    side: const BorderSide(color: AppColors.gold),
                  ),
                  onPressed: () => _exportMasterReport(context),
                  icon: const Icon(Icons.file_download_rounded, size: 18),
                  label: const Text('Export Master CSV'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold, foregroundColor: AppColors.blue),
                  onPressed: () => _showCreateScheduleDialog(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Create Schedule & Assign'),
                ),
              ],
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

class CreateScheduleDialog extends StatefulWidget {
  const CreateScheduleDialog({super.key, required this.facultyList});

  final List<FacultyOption> facultyList;

  @override
  State<CreateScheduleDialog> createState() => _CreateScheduleDialogState();
}

class _CreateScheduleDialogState extends State<CreateScheduleDialog> {
  final _titleController = TextEditingController();
  String _type = 'classSession';
  String? _selectedFacultyId;
  final Set<String> _selectedFacultyIds = {};
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  bool _allDay = false;
  final String _status = 'Active';

  @override
  void initState() {
    super.initState();
    final nowStr = DateTime.now().toIso8601String().substring(0, 10);
    _startController = TextEditingController(text: '${nowStr}T08:00:00+08:00');
    _endController = TextEditingController(text: '${nowStr}T09:30:00+08:00');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGroupEvent = _type == 'meeting' || _type == 'seminar' || _type == 'activity';

    return AlertDialog(
      title: const Text('Admin Dashboard: Create Schedule & Assign'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Event / Class Title'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Schedule Type'),
                items: const [
                  DropdownMenuItem(value: 'classSession', child: Text('Class Session')),
                  DropdownMenuItem(value: 'meeting', child: Text('Meeting')),
                  DropdownMenuItem(value: 'seminar', child: Text('Seminar')),
                  DropdownMenuItem(value: 'activity', child: Text('Activity')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _type = v;
                      if (!isGroupEvent) {
                        _selectedFacultyIds.clear();
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              if (isGroupEvent) ...[
                const Text('Assign Multiple Teachers:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                Container(
                  constraints: const BoxConstraints(maxHeight: 180),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: widget.facultyList.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: Text('No faculty found')),
                        )
                      : SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final f in widget.facultyList)
                                CheckboxListTile(
                                  title: Text(f.name, style: const TextStyle(fontSize: 13)),
                                  value: _selectedFacultyIds.contains(f.id),
                                  dense: true,
                                  onChanged: (checked) {
                                    setState(() {
                                      if (checked == true) {
                                        _selectedFacultyIds.add(f.id);
                                      } else {
                                        _selectedFacultyIds.remove(f.id);
                                      }
                                    });
                                  },
                                ),
                            ],
                          ),
                        ),
                ),
              ] else ...[
                DropdownButtonFormField<String?>(
                  initialValue: _selectedFacultyId,
                  decoration: const InputDecoration(labelText: 'Assign Teacher (Optional for All Faculty)'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('— All Faculty / Institution —')),
                    for (final f in widget.facultyList)
                      DropdownMenuItem(value: f.id, child: Text(f.name)),
                  ],
                  onChanged: (v) => setState(() => _selectedFacultyId = v),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _startController,
                decoration: const InputDecoration(labelText: 'Start At (ISO format e.g. 2025-05-10T08:00:00+08:00)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _endController,
                decoration: const InputDecoration(labelText: 'End At (ISO format e.g. 2025-05-10T09:30:00+08:00)'),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('All Day Event'),
                value: _allDay,
                onChanged: (v) => setState(() => _allDay = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () async {
            final title = _titleController.text.trim();
            final start = _startController.text.trim();
            final end = _endController.text.trim();
            if (title.isEmpty || start.isEmpty || end.isEmpty) return;
            Navigator.pop(context);

            final error = await context.read<ScheduleController>().createSchedule(
                  facultyId: isGroupEvent ? null : _selectedFacultyId,
                  facultyIds: isGroupEvent ? _selectedFacultyIds.toList() : null,
                  title: title,
                  type: _type,
                  startAt: start,
                  endAt: end,
                  allDay: _allDay,
                  status: _status,
                );
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error ?? 'Schedule created and assigned successfully.')),
            );
          },
          child: const Text('Create Schedule'),
        ),
      ],
    );
  }
}
