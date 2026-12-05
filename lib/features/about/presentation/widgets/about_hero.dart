import 'package:flutter/material.dart';
import 'package:ir_explorer/core/widgets/glowing_icon.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AboutHero extends StatelessWidget {
  const AboutHero({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverAppBar(
      expandedHeight: 400,
      backgroundColor: Colors.transparent,
      stretch: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const GlowingIcon(icon: Icons.auto_awesome, size: 140),
                const SizedBox(height: 32),
                Text(
                  'IR EXPLORER',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 5,
                    color: theme.colorScheme.onSurface,
                  ),
                ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: 8),
                Text(
                  'EXPLORE HOW SEARCH ENGINES THINK',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    letterSpacing: 4,
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(delay: 300.ms).shimmer(delay: 1000.ms),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
