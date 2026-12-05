import 'package:flutter/material.dart';
import 'about_common.dart';

class TechPillarsSection extends StatelessWidget {
  const TechPillarsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        const ModernHeadline(text: 'CORE ARTIFACTS'),
        const SizedBox(height: 40),
        LegendaryPillar(
          index: 0,
          title: 'INVERTED INDEX',
          subtitle: 'FAST TERM LOOKUP',
          desc: 'Maps each term to its posting list of document IDs, enabling efficient Boolean retrieval.',
          icon: Icons.grid_view_rounded,
          accent: theme.colorScheme.primary,
        ),
        const SizedBox(height: 20),
        LegendaryPillar(
          index: 1,
          title: 'PHONETIC ENGINE',
          subtitle: 'SOUNDEX ACCURACY',
          desc: 'Encodes words using Soundex to retrieve similar-sounding terms, supporting spelling variations.',
          icon: Icons.voice_over_off_rounded,
          accent: isDark ? Colors.amberAccent : Colors.orange.shade700,
        ),
        const SizedBox(height: 20),
        LegendaryPillar(
          index: 2,
          title: 'POSITIONAL LOGIC',
          subtitle: 'PHRASE RETRIEVAL',
          desc: 'Stores exact term positions to support phrase queries and verify word adjacency.',
          icon: Icons.scatter_plot_rounded,
          accent: isDark ? Colors.cyanAccent : Colors.teal.shade700,
        ),
      ],
    );
  }
}
