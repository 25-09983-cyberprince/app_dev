import 'package:flutter/material.dart';

/// Translucent rounded panel used for the login card.
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, this.maxWidth = 400});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSmall = constraints.maxWidth < 360;
            return Container(
              width: double.infinity,
              constraints: BoxConstraints(maxWidth: maxWidth),
              margin: EdgeInsets.all(isSmall ? 12 : 24),
              padding: EdgeInsets.all(isSmall ? 20 : 28),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white24, width: 1.5),
                boxShadow: const [
                  BoxShadow(color: Colors.black38, blurRadius: 15, offset: Offset(0, 8)),
                ],
              ),
              child: child,
            );
          },
        ),
      ),
    );
  }
}
