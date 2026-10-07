import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/app_user.dart';
import '../controllers/leave_controller.dart';
import '../models/leave_request.dart';
import '../widgets/leave_card.dart';

class LeaveScreen extends StatelessWidget {
  const LeaveScreen({super.key});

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? '${picked.name} will cover for ${leave.facultyName}.')),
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
        const Text('Leave Management Tracker',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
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
                    canAssign: isAdmin,
                    onAssign: () => _assign(context, leaves[i]),
                  ),
                ),
        ),
      ],
    );
  }
}
