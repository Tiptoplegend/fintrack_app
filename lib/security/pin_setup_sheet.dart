import 'package:fintrack_app/providers/theme.dart';
import 'package:fintrack_app/security/pin_keypad.dart';
import 'package:fintrack_app/services/app_lock_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Result of PIN setup: saved PIN and whether user opted into biometrics.
class PinSetupResult {
  const PinSetupResult({required this.pin, this.enableBiometrics = false});

  final String pin;
  final bool enableBiometrics;
}

Future<PinSetupResult?> showPinSetupSheet(
  BuildContext context, {
  bool isChange = false,
}) {
  return showModalBottomSheet<PinSetupResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    isDismissible: false,
    enableDrag: false,
    builder: (ctx) => _PinSetupSheet(isChange: isChange),
  );
}

enum _PinSetupStep { create, confirm, biometrics }

class _PinSetupSheet extends StatefulWidget {
  const _PinSetupSheet({required this.isChange});

  final bool isChange;

  @override
  State<_PinSetupSheet> createState() => _PinSetupSheetState();
}

class _PinSetupSheetState extends State<_PinSetupSheet> {
  static const _brandGreen = AppColors.brandGreen;
  static const _brandDark = AppColors.brandDark;

  final _lock = AppLockService.instance;

  _PinSetupStep _step = _PinSetupStep.create;
  String _draft = '';
  String _confirm = '';
  String? _firstPin;
  String? _error;
  bool _bioAvailable = false;
  bool _enableBio = false;
  String _bioLabel = 'Biometrics';

  @override
  void initState() {
    super.initState();
    _loadBiometricInfo();
  }

  Future<void> _loadBiometricInfo() async {
    final available = await _lock.deviceSupportsBiometrics();
    final label = await _lock.biometricTypeLabel();
    if (!mounted) return;
    setState(() {
      _bioAvailable = available;
      _bioLabel = label;
      _enableBio = available;
    });
  }

  String get _title {
    return switch (_step) {
      _PinSetupStep.create =>
        widget.isChange ? 'Choose a new PIN' : 'Create your PIN',
      _PinSetupStep.confirm => 'Confirm your PIN',
      _PinSetupStep.biometrics => 'Quick unlock',
    };
  }

  String get _subtitle {
    return switch (_step) {
      _PinSetupStep.create => 'Use 4–6 digits. You’ll use this when reopening Fundelyn.',
      _PinSetupStep.confirm => 'Enter the same PIN again.',
      _PinSetupStep.biometrics =>
        'Optional — unlock with $_bioLabel instead of typing your PIN.',
    };
  }

  int get _activeLength =>
      _step == _PinSetupStep.confirm ? _confirm.length : _draft.length;

  void _onDigit(String digit) {
    final buffer = _step == _PinSetupStep.confirm ? _confirm : _draft;
    if (buffer.length >= 6) return;
    setState(() => _error = null);
    setState(() {
      if (_step == _PinSetupStep.confirm) {
        _confirm += digit;
      } else if (_step == _PinSetupStep.create) {
        _draft += digit;
      }
    });
    HapticFeedback.selectionClick();
  }

  void _onBackspace() {
    setState(() {
      _error = null;
      if (_step == _PinSetupStep.confirm && _confirm.isNotEmpty) {
        _confirm = _confirm.substring(0, _confirm.length - 1);
      } else if (_step == _PinSetupStep.create && _draft.isNotEmpty) {
        _draft = _draft.substring(0, _draft.length - 1);
      }
    });
  }

  void _continueFromPinStep() {
    final pin = _step == _PinSetupStep.confirm ? _confirm : _draft;
    if (!_isValidPin(pin)) {
      _fail('PIN must be 4–6 digits');
      return;
    }

    if (_step == _PinSetupStep.create) {
      setState(() {
        _firstPin = pin;
        _draft = '';
        _step = _PinSetupStep.confirm;
        _error = null;
      });
      return;
    }

    if (_confirm != _firstPin) {
      _fail('PINs do not match. Try again.');
      setState(() {
        _confirm = '';
        _draft = '';
        _firstPin = null;
        _step = _PinSetupStep.create;
      });
      return;
    }

    if (_bioAvailable) {
      setState(() {
        _step = _PinSetupStep.biometrics;
        _error = null;
      });
    } else {
      _finish();
    }
  }

  void _fail(String message) {
    HapticFeedback.mediumImpact();
    setState(() => _error = message);
  }

  bool _isValidPin(String pin) => RegExp(r'^\d{4,6}$').hasMatch(pin);

  Future<void> _finish() async {
    final pin = _firstPin ?? _confirm;
    if (pin.isEmpty || !_isValidPin(pin)) return;

    if (_enableBio && _bioAvailable) {
      final ok = await _lock.authenticateWithBiometrics(
        reason: 'Confirm to enable $_bioLabel for Fundelyn',
      );
      if (!ok) {
        if (!mounted) return;
        setState(() {
          _error = 'Biometric verification failed. You can turn it on later in settings.';
          _enableBio = false;
        });
      }
    }

    if (!mounted) return;
    Navigator.pop(
      context,
      PinSetupResult(pin: pin, enableBiometrics: _enableBio && _bioAvailable),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: bg,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 12, 24, 16 + bottomInset + safeBottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: muted.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(CupertinoIcons.xmark),
                ),
                Expanded(
                  child: Text(
                    widget.isChange ? 'Change PIN' : 'Screen lock',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: muted,
                height: 1.35,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (_step != _PinSetupStep.biometrics) ...[
              PinDots(length: _activeLength, filledColor: _brandDark),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 20),
              PinKeypad(onDigit: _onDigit, onBackspace: _onBackspace),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _activeLength >= 4 ? _continueFromPinStep : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _brandGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _step == _PinSetupStep.confirm ? 'Confirm' : 'Continue',
                  ),
                ),
              ),
            ] else ...[
              Icon(
                CupertinoIcons.lock_shield,
                size: 48,
                color: _brandGreen,
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Use $_bioLabel'),
                subtitle: Text(
                  'Skip the PIN when your device can verify you.',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                value: _enableBio,
                activeThumbColor: _brandGreen,
                onChanged: (v) => setState(() => _enableBio = v),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _finish,
                  style: FilledButton.styleFrom(
                    backgroundColor: _brandGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Save & turn on lock'),
                ),
              ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}