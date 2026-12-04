import 'dart:async';

import 'package:fintrack_app/Navigation.dart';
import 'package:fintrack_app/Onboarding/Welcome.dart';
import 'package:fintrack_app/providers/app_lock_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: false);

    Timer(const Duration(milliseconds: 1200), _navigateNext);
  }

  Future<void> _navigateNext() async {
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    final lockController = context.read<AppLockController>();

    Widget destination;
    if (user != null) {
      destination = const Navigation();
      try {
        if (await lockController.shouldLockOnLaunch()) {
          lockController.lockImmediately();
        }
      } catch (_) {
        // PIN lock prefs only — never block launch on errors.
      }
    } else {
      destination = const Welcomepage();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => destination),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF005341),
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (int i = 1; i <= 3; i++)
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Container(
                    width: 150 * _controller.value * i,
                    height: 150 * _controller.value * i,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(
                          alpha: 1 - _controller.value,
                        ),
                        width: 3,
                      ),
                    ),
                  );
                },
              ),
            Image.asset(
              'assets/logo.png',
              width: 160,
              height: 160,
            ),
          ],
        ),
      ),
    );
  }
}