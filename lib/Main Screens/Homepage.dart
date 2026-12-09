import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack_app/Data/expense_data.dart';
import 'package:fintrack_app/database.dart';
import 'package:fintrack_app/notifications.dart';
import 'package:fintrack_app/providers/SettingsScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fintrack_app/components/transaction_detail_sheet.dart';
import 'package:fintrack_app/theme/app_scroll_behavior.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final user = FirebaseAuth.instance.currentUser!;

  static const _brandDark = Color(0xFF005341);
  static const _brandGreen = Color(0xFF43A047);

  @override
  Widget build(BuildContext context) {
    final username = user.displayName ?? 'User';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final exit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit App?'),
            content: const Text('Do you want to exit the app?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                  SystemNavigator.pop();
                },
                child: const Text('Yes'),
              ),
            ],
          ),
        );
        if (exit == true && context.mounted) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: ScaffoldBackground(
          child: SafeArea(
            top: false,
            bottom: false,
            child: _HomeScrollBody(
              username: username,
              user: user,
            ),
          ),
        ),
      ),
    );
  }
}

/// Same scroll pattern as [Analytics]: CustomScrollView + slivers + bottom nav pad.
class _HomeScrollBody extends StatefulWidget {
  const _HomeScrollBody({
    required this.username,
    required this.user,
  });

  final String username;
  final User user;

  @override
  State<_HomeScrollBody> createState() => _HomeScrollBodyState();
}

class _HomeScrollBodyState extends State<_HomeScrollBody> {
  late final Stream<QuerySnapshot> _expenseStream;

  @override
  void initState() {
    super.initState();
    _expenseStream = Transactionservice().getexpenseDetails();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _expenseStream,
      builder: (context, snapshot) {
        final historySlivers = _historySlivers(context, snapshot);

        return CustomScrollView(
          primary: false,
          clipBehavior: Clip.none,
          physics: const FintrackScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeHeader(
                    username: widget.username,
                    user: widget.user,
                  ),
                  Transform.translate(
                    offset: const Offset(0, -36),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Cardsection(),
                    ),
                  ),
                ],
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _TipsCard(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  'History',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ),
            ...historySlivers,
            const SliverPadding(
              padding: EdgeInsets.only(bottom: 100),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _historySlivers(
    BuildContext context,
    AsyncSnapshot<QuerySnapshot> snapshot,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          ),
        ),
      ];
    }

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _EmptyHistoryState(),
          ),
        ),
      ];
    }

    final docs = snapshot.data!.docs;
    final count = min(docs.length, 5);

    return [
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _HistoryTile(document: docs[index]),
          ),
          childCount: count,
        ),
      ),
    ];
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.username,
    required this.user,
  });

  final String username;
  final User user;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(8, top + 8, 8, 56),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF005341), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(44),
          bottomRight: Radius.circular(44),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
                icon: CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white24,
                  backgroundImage: user.photoURL != null
                      ? NetworkImage(user.photoURL!)
                      : const AssetImage(
                              'assets/images/icons8-user-48 (1).png')
                          as ImageProvider,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const Notifications(),
                    ),
                  );
                },
                icon: const Icon(CupertinoIcons.bell),
                color: Colors.white,
                iconSize: 28,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi $username',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage your money in one place',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.9),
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

class Cardsection extends StatefulWidget {
  const Cardsection({super.key});

  @override
  State<Cardsection> createState() => _CardsectionState();
}

class _CardsectionState extends State<Cardsection> {
  Stream<QuerySnapshot>? _budgetStream;

