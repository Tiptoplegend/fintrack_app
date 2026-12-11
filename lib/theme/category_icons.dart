import 'package:flutter/cupertino.dart';

/// Default Cupertino icons for built-in expense categories.
abstract final class CategoryIcons {
  static const food = CupertinoIcons.cart;
  static const transportation = CupertinoIcons.car_detailed;
  static const entertainment = CupertinoIcons.film;
  static const utilities = CupertinoIcons.lightbulb;
  static const shopping = CupertinoIcons.bag;
  static const savings = CupertinoIcons.flag;
  static const generic = CupertinoIcons.square_grid_2x2;

  /// Every icon we persist via [IconData.codePoint] on transactions — keeps release
  /// tree-shaking happy (no runtime `IconData(...)` constructor).
  static const List<IconData> persisted = [
    food,
    transportation,
    entertainment,
    utilities,
    shopping,
    savings,
    generic,
  ];

  static IconData fromStoredCodePoint(int codePoint) {
    for (final icon in persisted) {
      if (icon.codePoint == codePoint) return icon;
    }
    return generic;
  }

  /// Resolves icon from Firestore transaction fields (`icon`, `category`).
  static IconData forTransaction(Map<String, dynamic> data) {
    final code = data['icon'];
    if (code is int) {
      return fromStoredCodePoint(code);
    }
    final name = data['category']?.toString().toLowerCase() ?? '';
    if (name.contains('food')) return food;
    if (name.contains('transport')) return transportation;
    if (name.contains('entertain')) return entertainment;
    if (name.contains('utilit')) return utilities;
    if (name.contains('shop')) return shopping;
    if (name.contains('goal') || name.contains('saving')) return savings;
    return generic;
  }
}