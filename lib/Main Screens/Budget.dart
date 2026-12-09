import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack_app/database.dart';
import 'package:fintrack_app/components/month_period_strip.dart';
import 'package:fintrack_app/components/page_header.dart';
import 'package:fintrack_app/theme/category_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fintrack_app/components/create_budget_sheet.dart';
import 'package:fintrack_app/theme/app_scroll_behavior.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  Stream<QuerySnapshot>? budgetStream;

  void getontheload() {
    budgetStream = Budgetservice().getbudgetDetails(
      month: currentMonthIndex + 1,
      year: currentYear,
    );
  }

  // @override
  // void initState() {
  //   super.initState();
  //   getontheload();
  // }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    getontheload();
  }

  final List<String> months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];

  int currentMonthIndex = DateTime.now().month -
      1; // Initialize to current month (zero-based index)
  int currentYear = DateTime.now().year;

  void previousMonth() {
    setState(() {
      if (currentMonthIndex > 0) {
        currentMonthIndex--;
      } else {
        currentMonthIndex = 11; // December (zero-based index)
        currentYear--;
      }
      getontheload();
    });
  }

  void nextMonth() {
    setState(() {
      if (currentMonthIndex < 11) {
        currentMonthIndex++;
      } else {
        currentMonthIndex = 0; // January (zero-based index)
        currentYear++;
      }
      getontheload();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 96, right: 4),
        child: FloatingActionButton.extended(
          heroTag: 'fintrack_budget_create_fab',
          onPressed: () {
            showCreateBudgetSheet(
              context,
              month: currentMonthIndex + 1,
              year: currentYear,
            );
          },
          backgroundColor: const Color(0xFF43A047),
          foregroundColor: Colors.white,
          icon: const Icon(CupertinoIcons.add),
          label: const Text('Create budget'),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FintrackPageHeader(
              title: 'Budget',
              subtitle: 'Monthly limits and progress.',
            ),
            MonthPeriodStrip(
              monthIndex: currentMonthIndex,
              year: currentYear,
              monthNames: months,
              onMonthSelected: (index) {
                setState(() {
                  currentMonthIndex = index;
                  getontheload();
                });
              },
              onPrevious: previousMonth,
              onNext: nextMonth,
              onToday: () {
                final now = DateTime.now();
                setState(() {
                  currentMonthIndex = now.month - 1;
                  currentYear = now.year;
                  getontheload();
                });
              },
            ),
            Expanded(
              child: budgetdetails(
                budgetStream,
                currentMonthIndex,
                currentYear,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget budgetdetails(
    Stream? budgetStream, int currentMonthIndex, int currentYear) {
  return StreamBuilder(
    stream: budgetStream,
    builder: (context, AsyncSnapshot snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }

      final isDark = Theme.of(context).brightness == Brightness.dark;
      final trackColor = isDark ? Colors.grey.shade800 : Colors.grey.shade300;

      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        physics: const FintrackScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!snapshot.hasData || snapshot.data.docs.isEmpty) ...[
              const SizedBox(height: 20),
              const Center(child: Text("No budgets found.")),
              const SizedBox(height: 20),
            ],
            if (snapshot.hasData && snapshot.data.docs.isNotEmpty)
              ...snapshot.data.docs.map<Widget>((doc) {
                DocumentSnapshot ds = doc;
                return Slidable(
                  endActionPane: ActionPane(
                    motion: StretchMotion(),
                    children: [
                      SlidableAction(
                        onPressed: ((context) async {
                          // delete budget
                          await Budgetservice().deleteBudget(ds.id);
                        }),
                        icon: CupertinoIcons.delete,
                        backgroundColor: Colors.red,
                      ),
                    ],
                  ),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    margin: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Budget cycle: ${ds['cycle']}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(CategoryIcons.shopping,
                                  color: Colors.green),
                              const SizedBox(width: 10),
                              Text(ds['category'],
                                  style: const TextStyle(fontSize: 14)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // progress bar
                          FutureBuilder<double>(
                            future: Budgetservice().getTotalSpentForBudget(
                              ds['category'],
                              ds['Month'],
                              ds['Year'],
                            ),
                            builder: (context, snapshot) {
                              double spent = snapshot.data ?? 0.0;
                              double budgetAmount = double.tryParse(
                                      ds['budgetAmount'].toString()) ??
                                  1.0;
                              double progress =
                                  (spent / budgetAmount).clamp(0.0, 1.0);
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Remaining: ₵${(budgetAmount - spent).toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: (budgetAmount - spent) < 0
                                          ? Colors.red
                                          : Colors.green,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  LinearProgressIndicator(
                                    minHeight: 15,
                                    value: progress,
                                    backgroundColor: trackColor,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.green),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '₵${spent.toStringAsFixed(2)} of ₵${budgetAmount.toStringAsFixed(2)} spent',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                  if (progress >= 0.5)
                                    Text(
                                      'You have spent more than 50% of your budget!',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red,
                                      ),
                                    )
                                  else if (progress >= 0.8)
                                    Text(
                                      'You have spent more than 80% of your budget!',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.red,
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            const SizedBox(height: 120),
          ],
        ),
      );
    },
  );
}
