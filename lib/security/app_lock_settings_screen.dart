import 'package:fintrack_app/providers/SettingsScreen.dart';
import 'package:fintrack_app/providers/theme.dart';
import 'package:fintrack_app/services/app_lock_service.dart';
import 'package:fintrack_app/theme/app_icon.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLockSettingsScreen extends StatefulWidget {
  const AppLockSettingsScreen({super.key});

  @override
  State<AppLockSettingsScreen> createState() => _AppLockSettingsScreenState();
}

class _AppLockSettingsScreenState extends State<AppLockSettingsScreen> {
  final AppLockService _lock = AppLockService.instance;

  bool _loading = true;
  bool _lockEnabled = false;
  bool _biometricEnabled = false;
  bool _biometricAvailable = false;
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final enabled = await _lock.isLockEnabled();
      final bio = await _lock.isBiometricEnabled();
      final hasPin = await _lock.hasPin();
      final bioAvail = await _lock.deviceSupportsBiometrics();
      if (!mounted) return;
      setState(() {
        _lockEnabled = enabled;
        _biometricEnabled = bio;
        _hasPin = hasPin;
        _biometricAvailable = bioAvail;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load screen lock settings. Try again.'),
        ),
      );
    }
  }

  Future<void> _setupOrChangePin({required bool isChange}) async {
    final pin = await _showPinEntryDialog(
      title: isChange ? 'Enter new PIN' : 'Create a PIN',
      subtitle: 'Use 4–6 digits',
    );
    if (pin == null) return;

    final confirm = await _showPinEntryDialog(
      title: 'Confirm PIN',
      subtitle: 'Re-enter your PIN',
      expected: pin,
    );
    if (confirm == null) return;

    await _lock.savePin(pin);
    final prefsBio = await _lock.isBiometricEnabled();
    if (!mounted) return;
    setState(() {
      _lockEnabled = true;
      _hasPin = true;
      _biometricEnabled = prefsBio;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isChange ? 'PIN updated' : 'Screen lock enabled'),
      ),
    );
  }

  Future<String?> _showPinEntryDialog({
    required String title,
    required String subtitle,
    String? expected,
  }) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(subtitle),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'PIN',
                  counterText: '',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final value = controller.text.trim();
                if (!_isValidPin(value)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN must be 4–6 digits')),
                  );
                  return;
                }
                if (expected != null && value != expected) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PINs do not match')),
                  );
                  return;
                }
                Navigator.pop(context, value);
              },
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
  }

  bool _isValidPin(String pin) => RegExp(r'^\d{4,6}$').hasMatch(pin);

  Future<void> _toggleLock(bool value) async {
    if (value) {
      if (!_hasPin) {
        await _setupOrChangePin(isChange: false);
        return;
      }
      await _lock.setLockEnabled(true);
    } else {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Turn off screen lock?'),
          content: const Text(
            'Your PIN will be removed from this device. '
            'You will still stay signed in.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Turn off'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
      await _lock.setLockEnabled(false);
    }
    await _load();
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      final ok = await _lock.authenticateWithBiometrics(
        reason: 'Confirm to enable biometric unlock',
      );
      if (!ok) return;
      await _lock.setBiometricEnabled(true);
    } else {
      await _lock.setBiometricEnabled(false);
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SettingsSubpageScaffold(
        title: 'Screen lock',
        subtitle: 'PIN when reopening the app.',
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    const green = AppColors.brandGreen;

    return SettingsSubpageScaffold(
      title: 'Screen lock',
      subtitle: 'Stay signed in — unlock with your PIN when you return.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsGroupedCard(
            children: [
              SwitchListTile(
                contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                title: const Text('Require PIN'),
                subtitle: Text(_hasPin ? 'PIN is set' : 'Create a PIN to enable'),
                value: _lockEnabled && _hasPin,
                activeThumbColor: green,
                onChanged: _toggleLock,
              ),
              if (_hasPin)
                ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 0, 12, 8),
                  leading: const AppIcon(CupertinoIcons.number, size: 22, color: green),
                  title: const Text('Change PIN'),
                  trailing: AppIcon(CupertinoIcons.chevron_right, size: 18, color: muted),
                  onTap: () => _setupOrChangePin(isChange: true),
                ),
            ],
          ),
          if (_biometricAvailable && _hasPin) ...[
            const SizedBox(height: 16),
            SettingsGroupedCard(
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                  title: const Text('Use biometrics'),
                  subtitle: const Text('Face ID or fingerprint to unlock'),
                  value: _biometricEnabled,
                  activeThumbColor: green,
                  onChanged: _lockEnabled ? _toggleBiometric : null,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}