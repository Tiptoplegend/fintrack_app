import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Cupertino icons used across FinTrack (no badge backgrounds).
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 22,
    this.color,
  });

  final IconData icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? Theme.of(context).colorScheme.onSurface;
    return Icon(icon, size: size, color: resolved);
  }
}