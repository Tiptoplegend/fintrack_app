import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack_app/database.dart';
import 'package:fintrack_app/components/page_header.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fintrack_app/components/create_goal_sheet.dart';
import 'package:fintrack_app/theme/app_scroll_behavior.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class Goals extends StatefulWidget {
  final String? title;
  final String? amount;

  const Goals({
    super.key,
    required this.title,
    required this.amount,
  });

  @override
  State<Goals> createState() => _GoalsState();
}

class _GoalsState extends State<Goals> {
  Stream? Goalstream;
  void getontheload() {
    Goalstream = GoalsService().getGoalsDetails();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    getontheload();
  }

  Widget GoalsDetails() {
    return StreamBuilder(
        stream: Goalstream,
        builder: (context, AsyncSnapshot snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data.docs.isEmpty) {
            return Column(
              children: [
                const SizedBox(height: 120),
                Center(
                  child: Image.asset(
                    'assets/images/Goals.png',
                    width: 270,
                    height: 270,
                  ),
                ),
                const Text(
                  'No Goals Have been Added',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            );
          }

          final docs = snapshot.data.docs;
          final firstGoal = docs[0];
          final remainingGoals = docs.length > 1 ? docs.sublist(1) : [];

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                Goalstream = GoalsService().getGoalsDetails();
              });
            },
            child: SingleChildScrollView(
              physics: const FintrackRefreshScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Full-width first goal
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8.0), // Adjusted padding
                    child: SizedBox(
                      width: double.infinity,
                      child: Center(
                        child: Slidable(
                          key: ValueKey(firstGoal.id),
                          endActionPane: ActionPane(
                            motion: const StretchMotion(),
                            extentRatio:
                                0.3, // Limit action pane width to avoid layout shift
                            children: [
                              SlidableAction(
                                onPressed: (context) async {
                                  await GoalsService()
                                      .deleteGoals(firstGoal.id);
                                },
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                icon: CupertinoIcons.delete,
                                label: 'Delete',
                              ),
                            ],
                          ),
                          closeOnScroll: true, // Close swipe when scrolling
                          child: Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Container(
                              width: double
                                  .infinity, // Ensure card takes full width
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16.0), // Balanced padding
                              child: FutureBuilder<double>(
                                future: GoalsService()
                                    .getTotalSavedForGoal(firstGoal['title']),
                                builder: (context, snapshot) {
                                  double saved = snapshot.data ?? 0.0;
                                  double targetAmount = double.tryParse(
                                          firstGoal['amount'].toString()) ??
                                      1.0;
                                  double progress =
                                      (saved / targetAmount).clamp(0.0, 1.0);

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      CircularPercentIndicator(
                                        radius: 80,
                                        animationDuration: 1000,
                                        lineWidth: 12,
                                        percent: progress,
                                        animation: true,
                                        circularStrokeCap:
                                            CircularStrokeCap.round,
                                        backgroundColor: Colors.grey,
                                        progressColor: Colors.green,
                                        center: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const SizedBox(height: 20),
                                            Container(
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: Colors.grey,
                                                    width: 1),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8.0,
                                                        vertical: 4.0),
                                                child: Text(
                                                  firstGoal['title'],
                                                  style: const TextStyle(
                                                      fontSize: 12),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              '₵${saved.toStringAsFixed(2)} / ₵${targetAmount.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              '${(progress * 100).toStringAsFixed(0)}% Saved',
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                        arcType: ArcType.HALF,
                                        arcBackgroundColor:
                                            Theme.of(context)
                                                .colorScheme
                                                .surfaceContainerHighest,
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Wrap for remaining goals
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: remainingGoals.map<Widget>((doc) {
                        DocumentSnapshot ds = doc;
                        return SizedBox(
                          width: MediaQuery.of(context).size.width / 2 - 24,
                          child: Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: FutureBuilder<double>(
                                future: GoalsService()
                                    .getTotalSavedForGoal(ds['title']),
                                builder: (context, snapshot) {
                                  final trackColor =
                                      Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? Colors.grey.shade800
                                          : Colors.grey.shade300;
                                  double saved = snapshot.data ?? 0.0;
                                  double targetAmount = double.tryParse(
                                          ds['amount'].toString()) ??
                                      1.0;
                                  double progress =
                                      (saved / targetAmount).clamp(0.0, 1.0);

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: Colors.grey, width: 1),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Text(
                                                ds['title'],
                                                style: const TextStyle(
                                                    fontSize: 13),
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          IconButton(
                                            onPressed: () async {
                                              await GoalsService()
                                                  .deleteGoals(ds.id);
                                            },
                                            icon: const Icon(CupertinoIcons.delete,
                                                color: Colors.red),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        '₵${saved.toStringAsFixed(2)} / ₵${targetAmount.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        width: double.infinity,
                                        child: LinearProgressIndicator(
                                          minHeight: 14,
                                          value: progress,
                                          backgroundColor: trackColor,
                                          color: Colors.green,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                          '${(progress * 100).toStringAsFixed(0)}% Saved'),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 96, right: 4),
        child: FloatingActionButton.extended(
          heroTag: 'fintrack_goals_create_fab',
          onPressed: () => showCreateGoalSheet(context),
          backgroundColor: const Color(0xFF43A047),
          foregroundColor: Colors.white,
          icon: const Icon(CupertinoIcons.add),
          label: const Text('Create goal'),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FintrackPageHeader(
              title: 'Goals',
              subtitle: 'Savings targets.',
            ),
            Expanded(child: GoalsDetails()),
          ],
        ),
      ),
    );
  }
}

