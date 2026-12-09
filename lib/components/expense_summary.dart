import 'package:fintrack_app/Data/expense_data.dart';
import 'package:fintrack_app/Datetime/date_time_helper.dart';
import 'package:fintrack_app/bar%20Graph/bar_graph.dart';
import 'package:fintrack_app/components/month_period_strip.dart';
import 'package:fintrack_app/components/page_header.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ExpenseSummary extends StatefulWidget {
  final DateTime startOfweek;
  const ExpenseSummary({
    super.key,
    required this.startOfweek,
  });

  @override
  _ExpenseSummaryState createState() => _ExpenseSummaryState();
}

class _ExpenseSummaryState extends State<ExpenseSummary> {
  late DateTime _currentWeekStart;
  String _selectedFilter = 'Weekly';
  DateTime? _currentMonthStart;
  bool _showFirstHalf = true;
  int? _currentYearStart; // New: Tracks start year of 5-year period
  @override
  void initState() {
    super.initState();
    _currentWeekStart = widget.startOfweek;
    _currentMonthStart = DateTime(DateTime.now().year, DateTime.now().month, 1);
    _currentYearStart =
        DateTime.now().year - 2; // Center 5-year period (e.g., 2023 in 2025)
  }

  bool _weekSyncedToProvider = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_weekSyncedToProvider) return;
    _weekSyncedToProvider = true;
    final weekStart = _currentWeekStart;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ExpenseData>().setAnalyticsWeekStart(weekStart);
    });
  }

  ({String amount, String caption}) _weeklyAmountLabel(ExpenseData value) {
    final day = value.analyticsSelectedDay;
    if (day != null) {
      final key = convertDateTimeToString(day);
      final amt = value.calculateDailyExpenseSummary()[key] ?? 0;
      return (
        amount: 'GHC ${amt.toStringAsFixed(2)}',
        caption: 'Daily total',
      );
    }
    return (
      amount: 'GHC ${value.calculateWeekTotal(_currentWeekStart)}',
      caption: 'Weekly total',
    );
  }

  int? _weeklyHighlightBarIndex(ExpenseData value) {
    final day = value.analyticsSelectedDay;
    if (day == null) return null;
    final start = DateTime(
      _currentWeekStart.year,
      _currentWeekStart.month,
      _currentWeekStart.day,
    );
    final sel = DateTime(day.year, day.month, day.day);
    final index = sel.difference(start).inDays;
    if (index < 0 || index > 6) return null;
    return index;
  }

  double calculateWeeklyMax(
      ExpenseData value,
      String sunday,
      String monday,
      String tuesday,
      String wednesday,
      String thursday,
      String friday,
      String saturday) {
    double max = 100;
    List<double> values = [
      value.calculateDailyExpenseSummary()[sunday] ?? 0,
      value.calculateDailyExpenseSummary()[monday] ?? 0,
      value.calculateDailyExpenseSummary()[tuesday] ?? 0,
      value.calculateDailyExpenseSummary()[wednesday] ?? 0,
      value.calculateDailyExpenseSummary()[thursday] ?? 0,
      value.calculateDailyExpenseSummary()[friday] ?? 0,
      value.calculateDailyExpenseSummary()[saturday] ?? 0,
    ];
    values.sort();
    max = values.last * 1.1;
    return max == 0 ? 100 : max;
  }

  double calculateMonthTotal(ExpenseData value, int year, int month) {
    double total = 0;
    DateTime startOfMonth = DateTime(year, month, 1);
    DateTime endOfMonth =
        DateTime(year, month + 1, 1).subtract(const Duration(days: 1));
    for (var expense in value.getExpenseList()) {
      if (expense.expenseDate
              .isAfter(startOfMonth.subtract(const Duration(days: 1))) &&
          expense.expenseDate
              .isBefore(endOfMonth.add(const Duration(days: 1)))) {
        total += expense.expenseAmount;
      }
    }
    return total;
  }

  double calculateMonthlyMax(ExpenseData value, int year, bool firstHalf) {
    double max = 100;
    List<double> values = [];
    int startMonth = firstHalf ? 1 : 7;
    int endMonth = firstHalf ? 6 : 12;
    for (int month = startMonth; month <= endMonth; month++) {
      double total = calculateMonthTotal(value, year, month);
      values.add(total);
    }
    values.sort();
    max = values.last * 1.1;
    return max == 0 ? 100 : max;
  }

  double calculateHalfYearTotal(ExpenseData value, int year, bool firstHalf) {
    double total = 0;
    int startMonth = firstHalf ? 1 : 7;
    int endMonth = firstHalf ? 6 : 12;
    for (int month = startMonth; month <= endMonth; month++) {
      total += calculateMonthTotal(value, year, month);
    }
    return total;
  }

  double calculateFiveYearTotal(ExpenseData value, int startYear) {
    double total = 0;
    for (int year = startYear; year < startYear + 5; year++) {
      total += value.calculateYearTotal(year);
    }
    return total;
  }

  double calculateFiveYearMax(ExpenseData value, int startYear) {
    double max = 100;
    List<double> values = [];
    for (int year = startYear; year < startYear + 5; year++) {
      values.add(value.calculateYearTotal(year));
    }
    values.sort();
    max = values.last * 1.1;
    return max == 0 ? 100 : max;
  }

  String getWeekRange(DateTime startDate) {
    DateTime endDate = startDate.add(const Duration(days: 6));
    return "${startDate.day} ${_getMonthName(startDate.month)} - ${endDate.day} ${_getMonthName(endDate.month)} ${endDate.year}";
  }

  String getMonthRange(bool firstHalf) {
    return firstHalf
        ? "Jan - Jun ${_currentMonthStart!.year}"
        : "Jul - Dec ${_currentMonthStart!.year}";
  }

  String getYearRange(int startYear) {
    return "$startYear - ${startYear + 4}";
  }

  void _applyPeriodFilter(String newValue) {
    final expenseData = context.read<ExpenseData>();
    setState(() {
      _selectedFilter = newValue;
      expenseData.setAnalyticsPeriodFilterActive(_selectedFilter == 'Weekly');
      if (_selectedFilter == 'Weekly') {
        _currentWeekStart =
            DateTime.now().subtract(Duration(days: DateTime.now().weekday % 7));
        expenseData.setAnalyticsWeekStart(_currentWeekStart);
      } else if (_selectedFilter == 'Monthly') {
        _showFirstHalf = true;
        _currentMonthStart = DateTime(DateTime.now().year, 1, 1);
      } else if (_selectedFilter == 'Yearly') {
        _currentYearStart = DateTime.now().year - 2;
      }
    });
  }

  void _showPeriodFilterSheet(BuildContext context) {
    const options = [
      ('Weekly', CupertinoIcons.calendar, 'Daily bars for the current week'),
      ('Monthly', CupertinoIcons.calendar_today, 'Six months at a time'),
      ('Yearly', CupertinoIcons.chart_bar_alt_fill, 'Five-year overview'),
    ];

    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Chart period',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(CupertinoIcons.xmark),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                for (final option in options)
                  ListTile(
                    leading: Icon(
                      option.$2,
                      color: _selectedFilter == option.$1
                          ? const Color(0xFF43A047)
                          : theme.colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
                    title: Text(
                      option.$1,
                      style: TextStyle(
                        fontWeight: _selectedFilter == option.$1
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      option.$3,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                    trailing: _selectedFilter == option.$1
                        ? const Icon(
                            CupertinoIcons.check_mark_circled_solid,
                            color: Color(0xFF43A047),
                          )
                        : null,
                    onTap: () {
                      _applyPeriodFilter(option.$1);
                      Navigator.pop(sheetContext);
                    },
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getMonthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    String sunday = convertDateTimeToString(_currentWeekStart);
    String monday =
        convertDateTimeToString(_currentWeekStart.add(const Duration(days: 1)));
    String tuesday =
        convertDateTimeToString(_currentWeekStart.add(const Duration(days: 2)));
    String wednesday =
        convertDateTimeToString(_currentWeekStart.add(const Duration(days: 3)));
    String thursday =
        convertDateTimeToString(_currentWeekStart.add(const Duration(days: 4)));
    String friday =
        convertDateTimeToString(_currentWeekStart.add(const Duration(days: 5)));
    String saturday =
        convertDateTimeToString(_currentWeekStart.add(const Duration(days: 6)));

    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Consumer<ExpenseData>(
      builder: (context, value, child) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 20, top: 4, left: 20, bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedFilter == 'Weekly'
                          ? _weeklyAmountLabel(value).amount
                          : _selectedFilter == 'Monthly'
                              ? 'GHC ${calculateHalfYearTotal(value, _currentMonthStart!.year, _showFirstHalf).toStringAsFixed(2)}'
                              : 'GHC ${calculateFiveYearTotal(value, _currentYearStart!).toStringAsFixed(2)}',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 22,
                      ),
                    ),
                    Text(
                      _selectedFilter == 'Weekly'
                          ? _weeklyAmountLabel(value).caption
                          : _selectedFilter == 'Monthly'
                              ? 'Monthly total'
                              : '5-year total',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
                _PeriodFilterChip(
                  selected: _selectedFilter,
                  isDark: isDarkMode,
                  onTap: () => _showPeriodFilterSheet(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (_selectedFilter == 'Weekly')
            WeekPeriodStrip(
              weekStart: _currentWeekStart,
              primaryLabel: getWeekRange(_currentWeekStart),
              selectedDay: value.analyticsSelectedDay,
              onDaySelected: (day) => value.setAnalyticsSelectedDay(day),
              onPrevious: () {
                setState(() {
                  _currentWeekStart =
                      _currentWeekStart.subtract(const Duration(days: 7));
                });
                value.setAnalyticsWeekStart(_currentWeekStart);
              },
              onNext: () {
                setState(() {
                  _currentWeekStart =
                      _currentWeekStart.add(const Duration(days: 7));
                });
                value.setAnalyticsWeekStart(_currentWeekStart);
              },
              onToday: () {
                setState(() {
                  _currentWeekStart = DateTime.now().subtract(
                    Duration(days: DateTime.now().weekday % 7),
                  );
                });
                value.setAnalyticsWeekStart(_currentWeekStart);
              },
            )
          else
            PeriodNavigator(
              secondaryLabel: _selectedFilter == 'Monthly' ? 'Period' : 'Years',
              primaryLabel: _selectedFilter == 'Monthly'
                  ? getMonthRange(_showFirstHalf)
                  : getYearRange(_currentYearStart!),
              onPrevious: () {
                setState(() {
                  if (_selectedFilter == 'Monthly') {
                    _showFirstHalf = !_showFirstHalf;
                    _currentMonthStart = DateTime(
                      _currentMonthStart!.year,
                      _showFirstHalf ? 1 : 7,
                      1,
                    );
                  } else {
                    _currentYearStart = _currentYearStart! - 5;
                  }
                });
              },
              onNext: () {
                setState(() {
                  if (_selectedFilter == 'Monthly') {
                    _showFirstHalf = !_showFirstHalf;
                    _currentMonthStart = DateTime(
                      _currentMonthStart!.year,
                      _showFirstHalf ? 1 : 7,
                      1,
                    );
                  } else {
                    _currentYearStart = _currentYearStart! + 5;
                  }
                });
              },
            ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SizedBox(
            height: 200,
            child: _selectedFilter == 'Weekly'
                ? MyBarGraph(
                    maxY: calculateWeeklyMax(value, sunday, monday, tuesday,
                        wednesday, thursday, friday, saturday),
                    highlightBarIndex: _weeklyHighlightBarIndex(value),
                    sunAmount:
                        value.calculateDailyExpenseSummary()[sunday] ?? 0,
                    monAmount:
                        value.calculateDailyExpenseSummary()[monday] ?? 0,
                    tueAmount:
                        value.calculateDailyExpenseSummary()[tuesday] ?? 0,
                    wedAmount:
                        value.calculateDailyExpenseSummary()[wednesday] ?? 0,
                    thuAmount:
                        value.calculateDailyExpenseSummary()[thursday] ?? 0,
                    friAmount:
                        value.calculateDailyExpenseSummary()[friday] ?? 0,
                    satAmount:
                        value.calculateDailyExpenseSummary()[saturday] ?? 0,
                    filter: _selectedFilter,
                    showFirstHalf: _showFirstHalf,
                    data: {},
                  )
                : _selectedFilter == 'Monthly'
                    ? MyBarGraph(
                        maxY: calculateMonthlyMax(
                            value, _currentMonthStart!.year, _showFirstHalf),
                        sunAmount: _showFirstHalf
                            ? calculateMonthTotal(
                                value, _currentMonthStart!.year, 1)
                            : calculateMonthTotal(
                                value, _currentMonthStart!.year, 7),
                        monAmount: _showFirstHalf
                            ? calculateMonthTotal(
                                value, _currentMonthStart!.year, 2)
                            : calculateMonthTotal(
                                value, _currentMonthStart!.year, 8),
                        tueAmount: _showFirstHalf
                            ? calculateMonthTotal(
                                value, _currentMonthStart!.year, 3)
                            : calculateMonthTotal(
                                value, _currentMonthStart!.year, 9),
                        wedAmount: _showFirstHalf
                            ? calculateMonthTotal(
                                value, _currentMonthStart!.year, 4)
                            : calculateMonthTotal(
                                value, _currentMonthStart!.year, 10),
                        thuAmount: _showFirstHalf
                            ? calculateMonthTotal(
                                value, _currentMonthStart!.year, 5)
                            : calculateMonthTotal(
                                value, _currentMonthStart!.year, 11),
                        friAmount: _showFirstHalf
                            ? calculateMonthTotal(
                                value, _currentMonthStart!.year, 6)
                            : calculateMonthTotal(
                                value, _currentMonthStart!.year, 12),
                        satAmount: 0,
                        filter: _selectedFilter,
                        showFirstHalf: _showFirstHalf,
                        data: {},
                      )
                    : MyBarGraph(
                        maxY: calculateFiveYearMax(value, _currentYearStart!),
                        sunAmount: value.calculateYearTotal(_currentYearStart!),
                        monAmount:
                            value.calculateYearTotal(_currentYearStart! + 1),
                        tueAmount:
                            value.calculateYearTotal(_currentYearStart! + 2),
                        wedAmount:
                            value.calculateYearTotal(_currentYearStart! + 3),
                        thuAmount:
                            value.calculateYearTotal(_currentYearStart! + 4),
                        friAmount: 0,
                        satAmount: 0,
                        filter: _selectedFilter,
                        showFirstHalf: _showFirstHalf,
                        data: {
                          'years': [
                            _currentYearStart.toString(),
                            (_currentYearStart! + 1).toString(),
                            (_currentYearStart! + 2).toString(),
                            (_currentYearStart! + 3).toString(),
                            (_currentYearStart! + 4).toString(),
                          ]
                        },
                      ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _PeriodFilterChip extends StatelessWidget {
  const _PeriodFilterChip({
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final String selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE5E7EB);
    final fill = isDark ? const Color(0xFF1A1F1C) : const Color(0xFFF9FAFB);

    return Material(
      color: fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.slider_horizontal_3,
                size: 18,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 6),
              Text(
                selected,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                CupertinoIcons.chevron_down,
                size: 22,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
