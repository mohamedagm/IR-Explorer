import 'package:flutter/material.dart';
import 'package:ir_explorer/features/search/presentation/widgets/result_card.dart';

class QueryResult extends StatelessWidget {
  const QueryResult({
    super.key, 
    required this.results, 
    this.isInitial = false,
    this.highlightTerms = const [],
  });

  final Set<int> results;
  final bool isInitial;
  final List<String> highlightTerms;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (results.isEmpty) {
      if (isInitial) {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.search_off_rounded,
                  size: 64,
                  color: theme.colorScheme.primary.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'No documents matched',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try adjusting your search terms or model',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final docId = results.elementAt(index);

            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 300 + (index * 50).clamp(0, 300)),
              curve: Curves.easeOutQuart,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: ResultCard(
                docId: docId,
                matchType: 'Match Found',
                highlightTerms: highlightTerms,
              ),
            );
          },
          childCount: results.length,
        ),
      ),
    );
  }
}
