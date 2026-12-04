import 'package:fintrack_app/components/create_budget_sheet.dart';
import 'package:flutter/material.dart';

/// Legacy route — opens the create budget sheet.
class CreateBudgetPage extends StatelessWidget {
  final int? month;
  final int? year;
  const CreateBudgetPage({super.key, this.month, this.year});

  @override
  Widget build(BuildContext context) {
    final m = month ?? DateTime.now().month;
    final y = year ?? DateTime.now().year;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      Navigator.pop(context);
      showCreateBudgetSheet(context, month: m, year: y);
    });
    return const Scaffold(body: SizedBox.shrink());
  }
}