import 'package:fintrack_app/providers/theme.dart';
import 'package:fintrack_app/theme/money_format.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

Color goalCardBorderColor(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark
      ? Colors.white.withValues(alpha: 0.14)
      : Colors.black.withValues(alpha: 0.08);
}

Color goalAccentColor(String title) {
  const palette = [
    Color(0xFF005341),
    Color(0xFF1B6B52),
    Color(0xFF2E7D32),
    Color(0xFF43A047),
  ];
  return palette[title.hashCode.abs() % palette.length];
}

/// Original featured goal — half-circle arc with title and amounts in the center.
class FeaturedGoalArcCard extends StatelessWidget {
  const FeaturedGoalArcCard({
    super.key,
    required this.title,
    required this.saved,
    required this.target,
    required this.progress,
  });

  final String title;
  final double saved;
  final double target;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final arcBg = theme.colorScheme.surfaceContainerHighest;

    final border = goalCardBorderColor(context);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.transparent,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: CircularPercentIndicator(
            radius: 80,
            animationDuration: 1000,
            lineWidth: 12,
            percent: progress,
            animation: true,
            circularStrokeCap: CircularStrokeCap.round,
            backgroundColor: Colors.grey,
            progressColor: AppColors.brandGreen,
            arcType: ArcType.HALF,
            arcBackgroundColor: arcBg,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey, width: 1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      title,
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${MoneyFormat.cedi(saved)} / ${MoneyFormat.cedi(target)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${(progress * 100).round()}% Saved',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Single savings goal row — ring + amounts + bar (list, not grid).
class GoalSavingsTile extends StatelessWidget {
  const GoalSavingsTile({
    super.key,
    required this.title,
    required this.saved,
    required this.target,
    required this.progress,
  });

  final String title;
  final double saved;
  final double target;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);
    final border = goalCardBorderColor(context);
    final track =
        isDark ? Colors.grey.shade800 : Colors.grey.withValues(alpha: 0.2);
    final accent = goalAccentColor(title);
    final pct = (progress * 100).round();
    final remaining = (target - saved).clamp(0.0, target);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircularPercentIndicator(
            radius: 34,
            lineWidth: 6,
            percent: progress,
            animation: true,
            animationDuration: 700,
            circularStrokeCap: CircularStrokeCap.round,
            progressColor: accent,
            backgroundColor: track,
            center: Text(
              '$pct%',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${MoneyFormat.cedi(saved)} saved',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  remaining > 0
                      ? '${MoneyFormat.cedi(remaining)} to go · target ${MoneyFormat.cedi(target)}'
                      : 'Target ${MoneyFormat.cedi(target)} reached',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: muted,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: progress,
                    backgroundColor: track,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}