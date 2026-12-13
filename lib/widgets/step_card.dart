import 'package:flutter/material.dart';
import '../core/colors.dart';
import '../core/theme.dart';

enum StepStatus { done, current, next }

class StepCard extends StatelessWidget {
  const StepCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final StepStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isCurrent = status == StepStatus.current;

    return Material(
      color: isCurrent ? colors.highlight.withOpacity(0.28) : colors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(
              color: isCurrent ? colors.accent : colors.border,
              width: isCurrent ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              _StatusMarker(status: status),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'NotoSansTelugu',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: 'NotoSansTelugu',
                        fontSize: 13,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusMarker extends StatelessWidget {
  const _StatusMarker({required this.status});

  final StepStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    switch (status) {
      case StepStatus.done:
        return Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: colors.accent,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check, size: 16, color: colors.onAccent),
        );
      case StepStatus.current:
        return Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: colors.accent.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: colors.accent, width: 2),
          ),
          child: Center(
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      case StepStatus.next:
        return Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.border, width: 2),
          ),
        );
    }
  }
}
