import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack_app/Data/expense_data.dart';
import 'package:fintrack_app/Models/expense_Item.dart';
import 'package:fintrack_app/components/expense_summary.dart';
import 'package:fintrack_app/database.dart';
import 'package:fintrack_app/components/page_header.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fintrack_app/theme/app_scroll_behavior.dart';

class Analytics extends StatefulWidget {
  const Analytics({super.key});

  @override
  State<Analytics> createState() => _AnalyticsState();
}

class _AnalyticsState extends State<Analytics> {
  Stream<QuerySnapshot>? expenseStream;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  void getontheload() {
    expenseStream = Transactionservice().getexpenseDetails();
    setState(() {});
  }

  @override
  void initState() {
    getontheload();
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: ScaffoldBackground(
        child: SafeArea(
        bottom: false,
        child: _TransactionList(
          context,
          expenseStream,
          _searchController,
          _searchQuery,
        ),
      ),
      ),
    );
  }
}

Widget _TransactionList(
  BuildContext stableContext,
  Stream<QuerySnapshot>? expenseStream,
  TextEditingController searchController,
  String searchQuery,
) {
  return Consumer<ExpenseData>(
    builder: (context, expenseData, child) {
      return StreamBuilder<QuerySnapshot>(
        stream: expenseStream,
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          // Process data after build
          WidgetsBinding.instance.addPostFrameCallback((_) {
            expenseData.overallExpenseList.clear();
            if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
              for (var doc in snapshot.data!.docs) {
                ExpenseItem expense = ExpenseItem.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                );
                expenseData.addNewExpense(expense);
              }
            }
            expenseData.notifyListeners();
          });

          // Filter transactions based on search query
          List<DocumentSnapshot> filteredDocs = snapshot.hasData
              ? snapshot.data!.docs.where((doc) {
                  String category = doc['category'].toString().toLowerCase();
                  String date = DateFormat('MMM d yyyy     hh:mm a')
                      .format(doc['date'].toDate())
                      .toLowerCase();
                  return category.contains(searchQuery) ||
                      date.contains(searchQuery);
                }).toList()
              : [];

          return CustomScrollView(
            primary: false,
            physics: const FintrackScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: FintrackPageHeader(
                  title: 'Analytics',
                  subtitle: 'Trends and transactions.',
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 20),
                ),
              ),
              SliverToBoxAdapter(
                child: ExpenseSummary(startOfweek: expenseData.StartOfWeekDate()),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Divider(
                    height: 32,
                    thickness: 1,
                    color: Theme.of(context).dividerColor.withValues(alpha: 0.35),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Text(
                    'Transactions',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _TransactionSearchBar(controller: searchController),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              if (filteredDocs.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('No Transactions Found')),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final ds = filteredDocs[index];
                      return _AnalyticsTransactionTile(
                        stableContext: stableContext,
                        document: ds,
                      );
                    },
                    childCount: filteredDocs.length,
                  ),
                ),
              const SliverPadding(
                padding: EdgeInsets.only(bottom: 100),
              ),
            ],
          );
        },
      );
    },
  );
}

class _AnalyticsTransactionTile extends StatelessWidget {
  const _AnalyticsTransactionTile({
    required this.stableContext,
    required this.document,
  });

  final BuildContext stableContext;
  final DocumentSnapshot document;

  @override
  Widget build(BuildContext context) {
    final ds = document;
    return Slidable(
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        children: [
          SlidableAction(
            onPressed: (context) async {
              try {
                await Transactionservice().deleteTransaction(ds.id);
                if (!stableContext.mounted) return;
                ScaffoldMessenger.of(stableContext).showSnackBar(
                  const SnackBar(
                    content: Text('Transaction deleted successfully'),
                  ),
                );
              } catch (e) {
                if (!stableContext.mounted) return;
                ScaffoldMessenger.of(stableContext).showSnackBar(
                  SnackBar(content: Text('Error deleting transaction: $e')),
                );
              }
            },
            icon: CupertinoIcons.delete,
            backgroundColor: Colors.red,
          ),
          SlidableAction(
            onPressed: (context) {
              showDialog<void>(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text(
                      'Expense Info',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Category: ${ds['category']}'),
                        Text('Amount: ${ds['amount']}'),
                        Text(
                          'Date: ${DateFormat('MMM d yyyy hh:mm a').format(ds['date'].toDate())}',
                        ),
                        Text('Notes: ${ds['notes'] ?? 'No notes'}'),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('OK'),
                      ),
                    ],
                  );
                },
              );
            },
            icon: CupertinoIcons.info,
            backgroundColor: Colors.blue,
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.12)
                : const Color(0xFFE5E7EB),
          ),
        ),
        child: ListTile(
          leading: const Icon(
            CupertinoIcons.money_dollar_circle,
            color: Color(0xFF43A047),
          ),
          title: Text(
            ds['category'].toString(),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            DateFormat('MMM d, yyyy · hh:mm a').format(ds['date'].toDate()),
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.55),
            ),
          ),
          trailing: Text(
            'GHC ${ds['amount']}',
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

class _TransactionSearchBar extends StatelessWidget {
  const _TransactionSearchBar({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE5E7EB);
    final fill = isDark ? const Color(0xFF1A1F1C) : const Color(0xFFF9FAFB);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.45);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final hasText = controller.text.isNotEmpty;
        return Material(
          color: fill,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              const SizedBox(width: 14),
              Icon(CupertinoIcons.search, size: 22, color: muted),
              Expanded(
                child: TextField(
                  controller: controller,
                  style: theme.textTheme.bodyMedium,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search category or date',
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(color: muted),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 14,
                    ),
                    isDense: true,
                  ),
                ),
              ),
              if (hasText)
                IconButton(
                  onPressed: () {
                    controller.clear();
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                  icon: Icon(CupertinoIcons.xmark_circle_fill, size: 20, color: muted),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Clear',
                )
              else
                const SizedBox(width: 8),
            ],
          ),
        );
      },
    );
  }
}
