import 'package:fintrack_app/FAB%20pages/Categories.dart';
import 'package:fintrack_app/database.dart';
import 'package:fintrack_app/theme/category_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Future<void> showCategoriesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _CategoriesSheet(),
  );
}

class _CategoriesSheet extends StatefulWidget {
  const _CategoriesSheet();

  @override
  State<_CategoriesSheet> createState() => _CategoriesSheetState();
}

class _CategoriesSheetState extends State<_CategoriesSheet> {
  final List<Category> _categories = [];
  final _newCategoryController = TextEditingController();
  final _firestore = FirestoreService();
  bool _loading = true;

  static const _brandGreen = Color(0xFF43A047);

  @override
  void initState() {
    super.initState();
    _categories.addAll([
      Category(name: 'Food', icon: CategoryIcons.food),
      Category(name: 'Transportation', icon: CategoryIcons.transportation),
      Category(name: 'Entertainment', icon: CategoryIcons.entertainment),
      Category(name: 'Utilities', icon: CategoryIcons.utilities),
      Category(name: 'Shopping', icon: CategoryIcons.shopping),
    ]);
    _loadUserCategories();
  }

  Future<void> _loadUserCategories() async {
    final snapshot = await _firestore.getCategories();
    if (!mounted) return;
    if (snapshot != null) {
      for (final doc in snapshot) {
        final data = doc.data() as Map<String, dynamic>;
        _categories.add(Category(
          docId: doc.id,
          name: data['name']?.toString() ?? 'Category',
          isUserCreated: true,
        ));
      }
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _newCategoryController.dispose();
    super.dispose();
  }

  Future<void> _addCategory() async {
    final name = _newCategoryController.text.trim();
    if (name.isEmpty) return;
    try {
      final docRef = await _firestore.addCategory(name);
      setState(() {
        _categories.add(Category(
          docId: docRef.id,
          name: name,
          isUserCreated: true,
        ));
        _newCategoryController.clear();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add category: $e')),
      );
    }
  }

  Future<void> _deleteCategory(Category category, int index) async {
    if (category.docId == null) return;
    try {
      await _firestore.deleteCategory(category.docId!);
      setState(() => _categories.removeAt(index));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = theme.scaffoldBackgroundColor;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.5);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE5E7EB);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.45,
      maxChildSize: 0.82,
      expand: false,
      builder: (context, scrollController) {
        return Material(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + bottomInset + safeBottom),
            children: [
              const _SheetDragHandle(),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(CupertinoIcons.xmark),
                  ),
                  Expanded(
                    child: Text(
                      'Categories',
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
                'Default and custom categories for your transactions.',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: 24),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                for (var i = 0; i < _categories.length; i++) ...[
                  _CategoryRow(
                    category: _categories[i],
                    border: border,
                    onDelete: _categories[i].isUserCreated
                        ? () => _deleteCategory(_categories[i], i)
                        : null,
                  ),
                  const SizedBox(height: 10),
                ],
              const SizedBox(height: 16),
              Text(
                'New category',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newCategoryController,
                      textCapitalization: TextCapitalization.words,
                      onTap: () {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!scrollController.hasClients) return;
                          scrollController.animateTo(
                            scrollController.position.maxScrollExtent,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          );
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Category name',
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
                          borderSide: const BorderSide(
                            color: _brandGreen,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _addCategory,
                    style: FilledButton.styleFrom(
                      backgroundColor: _brandGreen,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Icon(CupertinoIcons.add),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.border,
    this.onDelete,
  });

  final Category category;
  final Color border;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              category.name,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (category.isUserCreated)
            Text(
              'Custom',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
          if (onDelete != null) ...[
            const SizedBox(width: 8),
            IconButton(
              onPressed: onDelete,
              icon: Icon(
                CupertinoIcons.delete,
                size: 22,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ],
      ),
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
        decoration: BoxDecoration(
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}