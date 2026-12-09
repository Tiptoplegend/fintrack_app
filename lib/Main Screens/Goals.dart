import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack_app/database.dart';
import 'package:fintrack_app/components/page_header.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fintrack_app/components/create_goal_sheet.dart';
import 'package:fintrack_app/components/goals_ui.dart';
import 'package:fintrack_app/theme/app_scroll_behavior.dart';
import 'package:fintrack_app/theme/money_format.dart';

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
  Stream<QuerySnapshot>? _goalStream;

  void _reloadGoals() {
    _goalStream = GoalsService().getGoalsDetails();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _goalStream ??= GoalsService().getGoalsDetails();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 96, right: 4),
        child: FloatingActionButton.extended(
          heroTag: 'fintrack_goals_create_fab',
          onPressed: () => showCreateGoalSheet(context),
          backgroundColor: const Color(0xFF43A047),
          foregroundColor: Colors.white,
          icon: const Icon(CupertinoIcons.add),
          label: const Text('New goal'),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FintrackPageHeader(
              title: 'Goals',
              subtitle: 'Save toward what matters.',
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _goalStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return _GoalsEmptyState(
                      onCreate: () => showCreateGoalSheet(context),
                    );
                  }

                  final docs = snapshot.data!.docs;
                  final firstDoc = docs.first;
                  final firstData =
                      firstDoc.data() as Map<String, dynamic>;
                  final otherDocs = docs.length > 1 ? docs.sublist(1) : <QueryDocumentSnapshot>[];

                  return RefreshIndicator(
                    onRefresh: () async {
                      setState(_reloadGoals);
                    },
                    child: ListView(
                      physics: const FintrackRefreshScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                      children: [
                        Slidable(
                          key: ValueKey(firstDoc.id),
                          endActionPane: ActionPane(
                            motion: const StretchMotion(),
                            extentRatio: 0.3,
                            children: [
                              SlidableAction(
                                onPressed: (_) async {
                                  await GoalsService()
                                      .deleteGoals(firstDoc.id);
                                },
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                icon: CupertinoIcons.delete,
                                label: 'Delete',
                              ),
                            ],
                          ),
                          closeOnScroll: true,
                          child: FutureBuilder<double>(
                            future: GoalsService().getTotalSavedForGoal(
                              firstData['title']?.toString() ?? '',
                            ),
                            builder: (context, savedSnap) {
                              final saved = savedSnap.data ?? 0.0;
                              final target = MoneyFormat.parseInput(
                                firstData['amount']?.toString() ?? '0',
                              ).clamp(0.01, double.infinity);
                              final progress =
                                  (saved / target).clamp(0.0, 1.0);

                              return FeaturedGoalArcCard(
                                title:
                                    firstData['title']?.toString() ?? 'Goal',
                                saved: saved,
                                target: target,
                                progress: progress,
                              );
                            },
                          ),
                        ),
                        if (otherDocs.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 12),
                            child: Text(
                              'Your goals',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          for (var i = 0; i < otherDocs.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            _GoalListEntry(
                              docId: otherDocs[i].id,
                              title: (otherDocs[i].data()
                                      as Map<String, dynamic>)['title']
                                  ?.toString() ??
                                  'Goal',
                              targetRaw: (otherDocs[i].data()
                                      as Map<String, dynamic>)['amount']
                                  ?.toString() ??
                                  '0',
                            ),
                          ],
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalListEntry extends StatelessWidget {
  const _GoalListEntry({
    required this.docId,
    required this.title,
    required this.targetRaw,
  });

  final String docId;
  final String title;
  final String targetRaw;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(docId),
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        extentRatio: 0.22,
        children: [
          SlidableAction(
            onPressed: (_) async {
              await GoalsService().deleteGoals(docId);
            },
            backgroundColor: const Color(0xFFC62828),
            foregroundColor: Colors.white,
            icon: CupertinoIcons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: FutureBuilder<double>(
        future: GoalsService().getTotalSavedForGoal(title),
        builder: (context, snapshot) {
          final saved = snapshot.data ?? 0.0;
          final target =
              MoneyFormat.parseInput(targetRaw).clamp(0.01, double.infinity);
          final progress = (saved / target).clamp(0.0, 1.0);

          return GoalSavingsTile(
            title: title,
            saved: saved,
            target: target,
            progress: progress,
          );
        },
      ),
    );
  }
}

class _GoalsEmptyState extends StatelessWidget {
  const _GoalsEmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/Goals.png',
              width: 220,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            Text(
              'No goals yet',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Set a target for something you’re saving for — a trip, emergency fund, or big purchase.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: muted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(CupertinoIcons.add, size: 20),
              label: const Text('Create your first goal'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF43A047),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}