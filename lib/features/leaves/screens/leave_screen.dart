import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_saver.dart';
import '../../../core/widgets/app_toast.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/app_user.dart';
import '../../reports/data/report_generator.dart';
import '../../schedules/controllers/schedule_controller.dart';
import '../controllers/leave_controller.dart';
import '../models/leave_request.dart';
import '../widgets/leave_card.dart';

class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
  Future<void> _assign(BuildContext context, LeaveRequest leave) async {
    final controller = context.read<LeaveController>();
    final candidates = controller.faculty.where((f) => f.name != leave.facultyName).toList();

    final picked = await showDialog<FacultyOption>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Assign substitute'),
        children: [
          for (final f in candidates)
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, f), child: Text(f.name)),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;

    final error = await controller.assignSubstitute(leave, picked);
    if (!context.mounted) return;
    if (error != null) {
      AppToast.error(context, error);
    } else {
      AppToast.success(context, '${picked.name} will cover for ${leave.facultyName}.');
    }
  }

  Future<void> _approve(BuildContext context, LeaveRequest leave) async {
    final controller = context.read<LeaveController>();
    final error = await controller.approveLeave(leave);
    if (!context.mounted) return;
    context.read<ScheduleController>().load(silent: true);
    if (error != null) {
      AppToast.error(context, error);
    } else {
      AppToast.success(context, 'Leave application approved and added to schedule.');
    }
  }

  Future<void> _reject(BuildContext context, LeaveRequest leave) async {
    final controller = context.read<LeaveController>();
    final error = await controller.rejectLeave(leave);
    if (!context.mounted) return;
    if (error != null) {
      AppToast.error(context, error);
    } else {
      AppToast.warning(context, 'Leave application rejected.');
    }
  }

  void _exportLeaves(BuildContext context) {
    final user = context.read<AuthController>().user;
    final isAdmin = user?.role == UserRole.admin;
    final leaves = context.read<LeaveController>().leaves;
    final csv = ReportGenerator.generateLeaveCsv(
      leaves: leaves,
      user: user,
      isAdmin: isAdmin,
    );
    final dateStr = DateTime.now().toString().substring(0, 10);
    final filename = isAdmin
        ? 'Master_Leaves_Report_$dateStr.csv'
        : 'Faculty_Leaves_${user?.name.replaceAll(" ", "_")}_$dateStr.csv';

    downloadCsvFile(csv, filename);
    AppToast.success(context, 'Leave tracker report exported as "$filename"');
  }

  void _applyLeave(BuildContext context) {
    final titleController = TextEditingController();
    final startController = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
    final endController = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Apply for Leave'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Reason / Title (e.g. Medical Leave)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: startController,
              decoration: const InputDecoration(labelText: 'Start Date (YYYY-MM-DD)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: endController,
              decoration: const InputDecoration(labelText: 'End Date (YYYY-MM-DD)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final title = titleController.text.trim();
              final start = startController.text.trim();
              final end = endController.text.trim();
              if (title.isEmpty || start.isEmpty || end.isEmpty) return;
              Navigator.pop(ctx);

              final error = await context.read<LeaveController>().applyLeave(title, start, end);
              if (!context.mounted) return;
              if (error != null) {
                AppToast.error(context, error);
              } else {
                AppToast.success(context, 'Leave application submitted successfully.');
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leaves = context.watch<LeaveController>().leaves;
    final isAdmin =
        context.select<AuthController, bool>((a) => a.user?.role == UserRole.admin);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            const Text('Leave Management Tracker',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.gold,
                    side: const BorderSide(color: AppColors.gold),
                  ),
                  onPressed: () => _exportLeaves(context),
                  icon: const Icon(Icons.file_download_rounded, size: 18),
                  label: const Text('Export CSV'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.blue),
                  onPressed: () => _applyLeave(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Apply Leave'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: leaves.isEmpty
              ? const Center(
                  child: Text('No ongoing leave files detected.',
                      style: TextStyle(color: Colors.white70)))
              : ListView.builder(
                  itemCount: leaves.length,
                  itemBuilder: (context, i) => LeaveCard(
                    leave: leaves[i],
                    canManage: isAdmin,
                    onAssign: () => _assign(context, leaves[i]),
                    onApprove: () => _approve(context, leaves[i]),
                    onReject: () => _reject(context, leaves[i]),
                  ),
                ),
        ),
      ],
    );
  }
}
