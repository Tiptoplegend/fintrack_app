import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Ghana cedi display + text-field formatting (matches budget sheet).
abstract final class MoneyFormat {
  static final NumberFormat _twoDecimals = NumberFormat('#,##0.00');
  static final NumberFormat _groupedInt = NumberFormat('#,###');

  static String cedi(double amount) => '₵${_twoDecimals.format(amount)}';

  static String cediFromRaw(String? raw) {
    final value = parseInput(raw ?? '');
    return cedi(value);
  }

  static double parseInput(String text) {
    final cleaned =
        text.replaceAll('₵', '').replaceAll(',', '').replaceAll(' ', '').trim();
    if (cleaned.isEmpty) return 0;
    return double.tryParse(cleaned) ?? 0;
  }

  /// Stores a plain numeric string suitable for Firestore.
  static String storageString(String displayOrRaw) {
    final value = parseInput(displayOrRaw);
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(2);
  }

  /// Live-format [controller] while typing (call from a listener).
  static void formatCediController(
    TextEditingController controller, {
    required bool Function() isLocked,
    required void Function(bool) setLocked,
  }) {
    if (isLocked()) return;
    setLocked(true);

    final numeric =
        controller.text.replaceAll('₵', '').replaceAll(',', '');
    if (numeric.isEmpty) {
      setLocked(false);
      return;
    }

    final parts = numeric.split('.');
    final intPart = int.tryParse(parts.first);
    if (intPart == null) {
      setLocked(false);
      return;
    }

    var formatted = '₵${_groupedInt.format(intPart)}';
    if (parts.length > 1 && parts[1].isNotEmpty) {
      formatted +=
          '.${parts[1].substring(0, parts[1].length.clamp(0, 2))}';
    }

    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    setLocked(false);
  }
}