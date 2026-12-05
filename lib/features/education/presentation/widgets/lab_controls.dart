import 'package:flutter/material.dart';

class LabControls extends StatelessWidget {
  final bool isIdle;
  final bool isProcessing;
  final bool isLastStep;
  final VoidCallback onStart;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onRunAll;
  final VoidCallback onExplore;

  const LabControls({
    super.key,
    required this.isIdle,
    required this.isProcessing,
    required this.isLastStep,
    required this.onStart,
    required this.onPrevious,
    required this.onNext,
    required this.onRunAll,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLastStep && !isProcessing)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.amberAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Indices are ready! Explore the internal data structures?',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onExplore,
                      child: const Text('EXPLORE'),
                    ),
                  ],
                ),
              ),
            ),
          Row(
            children: [
              if (isIdle)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('START LABORATORY'),
                  ),
                )
              else ...[
                // Prev
                OutlinedButton(
                  onPressed: isProcessing ? null : onPrevious,
                  style: OutlinedButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(16),
                  ),
                  child: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(width: 12),
                // Next
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (isLastStep || isProcessing) ? null : onNext,
                    icon: Icon(
                      isLastStep
                          ? Icons.check_circle_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(isLastStep ? 'COMPLETED' : 'NEXT STEP'),
                  ),
                ),
                const SizedBox(width: 12),
                // Run All
                if (!isLastStep)
                  OutlinedButton.icon(
                    onPressed: isProcessing ? null : onRunAll,
                    icon: const Icon(Icons.fast_forward_rounded),
                    label: const Text('RUN ALL'),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
