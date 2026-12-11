import 'dart:async';

import 'package:fintrack_app/Api/firebase_api.dart';
import 'package:fintrack_app/Navigation.dart';
import 'package:fintrack_app/Onboarding/Welcome.dart';
import 'package:fintrack_app/providers/app_lock_controller.dart';
import 'package:fintrack_app/widgets/fundelyn_brand.dart';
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
  late AnimationController _logoController;
  bool _didPrecacheLaunchIcon = false;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    Timer(const Duration(milliseconds: 2500), _navigateNext);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didPrecacheLaunchIcon) return;
    _didPrecacheLaunchIcon = true;
    precacheImage(
      const AssetImage(FundelynBrand.iconPrimary),
      context,
    );
  }

  Future<void> _navigateNext() async {
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    final lockController = context.read<AppLockController>();

    Widget destination;
    if (user != null) {
      destination = const Navigation();
      try {
        await FirebaseApi.instance.refreshRegistrationFromPreferences();
      } catch (_) {}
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
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionDuration: const Duration(milliseconds: 450),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FundelynBrand.splashIconGreen,
      body: Center(
        child: FundelynMarkAnimated(
          size: 118,
          controller: _logoController,
        ),
      ),
    );
  }
}