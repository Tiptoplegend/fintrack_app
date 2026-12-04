import 'package:firebase_auth/firebase_auth.dart';
import 'package:fintrack_app/services/app_lock_service.dart';
import 'package:flutter/widgets.dart';

/// Tracks whether the in-app lock screen should cover the UI.
class AppLockController extends ChangeNotifier {
  bool _isLocked = false;
  bool _isAuthenticating = false;

  bool get isLocked => _isLocked;
  bool get isAuthenticating => _isAuthenticating;

  set isAuthenticating(bool value) {
    if (_isAuthenticating == value) return;
    _isAuthenticating = value;
  }

  Future<void> lockIfConfigured() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      final lock = AppLockService.instance;
      if (!await lock.isLockEnabled() || !await lock.hasPin()) return;
      _isLocked = true;
      notifyListeners();
    } catch (_) {
      // Never surface lock prefs errors to the debugger.
    }
  }

  void lockImmediately() {
    _isLocked = true;
    notifyListeners();
  }

  void unlock() {
    if (!_isLocked) return;
    _isLocked = false;
    notifyListeners();
  }

  Future<bool> shouldLockOnLaunch() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    final lock = AppLockService.instance;
    return await lock.isLockEnabled() && await lock.hasPin();
  }
}

class AppLockLifecycleWatcher extends StatefulWidget {
  const AppLockLifecycleWatcher({
    super.key,
    required this.child,
    required this.controller,
  });

  final Widget child;
  final AppLockController controller;

  @override
  State<AppLockLifecycleWatcher> createState() =>
      _AppLockLifecycleWatcherState();
}

class _AppLockLifecycleWatcherState extends State<AppLockLifecycleWatcher>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.controller.isAuthenticating) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      widget.controller.lockIfConfigured();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}