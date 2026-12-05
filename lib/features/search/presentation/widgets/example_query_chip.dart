import 'package:flutter/material.dart';

class ExampleQueryChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const ExampleQueryChip({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label),
        onPressed: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
        backgroundColor: isDark
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.1)
            : theme.colorScheme.primary.withValues(alpha: 0.05),
        side: BorderSide(
          color: isDark
              ? theme.colorScheme.onSurface.withValues(alpha: 0.1)
              : theme.colorScheme.primary.withValues(alpha: 0.2),
        ),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: isDark ? FontWeight.normal : FontWeight.w500,
          color: isDark
              ? theme.colorScheme.onSurface.withValues(alpha: 0.7)
              : theme.colorScheme.primary.withValues(alpha: 0.9),
        ),
      ),
    );
  }
}
