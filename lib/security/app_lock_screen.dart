import 'package:fintrack_app/providers/app_lock_controller.dart';
import 'package:fintrack_app/security/pin_keypad.dart';
import 'package:fintrack_app/services/app_lock_service.dart';
import 'package:fintrack_app/widgets/fundelyn_brand.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Full-screen PIN / biometric unlock. Firebase session stays signed in.
class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final AppLockService _lock = AppLockService.instance;
  String _pin = '';
  String? _error;
  bool _biometricReady = false;
  String _biometricLabel = 'Biometrics';

  @override
  void initState() {
    super.initState();
    _initBiometrics();
  }

  Future<void> _initBiometrics() async {
    final enabled = await _lock.isBiometricEnabled();
    final supported = await _lock.deviceSupportsBiometrics();
    final label = await _lock.biometricTypeLabel();
    if (!mounted) return;
    setState(() {
      _biometricReady = enabled && supported;
      _biometricLabel = label;
    });
    if (_biometricReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
    }
  }

  Future<void> _tryBiometric() async {
    final controller = context.read<AppLockController>();
    if (controller.isAuthenticating) return;
    controller.isAuthenticating = true;
    try {
      final ok = await _lock.authenticateWithBiometrics(
        reason: 'Unlock Fundelyn',
      );
      if (!mounted) return;
      if (ok) {
        controller.unlock();
      }
    } finally {
      controller.isAuthenticating = false;
    }
  }

  Future<void> _submitPin() async {
    if (_pin.length < 4) return;
    final valid = await _lock.verifyPin(_pin);
    if (!mounted) return;
    if (valid) {
      context.read<AppLockController>().unlock();
      setState(() {
        _pin = '';
        _error = null;
      });
    } else {
      HapticFeedback.mediumImpact();
      setState(() {
        _error = 'Incorrect PIN';
        _pin = '';
      });
    }
  }

  void _onDigit(String digit) {
    if (_pin.length >= 6) return;
    setState(() {
      _error = null;
      _pin += digit;
    });
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            children: [
              const Spacer(flex: 1),
              FundelynMark(
                size: 72,
                variant: theme.brightness == Brightness.dark
                    ? FundelynMarkVariant.onDarkBackground
                    : FundelynMarkVariant.onLightBackground,
              ),
              const SizedBox(height: 20),
              Text(
                'Welcome back',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter your PIN to continue',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 28),
              PinDots(length: _pin.length),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 14,
                  ),
                ),
              ],
              const Spacer(flex: 2),
              PinKeypad(onDigit: _onDigit, onBackspace: _onBackspace),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _pin.length >= 4 ? _submitPin : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005341),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Unlock'),
                ),
              ),
              if (_biometricReady) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _tryBiometric,
                  icon: const Icon(CupertinoIcons.lock_shield),
                  label: Text('Use $_biometricLabel'),
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}