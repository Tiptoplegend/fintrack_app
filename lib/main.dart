import 'dart:async';

import 'package:fintrack_app/Api/firebase_api.dart';
import 'package:fintrack_app/Data/expense_data.dart';
import 'package:fintrack_app/notifications.dart';
import 'package:fintrack_app/providers/theme.dart';
import 'package:fintrack_app/theme/app_scroll_behavior.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fintrack_app/debug_log.dart';
import 'package:fintrack_app/firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fintrack_app/Onboarding/Splashscreen.dart';
import 'package:fintrack_app/providers/app_lock_controller.dart';
import 'package:fintrack_app/providers/theme_provider.dart';
import 'package:fintrack_app/security/app_lock_overlay.dart';

final navigatorkey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  appLog('App: initializing Firebase (${defaultTargetPlatform.name})');
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  appLog('App: Firebase ready');
  final prefs = await SharedPreferences.getInstance();

  // Load theme preference
  String? themeString = prefs.getString('themeMode');
  ThemeMode initialTheme = ThemeMode.system;
  if (themeString != null && themeString.contains('dark')) {
    initialTheme = ThemeMode.dark;
  } else if (themeString != null && themeString.contains('light')) {
    initialTheme = ThemeMode.light;
  }

  runApp(FinTrackApp(initialTheme));

  // Push setup can wait on APNS (seconds on iOS); never block first frame / splash.
  unawaited(_initPushNotifications());
}

Future<void> _initPushNotifications() async {
  try {
    await FirebaseApi().initNotifications();
  } catch (e, st) {
    appLog('FCM init skipped', error: e, stackTrace: st);
  }
}

class FinTrackApp extends StatelessWidget {
  final ThemeMode initialTheme;

  const FinTrackApp(this.initialTheme, {super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => ThemeProvider()..setTheme(initialTheme)),
        ChangeNotifierProvider(create: (context) => ExpenseData()),
        ChangeNotifierProvider(create: (_) => AppLockController()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          final lockController = context.read<AppLockController>();
          return AppLockLifecycleWatcher(
            controller: lockController,
            child: MaterialApp(
              title: 'Fundelyn',
              theme: AppThemes.lightTheme,
              darkTheme: AppThemes.darkTheme,
              themeMode: themeProvider.themeMode,
              scrollBehavior: const FintrackScrollBehavior(),
              home: const SplashScreen(),
              navigatorKey: navigatorkey,
              routes: {
                '/notification_screen': (context) => const Notifications(),
              },
              debugShowCheckedModeBanner: false,
              builder: (context, child) =>
                  AppLockOverlay(child: child),
            ),
          );
        },
      ),
    );
  }
}
