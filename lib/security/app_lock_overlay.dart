import 'package:fintrack_app/providers/app_lock_controller.dart';
import 'package:fintrack_app/security/app_lock_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Draws the lock screen above the app when [AppLockController.isLocked].
class AppLockOverlay extends StatelessWidget {
  const AppLockOverlay({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppLockController>(
      builder: (context, lock, _) {
        final showLock =
            lock.isLocked && FirebaseAuth.instance.currentUser != null;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (child != null) child!,
            if (showLock)
              const Positioned.fill(child: AppLockScreen()),
          ],
        );
      },
    );
  }
}