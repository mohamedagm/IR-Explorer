import 'package:flutter/material.dart';

enum SearchMode { booleanAnd, booleanOr, booleanNot, phrase, soundex }

class SearchModeSelector extends StatelessWidget {
  const SearchModeSelector({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final SearchMode mode;
  final ValueChanged<SearchMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.5,
              children: [
                _buildModeItem(
                  context,
                  SearchMode.booleanAnd,
                  'AND',
                  Icons.join_inner_rounded,
                ),
                _buildModeItem(
                  context,
                  SearchMode.booleanOr,
                  'OR',
                  Icons.join_full_rounded,
                ),
                _buildModeItem(
                  context,
                  SearchMode.booleanNot,
                  'NOT',
                  Icons.remove_circle_outline_rounded,
                ),
                _buildModeItem(
                  context,
                  SearchMode.phrase,
                  'PHRASE',
                  Icons.format_quote_rounded,
                ),
                _buildModeItem(
                  context,
                  SearchMode.soundex,
                  'SOUNDEX',
                  Icons.graphic_eq_rounded,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildModeItem(
    BuildContext context,
    SearchMode selectMode,
    String label,
    IconData icon,
  ) {
    final isSelected = mode == selectMode;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => onChanged(selectMode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : (isDark
                    ? theme.colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.3,
                      )
                    : theme.colorScheme.primary.withValues(alpha: 0.05)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.1),
          ),
          boxShadow: [
            if (isSelected && !isDark)
              BoxShadow(
                color: theme.colorScheme.primary.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
