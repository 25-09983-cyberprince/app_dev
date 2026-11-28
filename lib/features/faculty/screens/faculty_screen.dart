import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/metric_tile.dart';
import '../../leaves/controllers/leave_controller.dart';
import '../../leaves/models/leave_request.dart';
import '../../schedules/controllers/schedule_controller.dart';
import '../../schedules/models/faculty_schedule.dart';
import '../../schedules/widgets/schedule_grid.dart';

class FacultyScreen extends StatefulWidget {
  const FacultyScreen({super.key});

  @override
  State<FacultyScreen> createState() => _FacultyScreenState();
}

class _FacultyScreenState extends State<FacultyScreen> {
  FacultyOption? _selectedFaculty;
  final TextEditingController _searchController = TextEditingController();
  String _filterCategory = 'all'; // 'all', 'classes', 'activities', 'leaves'

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaveController = context.watch<LeaveController>();
    final scheduleController = context.watch<ScheduleController>();

    final facultyList = leaveController.faculty;
    final allSchedules = scheduleController.all;

    if (_selectedFaculty != null) {
      return _buildFacultyDetailView(_selectedFaculty!, allSchedules);
    }

    return _buildFacultyListView(facultyList, allSchedules);
  }

  Widget _buildFacultyListView(
      List<FacultyOption> facultyList, List<FacultySchedule> allSchedules) {
    final search = _searchController.text.trim().toLowerCase();
    final filteredFaculty = facultyList.where((f) {
      return f.name.toLowerCase().contains(search);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.gold,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.people_rounded, color: AppColors.blue, size: 24),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Faculty Directory',
                  style: TextStyle(
                      color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Select a faculty member to view their regular class schedules and activities',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: Colors.black87),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.9),
            hintText: 'Search faculty member by name...',
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.blue),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: filteredFaculty.isEmpty
              ? const Center(
                  child: Text(
                    'No faculty members found.',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                )
              : ListView.builder(
                  itemCount: filteredFaculty.length,
                  itemBuilder: (context, index) {
                    final faculty = filteredFaculty[index];
                    final facultySchedules = allSchedules.where((s) =>
                        s.facultyName.toLowerCase() == faculty.name.toLowerCase() ||
                        s.isAllFaculty).toList();

                    final classCount = facultySchedules
                        .where((s) => s.type == ScheduleType.classSession)
                        .length;
                    final activityCount = facultySchedules
                        .where((s) =>
                            s.type == ScheduleType.activity ||
                            s.type == ScheduleType.meeting ||
                            s.type == ScheduleType.seminar)
                        .length;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: Colors.white.withValues(alpha: 0.95),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.blue,
                          radius: 24,
                          child: Text(
                            faculty.name.isNotEmpty
                                ? faculty.name[0].toUpperCase()
                                : 'F',
                            style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.bold,
                                fontSize: 18),
                          ),
                        ),
                        title: Text(
                          faculty.name,
                          style: const TextStyle(
                              color: AppColors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Wrap(
                            spacing: 8,
                            children: [
                              Chip(
                                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                                padding: EdgeInsets.zero,
                                avatar: const Icon(Icons.school_rounded,
                                    size: 14, color: AppColors.blue),
                                label: Text(
                                  '$classCount Classes',
                                  style: const TextStyle(
                                      fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                                backgroundColor: AppColors.gold.withValues(alpha: 0.2),
                              ),
                              Chip(
                                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                                padding: EdgeInsets.zero,
                                avatar: const Icon(Icons.celebration_rounded,
                                    size: 14, color: Colors.teal),
                                label: Text(
                                  '$activityCount Activities',
                                  style: const TextStyle(
                                      fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                                backgroundColor: Colors.teal.withValues(alpha: 0.2),
                              ),
                            ],
                          ),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded,
                            color: AppColors.blue, size: 18),
                        onTap: () {
                          setState(() {
                            _selectedFaculty = faculty;
                            _filterCategory = 'all';
                          });
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFacultyDetailView(
      FacultyOption faculty, List<FacultySchedule> allSchedules) {
    // Get all schedules belonging to this faculty or All Faculty
    final facultySchedules = allSchedules.where((s) =>
        s.facultyName.toLowerCase() == faculty.name.toLowerCase() ||
        s.isAllFaculty).toList();

    final classes = facultySchedules
        .where((s) => s.type == ScheduleType.classSession)
        .toList();
    final activities = facultySchedules
        .where((s) =>
            s.type == ScheduleType.activity ||
            s.type == ScheduleType.meeting ||
            s.type == ScheduleType.seminar)
        .toList();
    final leaves = facultySchedules
        .where((s) => s.type == ScheduleType.leave)
        .toList();

    List<FacultySchedule> displayedList = [];
    if (_filterCategory == 'classes') {
      displayedList = classes;
    } else if (_filterCategory == 'activities') {
      displayedList = activities;
    } else if (_filterCategory == 'leaves') {
      displayedList = leaves;
    } else {
      displayedList = facultySchedules;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _selectedFaculty = null;
                });
              },
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.gold),
              tooltip: 'Back to Faculty List',
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    faculty.name,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Regular Class Schedules & Activities',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final isSmall = constraints.maxWidth < 450;
            if (isSmall) {
              return Column(
                children: [
                  Row(
                    children: [
                      MetricTile(
                        label: 'Class Sessions',
                        value: '${classes.length}',
                        icon: Icons.school_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      MetricTile(
                        label: 'Activities & Events',
                        value: '${activities.length}',
                        icon: Icons.celebration_rounded,
                        color: AppColors.gold,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      MetricTile(
                        label: 'Leaves Filed',
                        value: '${leaves.length}',
                        icon: Icons.door_front_door_rounded,
                        color: Colors.orangeAccent,
                      ),
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                MetricTile(
                  label: 'Class Sessions',
                  value: '${classes.length}',
                  icon: Icons.school_rounded,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                MetricTile(
                  label: 'Activities & Events',
                  value: '${activities.length}',
                  icon: Icons.celebration_rounded,
                  color: AppColors.gold,
                ),
                const SizedBox(width: 12),
                MetricTile(
                  label: 'Leaves Filed',
                  value: '${leaves.length}',
                  icon: Icons.door_front_door_rounded,
                  color: Colors.orangeAccent,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(
                label: 'All (${facultySchedules.length})',
                isSelected: _filterCategory == 'all',
                onSelected: () => setState(() => _filterCategory = 'all'),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Regular Classes (${classes.length})',
                isSelected: _filterCategory == 'classes',
                onSelected: () => setState(() => _filterCategory = 'classes'),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Activities (${activities.length})',
                isSelected: _filterCategory == 'activities',
                onSelected: () => setState(() => _filterCategory = 'activities'),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Leaves (${leaves.length})',
                isSelected: _filterCategory == 'leaves',
                onSelected: () => setState(() => _filterCategory = 'leaves'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: displayedList.isEmpty
              ? Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.event_busy_rounded,
                            size: 48, color: Colors.white54),
                        const SizedBox(height: 12),
                        Text(
                          'No ${_filterCategory == "all" ? "schedule or activity" : _filterCategory} entries found for ${faculty.name}.',
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : ScheduleGrid(schedules: displayedList),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.gold,
      backgroundColor: AppColors.blue.withValues(alpha: 0.6),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.blue : Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}
