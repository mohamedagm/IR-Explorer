import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GlowingIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double size;

  const GlowingIcon({
    super.key,
    required this.icon,
    this.color,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = color ?? Theme.of(context).colorScheme.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: size, color: themeColor)
            .animate(onPlay: (controller) => controller.repeat(reverse: true))
            .shimmer(duration: 2000.ms, color: themeColor.withValues(alpha: 0.5))
            .scale(
              begin: const Offset(1, 1),
              end: const Offset(1.15, 1.15),
              duration: 1500.ms,
              curve: Curves.easeInOut,
            ),
        const SizedBox(height: 8),
      ],
    );
  }
}
