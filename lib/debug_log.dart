import 'package:flutter/foundation.dart';

/// Prints to the console in debug/profile only (not release).
void appLog(
  String message, {
  Object? error,
  StackTrace? stackTrace,
}) {
  if (kReleaseMode) return;
  debugPrint('[Fundelyn] $message');
  if (error != null) {
    debugPrint('[Fundelyn] error: $error');
  }
  if (stackTrace != null) {
    debugPrint('[Fundelyn] $stackTrace');
  }
}