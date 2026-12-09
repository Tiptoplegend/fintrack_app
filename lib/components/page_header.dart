import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Left-aligned title + short subtitle for tab screens.
class FintrackPageHeader extends StatelessWidget {
  const FintrackPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.padding,
    this.includeStatusBarInset = true,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;
  /// When true, adds status-bar / notch inset (use with [SafeArea] top: false).
  final bool includeStatusBarInset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);

    final base = padding ?? const EdgeInsets.fromLTRB(20, 12, 20, 12);
    final resolved = base.resolve(Directionality.of(context));
    final topInset =
        includeStatusBarInset ? MediaQuery.paddingOf(context).top : 0.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        resolved.left,
        resolved.top + topInset,
        resolved.right,
        resolved.bottom,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.headlineMedium?.copyWith(
                    fontSize: 22,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.bodySmall?.copyWith(
                    color: muted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Month / week period picker.
class PeriodNavigator extends StatelessWidget {
  const PeriodNavigator({
    super.key,
    required this.primaryLabel,
    this.secondaryLabel,
    required this.onPrevious,
    required this.onNext,
    this.margin,
  });

  final String primaryLabel;
  final String? secondaryLabel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE5E7EB);
    final fill = isDark ? const Color(0xFF1A1F1C) : const Color(0xFFF9FAFB);

    return Container(
      margin: margin ?? const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          _NavButton(icon: CupertinoIcons.chevron_left, onTap: onPrevious),
          Expanded(
            child: Column(
              children: [
                if (secondaryLabel != null) ...[
                  Text(
                    secondaryLabel!,
                    style: theme.labelMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.45),
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  primaryLabel,
                  textAlign: TextAlign.center,
                  style: theme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          _NavButton(icon: CupertinoIcons.chevron_right, onTap: onNext),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 24),
        ),
      ),
    );
  }
}