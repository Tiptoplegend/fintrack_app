import 'package:fintrack_app/FAB%20pages/Categories.dart';
import 'package:fintrack_app/Main%20Screens/BudgetSuccessPage.dart';
import 'package:fintrack_app/Main%20Screens/CalendarPage.dart';
import 'package:fintrack_app/database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fintrack_app/theme/category_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;

Future<void> showCreateBudgetSheet(
  BuildContext context, {
  required int month,
  required int year,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (ctx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.76,
        minChildSize: 0.45,
        maxChildSize: 0.82,
        snap: true,
        snapSizes: const [0.45, 0.76],
        expand: false,
        builder: (context, scrollController) {
          return _CreateBudgetSheet(
            month: month,
            year: year,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class _CreateBudgetSheet extends StatefulWidget {
  const _CreateBudgetSheet({
    required this.month,
    required this.year,
    required this.scrollController,
  });

  final int month;
  final int year;
  final ScrollController scrollController;

  @override
  State<_CreateBudgetSheet> createState() => _CreateBudgetSheetState();
}

class _CreateBudgetSheetState extends State<_CreateBudgetSheet> {
  final TextEditingController _amountController = TextEditingController();
  final intl.NumberFormat _intFormatter = intl.NumberFormat('#,###');
  final FocusNode _amountFocus = FocusNode();
  bool _isUpdatingAmount = false;

  String? _selectedCategory;
  String _selectedCycle = 'Daily';

  final List<Category> _categories = [
    Category(name: 'Food', icon: CategoryIcons.food),
    Category(name: 'Transportation', icon: CategoryIcons.transportation),
    Category(name: 'Entertainment', icon: CategoryIcons.entertainment),
    Category(name: 'Utilities', icon: CategoryIcons.utilities),
    Category(name: 'Shopping', icon: CategoryIcons.shopping),
  ];

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _brandGreen = Color(0xFF43A047);

  String get _periodLabel => '${_months[widget.month - 1]} ${widget.year}';

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_formatAmount);
    _loadCategories();
  }

  @override
  void dispose() {
    _amountController.removeListener(_formatAmount);
    _amountController.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final docs = await FirestoreService().getCategories();
    if (docs == null || !mounted) return;
    setState(() {
      for (final doc in docs) {
        _categories.add(
          Category(name: doc['name'], icon: CategoryIcons.generic),
        );
      }
    });
  }

  void _formatAmount() {
    if (_isUpdatingAmount) return;
    _isUpdatingAmount = true;

    final numeric =
        _amountController.text.replaceAll('₵', '').replaceAll(',', '');
    if (numeric.isEmpty) {
      _isUpdatingAmount = false;
      return;
    }

    final parts = numeric.split('.');
    final intPart = int.tryParse(parts.first);
    if (intPart == null) {
      _isUpdatingAmount = false;
      return;
    }

    var formatted = '₵${_intFormatter.format(intPart)}';
    if (parts.length > 1) {
      final frac = parts[1];
      if (frac.isNotEmpty) {
        formatted += '.${frac.substring(0, frac.length.clamp(0, 2))}';
      }
    }

    _amountController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );

    _isUpdatingAmount = false;
  }

  double get _parsedAmount {
    final raw =
        _amountController.text.replaceAll('₵', '').replaceAll(',', '');
    return double.tryParse(raw) ?? 0;
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    final amount = _parsedAmount;
    if (amount <= 0) {
      _toast('Enter a budget amount.');
      return;
    }
    if (_selectedCategory == null) {
      _toast('Choose a category.');
      return;
    }

    final userId = FirebaseAuth.instance.currentUser!.uid;
    await Budgetservice().addbudget({
      'userId': userId,
      'budgetAmount': amount,
      'category': _selectedCategory,
      'cycle': _selectedCycle,
      'Month': widget.month,
      'Year': widget.year,
      'createdAt': DateTime.timestamp(),
    });

    if (!mounted) return;
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => const BudgetSuccessPage(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _openCategoryPicker() {
    FocusScope.of(context).unfocus();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final idleBorder = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE5E7EB);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.75,
          expand: false,
          builder: (context, scrollController) {
            return Material(
              color: theme.scaffoldBackgroundColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              clipBehavior: Clip.antiAlias,
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  const _DragHandle(),
                  const SizedBox(height: 12),
                  Text(
                    'Category',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'What are you budgeting for?',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final cat in _categories) ...[
                    Builder(
                      builder: (context) {
                        final picked = _selectedCategory == cat.name;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            color: picked
                                ? _brandGreen.withValues(alpha: 0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                setState(() => _selectedCategory = cat.name);
                                Navigator.pop(ctx);
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: picked ? _brandGreen : idleBorder,
                                    width: picked ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        cat.name,
                                        style:
                                            theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: picked
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    if (picked)
                                      const Icon(
                                        CupertinoIcons.check_mark_circled_solid,
                                        color: _brandGreen,
                                        size: 22,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openCyclePicker() async {
    FocusScope.of(context).unfocus();
    final cycle = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.92,
        minChildSize: 0.5,
        expand: false,
        builder: (_, __) => Container(
          decoration: BoxDecoration(
            color: Theme.of(ctx).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: CalendarPage(
            onCycleSelected: (value) => Navigator.pop(ctx, value),
          ),
        ),
      ),
    );
    if (cycle != null) setState(() => _selectedCycle = cycle);
  }

  Color _borderColor(BuildContext context, {bool focused = false}) {
    final theme = Theme.of(context);
    if (focused) return _brandGreen;
    return theme.brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFFD1D5DB);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.5);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: bg,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: widget.scrollController,
        padding: EdgeInsets.fromLTRB(24, 10, 24, 8 + bottomInset + safeBottom),
        children: [
          const _DragHandle(),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(CupertinoIcons.xmark),
              ),
              Expanded(
                child: Text(
                  'Create budget',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 12),
          _PeriodHeader(periodLabel: _periodLabel),
          const SizedBox(height: 24),
          Text(
            'Amount',
            style: theme.textTheme.labelLarge?.copyWith(
              color: muted,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          Theme(
            data: theme.copyWith(
              inputDecorationTheme: const InputDecorationTheme(
                filled: false,
                fillColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
            child: TextField(
              controller: _amountController,
              focusNode: _amountFocus,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,₵]')),
              ],
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
                height: 1.15,
              ),
              decoration: InputDecoration(
                hintText: '₵0.00',
                hintStyle: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                  color: muted.withValues(alpha: 0.45),
                ),
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'How much do you want to spend in this period?',
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: 28),
          _PremiumSelectorField(
            label: 'Category',
            hint: 'Select a category',
            value: _selectedCategory,
            onTap: _openCategoryPicker,
            borderColor: _borderColor,
          ),
          const SizedBox(height: 16),
          _PremiumSelectorField(
            label: 'Cycle',
            hint: 'Select cycle',
            value: _selectedCycle,
            onTap: _openCyclePicker,
            borderColor: _borderColor,
          ),
          const SizedBox(height: 24),
          Text(
            'We’ll notify you at 50% and 80% of this limit.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: muted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: _brandGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _PeriodHeader extends StatelessWidget {
  const _PeriodHeader({required this.periodLabel});

  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Budget period',
          style: theme.textTheme.labelLarge?.copyWith(
            color: muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          periodLabel,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }
}

class _PremiumSelectorField extends StatelessWidget {
  const _PremiumSelectorField({
    required this.label,
    required this.hint,
    required this.value,
    required this.onTap,
    required this.borderColor,
  });

  final String label;
  final String hint;
  final String? value;
  final VoidCallback onTap;
  final Color Function(BuildContext context, {bool focused}) borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.5);
    final hasValue = value != null && value!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor(context)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        hasValue ? value! : hint,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: hasValue
                              ? null
                              : muted.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                    Icon(
                      CupertinoIcons.chevron_right,
                      size: 22,
                      color: muted.withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 5,
        decoration: BoxDecoration(
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}