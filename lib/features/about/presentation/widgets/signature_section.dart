import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SignatureSection extends StatelessWidget {
  const SignatureSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Opacity(
          opacity: 0.1,
          child: Divider(color: theme.colorScheme.onSurface),
        ),
        const SizedBox(height: 50),
        Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: theme.brightness == Brightness.dark ? 0.04 : 0.02,
              child: Column(
                children: [
                  Text(
                    'IR',
                    style: TextStyle(
                      fontSize: 150,
                      height: 0.8,
                      fontWeight: FontWeight.w900,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 2
                        ..color = theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'LAB',
                    style: TextStyle(
                      fontSize: 150,
                      height: 0.8,
                      fontWeight: FontWeight.w900,
                      foreground: Paint()
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 2
                        ..color = theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Text(
                  'AboGM',
                  style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 12,
                    color: theme.colorScheme.onSurface,
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(
                      duration: 3.seconds,
                      color: theme.colorScheme.primary.withValues(alpha: 0.5),
                    ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'SEARCH ENGINE SIMULATOR CREATOR',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 40),
        Text(
          'IR EXPLORER v1.0.0',
          style: TextStyle(
            fontSize: 10,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
            letterSpacing: 6,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
