import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.collegeName,
                style: TextStyle(
                    color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
              Text(
                AppStrings.dashboardSubtitle,
                style: TextStyle(color: AppColors.gold, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: Colors.white70),
          tooltip: 'Sign out',
          onPressed: onLogout,
        ),
      ],
    );
  }
}
