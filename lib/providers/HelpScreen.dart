import 'package:fintrack_app/providers/SettingsScreen.dart';
import 'package:fintrack_app/theme/app_icon.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsSubpageScaffold(
      title: 'Help',
      subtitle: 'How budgets, goals, and tracking work.',
      child: SettingsGroupedCard(
        children: [
          _HelpTopic(
            icon: CupertinoIcons.creditcard,
            title: 'Budget',
            content:
                'Set monthly limits by category, get alerts as you approach them, '
                'and see where your money goes each month.',
          ),
          _HelpTopic(
            icon: CupertinoIcons.flag,
            title: 'Goals',
            content:
                'Create saving targets with amounts and deadlines. Track progress '
                'so you stay motivated.',
          ),
          _HelpTopic(
            icon: CupertinoIcons.doc_text,
            title: 'Expenses',
            content:
                'Log spending by category from the + menu. Your history on Home '
                'and Analytics stays up to date.',
          ),
          _HelpTopic(
            icon: CupertinoIcons.chart_bar,
            title: 'Analytics',
            showDivider: false,
            content:
                'Charts and summaries by week, month, or year help you spot trends '
                'and adjust your plan.',
          ),
        ],
      ),
    );
  }
}

class _HelpTopic extends StatelessWidget {
  const _HelpTopic({
    required this.icon,
    required this.title,
    required this.content,
    this.showDivider = true,
  });

  final IconData icon;
  final String title;
  final String content;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    final divider = Theme.of(context).dividerColor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            leading: AppIcon(icon, size: 24),
            title: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            iconColor: muted,
            collapsedIconColor: muted,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  content,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: muted,
                        height: 1.45,
                      ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: divider, indent: 16),
      ],
    );
  }
}