  @override
  void initState() {
    super.initState();
    _budgetStream = Budgetservice().getbudgetDetails(
      month: DateTime.now().month,
      year: DateTime.now().year,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final onSurface = theme.colorScheme.onSurface;
    final cardTitleColor =
        isDark ? Colors.white.withValues(alpha: 0.85) : onSurface.withValues(alpha: 0.7);
    final amountColor = isDark ? Colors.white : _HomepageState._brandDark;

    return Material(
      elevation: 6,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(16),
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E2421)
          : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This week',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: cardTitleColor,
                  ),
            ),
            const SizedBox(height: 8),
            Consumer<ExpenseData>(
              builder: (context, value, child) {
                final weeklyExpenseTotal =
                    value.calculateWeekTotal(value.StartOfWeekDate());
                return Text(
                  'GHC $weeklyExpenseTotal',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 26,
                        color: amountColor,
                      ),
                );
              },
            ),
            const SizedBox(height: 16),
            Divider(height: 1, color: theme.dividerColor),
            const SizedBox(height: 14),
            StreamBuilder<QuerySnapshot>(
                stream: _budgetStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return _BudgetUsage(
                      category: 'Groceries',
                      spent: 120,
                      budgetAmount: 300,
                      onSurface: onSurface,
                      dividerColor: theme.dividerColor,
                      sample: true,
                    );
                  }

                  final ds = snapshot.data!.docs.first;
                  final category = ds['category']?.toString() ?? 'Budget';
                  final budgetAmount =
                      double.tryParse(ds['budgetAmount'].toString()) ?? 1.0;

                  return FutureBuilder<double>(
                    future: Budgetservice().getTotalSpentForBudget(
                      category,
                      DateTime.now().month,
                      DateTime.now().year,
                    ),
                    builder: (context, spentSnapshot) {
                      return _BudgetUsage(
                        category: category,
                        spent: spentSnapshot.data ?? 0,
                        budgetAmount: budgetAmount,
                        onSurface: onSurface,
                        dividerColor: theme.dividerColor,
                      );
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _BudgetUsage extends StatelessWidget {
  const _BudgetUsage({
    required this.category,
    required this.spent,
    required this.budgetAmount,
    required this.onSurface,
    required this.dividerColor,
    this.sample = false,
  });

  final String category;
  final double spent;
  final double budgetAmount;
  final Color onSurface;
  final Color dividerColor;
  final bool sample;

  @override
  Widget build(BuildContext context) {
    final progress = (spent / budgetAmount).clamp(0.0, 1.0);
    final muted = sample ? 0.85 : 1.0;

    return Opacity(
      opacity: muted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: dividerColor),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: _HomepageState._brandGreen,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  category,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: progress,
              backgroundColor: dividerColor,
              valueColor: const AlwaysStoppedAnimation<Color>(
                _HomepageState._brandGreen,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sample
                ? 'Example · ₵${spent.toStringAsFixed(0)} of ₵${budgetAmount.toStringAsFixed(0)}'
                : '₵${spent.toStringAsFixed(2)} of ₵${budgetAmount.toStringAsFixed(2)} spent',
            style: TextStyle(
              fontSize: 13,
              color: onSurface.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipsCard extends StatefulWidget {
  const _TipsCard();

  @override
  State<_TipsCard> createState() => _TipsCardState();
}

class _TipsCardState extends State<_TipsCard> {
  static const _financialTips = [
    'Track your spending to know where your money goes.',
    'Save at least 10% of your income each month.',
    'Use the 50/30/20 rule: 50% needs, 30% wants, 20% savings.',
    'Avoid impulse purchases—wait 24 hours before buying.',
    'Invest early to benefit from compound interest.',
    'Keep an emergency fund for 3–6 months of expenses.',
  ];

  late final String _tip;

  @override
  void initState() {
    super.initState();
    final dayIndex = DateTime.now().difference(DateTime(2024)).inDays;
    _tip = _financialTips[dayIndex.abs() % _financialTips.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final now = DateTime.now();
    final dateLabel = DateFormat('EEE · d MMM').format(now);

    final surfaceTop =
        isDark ? const Color(0xFF1C2420) : const Color(0xFFF7FBF8);
    final surfaceBottom =
        isDark ? const Color(0xFF141917) : Colors.white;

    final outline = _HomepageState._brandGreen
        .withValues(alpha: isDark ? 0.38 : 0.26);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: outline, width: 1),
        boxShadow: [
          BoxShadow(
            color: _HomepageState._brandDark.withValues(alpha: isDark ? 0.28 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [surfaceTop, surfaceBottom],
                  ),
                ),
              ),
            ),
            Positioned(
              right: -24,
              top: -28,
              child: Icon(
                CupertinoIcons.quote_bubble_fill,
                size: 96,
                color: _HomepageState._brandGreen
                    .withValues(alpha: isDark ? 0.12 : 0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _HomepageState._brandGreen
                              .withValues(alpha: isDark ? 0.2 : 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Today\'s insight',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? const Color(0xFF9BE8A8)
                                : _HomepageState._brandDark,
                            letterSpacing: 0.15,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        dateLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: isDark ? 0.45 : 0.5),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _tip,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.45,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: isDark ? 0.92 : 0.88),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);

    final border = Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE5E7EB);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Image.asset(
            'assets/images/No transactions.png',
            width: 140,
            height: 140,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 8),
          Text(
            'No transactions yet',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap + to record your first expense',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: muted),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.document});

  final DocumentSnapshot document;

  @override
  Widget build(BuildContext context) {
    final category = document['category']?.toString() ?? 'Expense';
    final amount = document['amount']?.toString() ?? '0';
    final date = document['date'] as Timestamp?;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE5E7EB);

    final tileFill =
        isDark ? const Color(0xFF141917) : Theme.of(context).cardColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: tileFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
        onTap: () => showTransactionDetailSheet(context, document),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: const Icon(
          CupertinoIcons.money_dollar_circle,
          color: Color(0xFF43A047),
          size: 26,
        ),
        title: Text(
          category,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: date != null
            ? Text(
                DateFormat('MMM d, yyyy · hh:mm a').format(date.toDate()),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.55),
                ),
              )
            : null,
        trailing: Text(
          'GHC $amount',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFFC62828),
            fontSize: 14,
          ),
        ),
      ),
    ),
    );
  }
}