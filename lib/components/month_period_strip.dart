import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Month picker with year chip, arrows, Today, and horizontal month pills.
class MonthPeriodStrip extends StatefulWidget {
  const MonthPeriodStrip({
    super.key,
    required this.monthIndex,
    required this.year,
    required this.monthNames,
    required this.onMonthSelected,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final int monthIndex;
  final int year;
  final List<String> monthNames;
  final ValueChanged<int> onMonthSelected;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  @override
  State<MonthPeriodStrip> createState() => _MonthPeriodStripState();
}

class _MonthPeriodStripState extends State<MonthPeriodStrip> {
  late ScrollController _scrollController;

  static const _brandGreen = Color(0xFF43A047);
  static const _shortMonths = [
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

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
  }

  @override
  void didUpdateWidget(covariant MonthPeriodStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.monthIndex != widget.monthIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
    }
  }

  void _scrollToSelected() {
    if (!_scrollController.hasClients) return;
    final offset = (widget.monthIndex * 58.0).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pillFill = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF3F4F6);
    final pillBorder = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xFFE5E7EB);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: pillFill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: pillBorder),
                ),
                child: Text(
                  '${widget.year}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _RoundIconButton(
                      icon: CupertinoIcons.chevron_left,
                      onTap: widget.onPrevious,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.monthNames[widget.monthIndex],
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    _RoundIconButton(
                      icon: CupertinoIcons.chevron_right,
                      onTap: widget.onNext,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: widget.onToday,
                style: TextButton.styleFrom(
                  foregroundColor: _brandGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text('Today'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 68,
            child: ListView.separated(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              itemCount: 12,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final selected = index == widget.monthIndex;
                return _PeriodPill(
                  topLabel: '${index + 1}',
                  bottomLabel: _shortMonths[index],
                  selected: selected,
                  onTap: () => widget.onMonthSelected(index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Week strip: All + seven days (Analytics weekly view).
class WeekPeriodStrip extends StatelessWidget {
  const WeekPeriodStrip({
    super.key,
    required this.weekStart,
    required this.primaryLabel,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    this.selectedDay,
    this.onDaySelected,
  });

  final DateTime weekStart;
  final String primaryLabel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final DateTime? selectedDay;
  final ValueChanged<DateTime?>? onDaySelected;

  static const _brandGreen = Color(0xFF43A047);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pillFill = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF3F4F6);
    final pillBorder = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : const Color(0xFFE5E7EB);
    final allSelected = selectedDay == null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: pillFill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: pillBorder),
                ),
                child: Text(
                  '${weekStart.year}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _RoundIconButton(
                      icon: CupertinoIcons.chevron_left,
                      onTap: onPrevious,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        primaryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _RoundIconButton(
                      icon: CupertinoIcons.chevron_right,
                      onTap: onNext,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onToday,
                style: TextButton.styleFrom(foregroundColor: _brandGreen),
                child: const Text('Today'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 68,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 8,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _PeriodPill(
                    topLabel: 'All',
                    bottomLabel: 'Week',
                    selected: allSelected,
                    onTap: () => onDaySelected?.call(null),
                  );
                }
                final day = weekStart.add(Duration(days: index - 1));
                final weekday = DateFormat('EEE').format(day);
                final selected = selectedDay != null &&
                    selectedDay!.year == day.year &&
                    selectedDay!.month == day.month &&
                    selectedDay!.day == day.day;
                return _PeriodPill(
                  topLabel: '${day.day}',
                  bottomLabel: weekday,
                  selected: selected,
                  onTap: () => onDaySelected?.call(day),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({
    required this.topLabel,
    required this.bottomLabel,
    required this.selected,
    required this.onTap,
  });

  final String topLabel;
  final String bottomLabel;
  final bool selected;
  final VoidCallback onTap;

  static const _brandGreen = Color(0xFF43A047);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final idleFill = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF9FAFB);
    final idleBorder = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE5E7EB);

    return Material(
      color: selected ? _brandGreen : idleFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? _brandGreen : idleBorder,
          width: selected ? 0 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 52,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                topLabel,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white
                      : theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                bottomLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.9)
                      : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 22),
        ),
      ),
    );
  }
}