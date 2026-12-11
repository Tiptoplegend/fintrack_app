import 'package:fintrack_app/providers/SettingsScreen.dart';
import 'package:fintrack_app/providers/theme.dart';
import 'package:fintrack_app/security/pin_setup_sheet.dart';
import 'package:fintrack_app/services/app_lock_service.dart';
import 'package:fintrack_app/theme/app_icon.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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
  String _biometricLabel = 'Biometrics';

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
      final label = await _lock.biometricTypeLabel();
      if (!mounted) return;
      setState(() {
        _lockEnabled = enabled;
        _biometricEnabled = bio;
        _hasPin = hasPin;
        _biometricAvailable = bioAvail;
        _biometricLabel = label;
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
    final result = await showPinSetupSheet(context, isChange: isChange);
    if (result == null || !mounted) return;

    await _lock.savePin(result.pin);
    await _lock.setBiometricEnabled(result.enableBiometrics);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isChange
              ? 'PIN updated'
              : result.enableBiometrics
                  ? 'Screen lock enabled with $_biometricLabel'
                  : 'Screen lock enabled',
        ),
      ),
    );
  }

  Future<void> _toggleLock(bool value) async {
    if (value) {
      if (!_hasPin) {
        await _setupOrChangePin(isChange: false);
        return;
      }
      await _lock.setLockEnabled(true);
    } else {
      final confirm = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          final theme = Theme.of(context);
          final bg = theme.scaffoldBackgroundColor;
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: MediaQuery.paddingOf(context).bottom + 16,
            ),
            child: Material(
              color: bg,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Turn off screen lock?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your PIN will be removed from this device. You will stay signed in.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.error,
                      ),
                      child: const Text('Turn off'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
      if (confirm != true) return;
      await _lock.setLockEnabled(false);
    }
    await _load();
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      final ok = await _lock.authenticateWithBiometrics(
        reason: 'Confirm to enable $_biometricLabel',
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
                  title: Text('Use $_biometricLabel'),
                  subtitle: const Text('Unlock without entering your PIN'),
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