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
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxWidth: maxWidth),
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white24, width: 1.5),
            boxShadow: const [
              BoxShadow(color: Colors.black38, blurRadius: 15, offset: Offset(0, 8)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
