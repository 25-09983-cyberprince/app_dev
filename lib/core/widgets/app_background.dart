import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Wallpaper + blue tint layer shown behind every screen.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.blue, // fallback if the image is missing
            image: DecorationImage(
              image: const AssetImage('assets/images/canossa_wallpaper.jpg'),
              fit: BoxFit.cover,
              onError: (_, __) {},
            ),
          ),
        ),
        Container(color: AppColors.blue.withValues(alpha: 0.55)),
        child,
      ],
    );
  }
}
