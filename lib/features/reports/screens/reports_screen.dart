import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_saver.dart';
import '../../../core/widgets/app_toast.dart';
import '../../activities/controllers/activity_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/app_user.dart';
import '../../leaves/controllers/leave_controller.dart';
import '../../schedules/controllers/schedule_controller.dart';
import '../data/report_generator.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  void _exportReport({
    required BuildContext context,
    required String title,
    required String content,
    required String filename,
  }) {
    // 1. Download file (Web trigger)
    downloadCsvFile(content, filename);

    // 2. Copy content to clipboard
    Clipboard.setData(ClipboardData(text: content));

    // 3. Show Toast
    AppToast.success(context, 'Report ready! Downloaded as "$filename" and copied to clipboard.');

    // 4. Show confirmation dialog with preview
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.assessment_rounded, color: AppColors.blue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 500,
          height: 350,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Report ready! File downloaded as "$filename" and copied to clipboard.',
                        style: const TextStyle(fontSize: 12, color: Colors.green),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Report Data Preview:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      content,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: content));
              AppToast.info(context, 'Report data copied to clipboard!');
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Copy Data'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.blue),
            onPressed: () {
              downloadCsvFile(content, filename);
              AppToast.success(context, 'Report downloaded as "$filename"');
            },
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text('Download CSV'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final user = auth.user;
    final isAdmin = user?.role == UserRole.admin;

    final schedules = context.watch<ScheduleController>().all;
    final leaves = context.watch<LeaveController>().leaves;
    final activities = context.watch<ActivityController>().activities;

    final dateStr = DateTime.now().toString().substring(0, 10);

    return SingleChildScrollView(
      child: Column(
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
                child: const Icon(Icons.file_download_rounded, color: AppColors.blue, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAdmin ? 'Master System Reports & Data Export' : 'My Faculty Reports & Data Export',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    isAdmin
                        ? 'Export complete institutional records across all faculty members'
                        : 'Export personal schedules, leave files, and activity requests for ${user?.name ?? ""}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxisCount = width > 800 ? 2 : 1;

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: width > 500 ? 2.2 : 1.8,
                children: [
                  // 1. Schedules Card
                  _ReportCard(
                    title: isAdmin ? 'Master Schedules Report' : 'My Schedules Report',
                    subtitle: isAdmin
                        ? 'Export all class sessions, meetings, and seminars (${schedules.length} total entries)'
                        : 'Export personal schedule items and assigned classes',
                    icon: Icons.calendar_month_rounded,
                    accentColor: AppColors.blue,
                    onExport: () {
                      final csv = ReportGenerator.generateScheduleCsv(
                        schedules: schedules,
                        user: user,
                        isAdmin: isAdmin,
                      );
                      final filename = isAdmin
                          ? 'Master_Schedules_Report_$dateStr.csv'
                          : 'Faculty_Schedule_${user?.name.replaceAll(" ", "_")}_$dateStr.csv';
                      _exportReport(
                        context: context,
                        title: isAdmin ? 'Master Schedules CSV Report' : 'My Schedule CSV Report',
                        content: csv,
                        filename: filename,
                      );
                    },
                  ),

                  // 2. Leaves Card
                  _ReportCard(
                    title: isAdmin ? 'Master Leave Tracker Report' : 'My Leaves Report',
                    subtitle: isAdmin
                        ? 'Export all faculty leave applications and substitute coverage (${leaves.length} records)'
                        : 'Export personal leave requests and approval status',
                    icon: Icons.door_front_door_rounded,
                    accentColor: Colors.amber.shade800,
                    onExport: () {
                      final csv = ReportGenerator.generateLeaveCsv(
                        leaves: leaves,
                        user: user,
                        isAdmin: isAdmin,
                      );
                      final filename = isAdmin
                          ? 'Master_Leaves_Report_$dateStr.csv'
                          : 'Faculty_Leaves_${user?.name.replaceAll(" ", "_")}_$dateStr.csv';
                      _exportReport(
                        context: context,
                        title: isAdmin ? 'Master Leaves CSV Report' : 'My Leaves CSV Report',
                        content: csv,
                        filename: filename,
                      );
                    },
                  ),

                  // 3. Activities Card
                  _ReportCard(
                    title: isAdmin ? 'Master Activity Requests' : 'My Activity Requests',
                    subtitle: isAdmin
                        ? 'Export all event activity requests and approval logs (${activities.length} requests)'
                        : 'Export personal activity requests and status',
                    icon: Icons.celebration_rounded,
                    accentColor: Colors.teal,
                    onExport: () {
                      final csv = ReportGenerator.generateActivityCsv(
                        activities: activities,
                        user: user,
                        isAdmin: isAdmin,
                      );
                      final filename = isAdmin
                          ? 'Master_Activities_Report_$dateStr.csv'
                          : 'Faculty_Activities_${user?.name.replaceAll(" ", "_")}_$dateStr.csv';
                      _exportReport(
                        context: context,
                        title: isAdmin ? 'Master Activity CSV Report' : 'My Activity CSV Report',
                        content: csv,
                        filename: filename,
                      );
                    },
                  ),

                  // 4. Summary Text Report Card
                  _ReportCard(
                    title: 'System Summary Report',
                    subtitle: 'Generate formatted overview summary document containing total counts, conflicts, and status metrics',
                    icon: Icons.assessment_rounded,
                    accentColor: Colors.deepPurple,
                    onExport: () {
                      final summary = ReportGenerator.generateSummaryTextReport(
                        schedules: schedules,
                        leaves: leaves,
                        activities: activities,
                        user: user,
                        isAdmin: isAdmin,
                      );
                      final filename = isAdmin
                          ? 'Master_System_Summary_$dateStr.txt'
                          : 'Faculty_Summary_${user?.name.replaceAll(" ", "_")}_$dateStr.txt';
                      _exportReport(
                        context: context,
                        title: 'Operational Summary Report',
                        content: summary,
                        filename: filename,
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.onExport,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withValues(alpha: 0.95),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: accentColor.withValues(alpha: 0.15),
                  child: Icon(icon, color: accentColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.black87, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: onExport,
                icon: const Icon(Icons.file_download_rounded, size: 18),
                label: const Text('Export Report', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
