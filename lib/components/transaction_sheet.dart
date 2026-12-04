import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack_app/FAB%20pages/Categories.dart';
import 'package:fintrack_app/Main%20Screens/Goals.dart';
import 'package:fintrack_app/database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fintrack_app/theme/category_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> showAddTransactionSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AddTransactionSheet(),
  );
}

class _AddTransactionSheet extends StatefulWidget {
  const _AddTransactionSheet();

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  Stream<QuerySnapshot>? _goalsStream;
  bool _linkToBudget = false;
  Goals? _selectedGoal;
  Category? _selectedCategory;
  final List<Category> _categories = [
    Category(name: 'Food', icon: CategoryIcons.food),
    Category(name: 'Transportation', icon: CategoryIcons.transportation),
    Category(name: 'Entertainment', icon: CategoryIcons.entertainment),
    Category(name: 'Utilities', icon: CategoryIcons.utilities),
    Category(name: 'Shopping', icon: CategoryIcons.shopping),
    Category(name: 'Goals/Savings', icon: CategoryIcons.savings),
  ];

  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  static const _brandGreen = Color(0xFF43A047);

  @override
  void initState() {
    super.initState();
    _goalsStream = GoalsService().getGoalsDetails();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    final userCategories = await FirestoreService().getCategories();
    if (userCategories != null && mounted) {
      setState(() {
        for (final doc in userCategories) {
          _categories.add(Category(name: doc['name'], icon: CategoryIcons.generic));
        }
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Color _border(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFFD1D5DB);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _pickCategory() {
    FocusScope.of(context).unfocus();
    final theme = Theme.of(context);
    final idleBorder = Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE5E7EB);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Text(
                  'Category',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                for (final cat in _categories)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        setState(() => _selectedCategory = cat);
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _selectedCategory?.name == cat.name
                                ? _brandGreen
                                : idleBorder,
                          ),
                        ),
                        child: Text(
                          cat.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _pickGoal() {
    FocusScope.of(context).unfocus();
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Material(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: StreamBuilder<QuerySnapshot>(
          stream: _goalsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No goals yet')),
              );
            }
            final docs = snapshot.data!.docs;
            return ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.all(20),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final ds = docs[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: _border(context)),
                    ),
                    title: Text(ds['title']?.toString() ?? 'Goal'),
                    subtitle: Text('GHC ${ds['amount'] ?? '0'}'),
                    onTap: () {
                      setState(() {
                        _selectedGoal = Goals(
                          title: ds['title']?.toString(),
                          amount: ds['amount']?.toString(),
                        );
                      });
                      Navigator.pop(ctx);
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final raw = _amountController.text.replaceAll(',', '').trim();
    final amount = double.tryParse(raw);
    if (amount == null || amount <= 0) {
      _toast('Enter a valid amount.');
      return;
    }
    if (_selectedCategory == null) {
      _toast('Choose a category.');
      return;
    }

    final expenseInfoMap = {
      'amount': amount,
      'category': _selectedCategory!.name,
      'icon': _selectedCategory!.icon?.codePoint,
      'notes': _notesController.text.trim(),
      'date': DateTime.now(),
      'userId': FirebaseAuth.instance.currentUser!.uid,
      'linktobudget': _linkToBudget,
      'linktogoal': _selectedGoal?.title,
      'Month': DateTime.now().month,
      'Year': DateTime.now().year,
    };

    try {
      await Transactionservice().addTransaction(expenseInfoMap);
      if (!mounted) return;
      Navigator.pop(context);
      _toast('Transaction saved');
    } catch (e) {
      _toast('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.5);
    final border = _border(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.85,
      expand: false,
      builder: (context, scrollController) {
        return Material(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.fromLTRB(24, 10, 24, 16 + bottomInset + safeBottom),
            children: [
              const _SheetDragHandle(),
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(CupertinoIcons.xmark),
                  ),
                  Expanded(
                    child: Text(
                      'New transaction',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Record spending',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 28),
              Theme(
                data: theme.copyWith(
                  inputDecorationTheme: const InputDecorationTheme(
                    filled: false,
                    fillColor: Colors.transparent,
                  ),
                ),
                child: TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                  ],
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                  decoration: InputDecoration(
                    hintText: '₵0.00',
                    hintStyle: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: muted.withValues(alpha: 0.45),
                    ),
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Notes',
                style: theme.textTheme.labelMedium?.copyWith(color: muted),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  hintText: 'Optional',
                  filled: false,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _brandGreen, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _SelectorTile(
                label: 'Category',
                value: _selectedCategory?.name ?? 'Select category',
                hasValue: _selectedCategory != null,
                border: border,
                onTap: _pickCategory,
              ),
              const SizedBox(height: 12),
              _SelectorTile(
                label: 'Goal',
                value: _selectedGoal?.title ?? 'Optional',
                hasValue: _selectedGoal != null,
                border: border,
                onTap: _pickGoal,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Add to budget'),
                value: _linkToBudget,
                activeThumbColor: _brandGreen,
                onChanged: (v) => setState(() => _linkToBudget = v),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _brandGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Save transaction',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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

class _SelectorTile extends StatelessWidget {
  const _SelectorTile({
    required this.label,
    required this.value,
    required this.hasValue,
    required this.border,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool hasValue;
  final Color border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(color: muted),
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
                border: Border.all(color: border),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        value,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: hasValue
                              ? null
                              : muted.withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                    Icon(CupertinoIcons.chevron_right, color: muted),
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

class _SheetDragHandle extends StatelessWidget {
  const _SheetDragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 5,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}