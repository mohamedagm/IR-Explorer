import 'package:flutter/material.dart';

class LabStepperHeader extends StatelessWidget {
  final List<Map<String, dynamic>> steps;
  final int currentStep;
  final int highestStepExecuted;
  final bool isProcessing;
  final Function(int) onStepTap;

  const LabStepperHeader({
    super.key,
    required this.steps,
    required this.currentStep,
    required this.highestStepExecuted,
    required this.isProcessing,
    required this.onStepTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(steps.length, (index) {
            final isExecuted = index <= highestStepExecuted;
            final isActive = index == currentStep;
            final isLocked = isProcessing;

            Color color;
            if (isActive) {
              color = theme.colorScheme.primary;
            } else if (isExecuted) {
              color = theme.colorScheme.primary.withValues(alpha: 0.5);
            } else {
              color = theme.colorScheme.onSurface.withValues(alpha: 0.1);
            }

            return Expanded(
              child: GestureDetector(
                onTap: isLocked ? null : () => onStepTap(index),
                child: Row(
                  children: [
                    Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isActive
                                ? color.withValues(alpha: 0.2)
                                : Colors.transparent,
                            border: Border.all(
                              color: color,
                              width: isActive ? 2 : 1,
                            ),
                          ),
                          child: Icon(
                            steps[index]['icon'],
                            size: 18,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          steps[index]['name'],
                          style: TextStyle(
                            fontSize: 10,
                            color: color,
                            fontWeight: isActive
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                    if (index < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 1,
                          margin: const EdgeInsets.only(bottom: 18),
                          color: isExecuted
                              ? theme.colorScheme.primary.withValues(alpha: 0.3)
                              : theme.colorScheme.onSurface.withValues(alpha: 0.05),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
