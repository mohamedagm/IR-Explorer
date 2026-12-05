import 'package:flutter/material.dart';
import 'package:ir_explorer/core/ir/corpus_manager.dart';

class ResultCard extends StatelessWidget {
  final int docId;
  final String matchType;
  final List<String> highlightTerms;

  const ResultCard({
    super.key,
    required this.docId,
    required this.matchType,
    this.highlightTerms = const [],
  });

  @override
  Widget build(BuildContext context) {
    final text = CorpusManager.instance.corpus[docId] ?? 'No content found';
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark 
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {}, // Future details view
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.description_outlined, 
                            size: 16, 
                            color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'DOC #$docId',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          matchType.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildHighlightedText(context, text),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                        child: Icon(Icons.check_circle_outline_rounded, 
                          size: 14, 
                          color: theme.colorScheme.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Verified relevance via retrieval pipeline',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildHighlightedText(BuildContext context, String text) {
    final theme = Theme.of(context);
    final defaultStyle = theme.textTheme.bodyMedium?.copyWith(
      height: 1.6,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
    ) ?? const TextStyle();

    if (highlightTerms.isEmpty) {
      return Text(
        text,
        style: defaultStyle,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
      );
    }

    final termsPattern = highlightTerms.map(RegExp.escape).join('|');
    // Regex to match whole words containing any of the terms
    final regex = RegExp(r'\b\w*(' + termsPattern + r')\w*\b', caseSensitive: false);
    
    final matches = regex.allMatches(text);
    if (matches.isEmpty) {
      return Text(
        text,
        style: defaultStyle,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
      );
    }

    int currentIndex = 0;
    final List<TextSpan> spans = [];

    final highlightStyle = defaultStyle.copyWith(
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.bold,
    );

    for (final match in matches) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(text: text.substring(currentIndex, match.start)));
      }
      spans.add(TextSpan(
        text: text.substring(match.start, match.end),
        style: highlightStyle,
      ));
      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      spans.add(TextSpan(text: text.substring(currentIndex)));
    }

    return RichText(
      text: TextSpan(style: defaultStyle, children: spans),
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
    );
  }
}
