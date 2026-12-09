import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack_app/database.dart';
import 'package:fintrack_app/providers/theme.dart';
import 'package:fintrack_app/theme/category_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Future<void> showTransactionDetailSheet(
  BuildContext context,
  DocumentSnapshot document,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TransactionDetailSheet(document: document),
  );
}

class _TransactionDetailSheet extends StatelessWidget {
  const _TransactionDetailSheet({required this.document});

  final DocumentSnapshot document;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  IconData _categoryIcon(Map<String, dynamic> data) {
    final code = data['icon'];
    if (code is int) {
      return IconData(
        code,
        fontFamily: 'CupertinoIcons',
        fontPackage: 'cupertino_icons',
      );
    }
    final name = data['category']?.toString().toLowerCase() ?? '';
    if (name.contains('food')) return CategoryIcons.food;
    if (name.contains('transport')) return CategoryIcons.transportation;
    if (name.contains('entertain')) return CategoryIcons.entertainment;
    if (name.contains('utilit')) return CategoryIcons.utilities;
    if (name.contains('shop')) return CategoryIcons.shopping;
    if (name.contains('goal') || name.contains('saving')) {
      return CategoryIcons.savings;
    }
    return CategoryIcons.generic;
  }

  bool _readBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }

  String _formatAmount(String raw) {
    final v = double.tryParse(raw);
    if (v == null) return raw;
    if ((v * 100).round() == (v.round() * 100)) {
      return NumberFormat('#,##0.##').format(v);
    }
    return NumberFormat('#,##0.00').format(v);
  }

  @override
  Widget build(BuildContext context) {
    final data = document.data() as Map<String, dynamic>? ?? {};
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.52);
    final surface = isDark ? AppColors.darkCard : const Color(0xFFF4F6F5);
    final hairline = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    final category = data['category']?.toString() ?? 'Expense';
    final amount = _formatAmount(data['amount']?.toString() ?? '0');
    final notes = data['notes']?.toString().trim() ?? '';
    final linkedBudget = _readBool(data['linktobudget']);
    final goalTitle = data['linktogoal']?.toString();
    final hasGoal = goalTitle != null && goalTitle.isNotEmpty;
    final month = (data['Month'] as num?)?.toInt() ?? DateTime.now().month;
    final year = (data['Year'] as num?)?.toInt() ?? DateTime.now().year;
    final timestamp = data['date'] as Timestamp?;
    final date = timestamp?.toDate() ?? DateTime.now();
    final monthShort =
        month >= 1 && month <= 12 ? _months[month - 1] : '$month';

    final safeBottom = MediaQuery.paddingOf(context).bottom;

    final hasExtra =
        linkedBudget || hasGoal || notes.isNotEmpty;
    final sheetFraction = hasExtra ? 0.48 : 0.4;

    return DraggableScrollableSheet(
      initialChildSize: sheetFraction,
      minChildSize: 0.36,
      maxChildSize: 0.72,
      expand: false,
      builder: (context, scrollController) {
        return Material(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.fromLTRB(0, 6, 0, 12 + safeBottom),
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                child: Row(
                  children: [
                    const Expanded(child: _DragHandle()),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        CupertinoIcons.xmark_circle_fill,
                        color: muted,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _ReceiptHero(
                  category: category,
                  icon: _categoryIcon(data),
                  amount: amount,
                  date: date,
                  muted: muted,
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: _MetaCell(
                                label: 'Budget month',
                                value: '$monthShort $year',
                                muted: muted,
                              ),
                            ),
                            Container(width: 1, height: 36, color: hairline),
                            Expanded(
                              child: _MetaCell(
                                label: 'Budget',
                                value: linkedBudget ? 'Tracked' : 'No budget',
                                valueColor: linkedBudget
                                    ? AppColors.brandGreen
                                    : muted.withValues(alpha: 0.85),
                                muted: muted,
                                align: TextAlign.center,
                              ),
                            ),
                            Container(width: 1, height: 36, color: hairline),
                            Expanded(
                              child: _MetaCell(
                                label: 'Goal',
                                value: hasGoal ? 'Linked' : 'No goal',
                                valueColor: hasGoal
                                    ? AppColors.brandGreen
                                    : muted.withValues(alpha: 0.85),
                                muted: muted,
                                align: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (linkedBudget)
                        FutureBuilder<Map<String, dynamic>?>(
                          future: Budgetservice().budgetForCategory(
                            category: category,
                            month: month,
                            year: year,
                          ),
                          builder: (context, snap) {
                            return _BudgetInset(
                              loading: snap.connectionState ==
                                  ConnectionState.waiting,
                              budget: snap.data,
                              muted: muted,
                              hairline: hairline,
                              isDark: isDark,
                            );
                          },
                        ),
                      if (hasGoal) ...[
                        Divider(height: 1, color: hairline),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                          child: Row(
                            children: [
                              Icon(
                                CupertinoIcons.flag_fill,
                                size: 18,
                                color: AppColors.brandGreen.withValues(
                                  alpha: 0.9,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  goalTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (notes.isNotEmpty) ...[
                        Divider(height: 1, color: hairline),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 3,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.brandDark.withValues(
                                    alpha: 0.35,
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  notes,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.45,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.82),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .onSurface
              .withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _ReceiptHero extends StatelessWidget {
  const _ReceiptHero({
    required this.category,
    required this.icon,
    required this.amount,
    required this.date,
    required this.muted,
    required this.isDark,
  });

  final String category;
  final IconData icon;
  final String amount;
  final DateTime date;
  final Color muted;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.brandGreen.withValues(alpha: 0.15)
                : AppColors.brandDark.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.brandDark),
              const SizedBox(width: 6),
              Text(
                category,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'GHC',
          style: theme.textTheme.labelMedium?.copyWith(
            color: muted,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -1.5,
            height: 1,
            color: const Color(0xFFC62828),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 10),
        _DottedRule(color: muted.withValues(alpha: 0.35)),
        const SizedBox(height: 8),
        Text(
          DateFormat('EEE · MMM d, yyyy · hh:mm a').format(date),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: muted,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _DottedRule extends StatelessWidget {
  const _DottedRule({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dotW = 4.0;
        const gap = 6.0;
        final count =
            (constraints.maxWidth / (dotW + gap)).floor().clamp(8, 40);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Container(
                width: dotW,
                height: 1,
                color: color,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _MetaCell extends StatelessWidget {
  const _MetaCell({
    required this.label,
    required this.value,
    required this.muted,
    this.valueColor,
    this.align = TextAlign.start,
  });

  final String label;
  final String value;
  final Color muted;
  final Color? valueColor;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: align == TextAlign.end
          ? CrossAxisAlignment.end
          : align == TextAlign.center
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textAlign: align,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11,
            color: muted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          textAlign: align,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _BudgetInset extends StatelessWidget {
  const _BudgetInset({
    required this.loading,
    required this.budget,
    required this.muted,
    required this.hairline,
    required this.isDark,
  });

  final bool loading;
  final Map<String, dynamic>? budget;
  final Color muted;
  final Color hairline;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (loading) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        child: LinearProgressIndicator(
          minHeight: 2,
          borderRadius: BorderRadius.circular(1),
          color: AppColors.brandGreen.withValues(alpha: 0.6),
        ),
      );
    }

    final limit = budget?['amount']?.toString();
    final cycle = budget?['cycle']?.toString() ?? 'Monthly';

    if (limit == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        child: Text(
          'No budget plan for this category yet.',
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.black.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: hairline),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Category limit',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'GHC $limit',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.brandGreen.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                cycle,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.brandDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}