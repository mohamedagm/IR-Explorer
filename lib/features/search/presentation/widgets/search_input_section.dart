import 'package:flutter/material.dart';
import 'package:ir_explorer/core/widgets/section_header.dart';

import 'package:ir_explorer/features/search/presentation/widgets/drop_down_button.dart'; // For SearchMode

class SearchInputSection extends StatelessWidget {
  final TextEditingController queryController;
  final TextEditingController? excludeController;
  final String queryHint;
  final bool showExcludeField;
  final VoidCallback onSearch;
  final Function(String) onExampleTap;
  final VoidCallback onChanged;
  final SearchMode currentMode;
  final ValueChanged<SearchMode> onModeChanged;

  const SearchInputSection({
    super.key,
    required this.queryController,
    this.excludeController,
    required this.queryHint,
    required this.showExcludeField,
    required this.onSearch,
    required this.onExampleTap,
    required this.onChanged,
    required this.currentMode,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SectionHeader(title: 'SEARCH QUERY'),
            _buildCompactModePicker(context),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: queryController,
          onSubmitted: (_) => onSearch(),
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: queryHint,
            prefixIcon: Icon(Icons.search_rounded, color: theme.colorScheme.primary),
            suffixIcon: queryController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 20),
                    onPressed: () {
                      queryController.clear();
                      onChanged();
                    },
                  )
                : null,
          ),
          onChanged: (val) => onChanged(),
        ),
        if (showExcludeField && excludeController != null) ...[
          const SizedBox(height: 16),
          TextField(
            controller: excludeController,
            style: const TextStyle(fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Exclude terms (e.g. apple)',
              labelText: 'EXCLUDE TERMS',
              labelStyle: TextStyle(
                fontSize: 10,
                letterSpacing: 1,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary.withValues(alpha: 0.7),
              ),
              prefixIcon: const Icon(Icons.block_rounded, size: 20),
            ),
          ),
        ],

      ],
    );
  }

  Widget _buildCompactModePicker(BuildContext context) {
    final theme = Theme.of(context);

    return PopupMenuButton<SearchMode>(
      initialValue: currentMode,
      onSelected: onModeChanged,
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_getModeIcon(currentMode), size: 14, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              _getModeLabel(currentMode),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
                letterSpacing: 0.5,
              ),
            ),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
      ),
      itemBuilder: (context) => [
        _buildPopupItem(context, SearchMode.booleanAnd, 'AND', Icons.join_inner_rounded),
        _buildPopupItem(context, SearchMode.booleanOr, 'OR', Icons.join_full_rounded),
        _buildPopupItem(context, SearchMode.booleanNot, 'NOT', Icons.remove_circle_outline_rounded),
        _buildPopupItem(context, SearchMode.phrase, 'PHRASE', Icons.format_quote_rounded),
        _buildPopupItem(context, SearchMode.soundex, 'SOUNDEX', Icons.graphic_eq_rounded),
      ],
    );
  }

  PopupMenuItem<SearchMode> _buildPopupItem(BuildContext context, SearchMode mode, String label, IconData icon) {
    final theme = Theme.of(context);
    final isSelected = currentMode == mode;
    return PopupMenuItem(
      value: mode,
      child: Row(
        children: [
          Icon(icon, size: 18, color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface,
            ),
          ),
          if (isSelected) ...[
            const Spacer(),
            Icon(Icons.check_circle, size: 16, color: theme.colorScheme.primary),
          ],
        ],
      ),
    );
  }

  IconData _getModeIcon(SearchMode mode) {
    switch (mode) {
      case SearchMode.booleanAnd: return Icons.join_inner_rounded;
      case SearchMode.booleanOr: return Icons.join_full_rounded;
      case SearchMode.booleanNot: return Icons.remove_circle_outline_rounded;
      case SearchMode.phrase: return Icons.format_quote_rounded;
      case SearchMode.soundex: return Icons.graphic_eq_rounded;
    }
  }

  String _getModeLabel(SearchMode mode) {
    switch (mode) {
      case SearchMode.booleanAnd: return 'AND';
      case SearchMode.booleanOr: return 'OR';
      case SearchMode.booleanNot: return 'NOT';
      case SearchMode.phrase: return 'PHRASE';
      case SearchMode.soundex: return 'SOUNDEX';
    }
  }
}
