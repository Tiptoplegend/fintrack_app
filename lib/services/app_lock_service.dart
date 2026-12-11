import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// PIN + optional biometric screen lock (Firebase session stays signed in).
class AppLockService {
  AppLockService._();

  static final AppLockService instance = AppLockService._();

  final LocalAuthentication _localAuth = LocalAuthentication();

  static const _prefLockEnabled = 'app_lock_enabled';
  static const _prefBiometricEnabled = 'app_lock_biometric_enabled';
  static const _securePinHash = 'app_lock_pin_hash';
  static const _securePinSalt = 'app_lock_pin_salt';
  static const _fallbackPrefix = 'screen_lock_secret_';

  Future<String?> _readSecret(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_fallbackPrefix$key');
  }

  Future<void> _writeSecret(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_fallbackPrefix$key', value);
  }

  Future<void> _deleteSecret(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_fallbackPrefix$key');
  }

  Future<bool> isLockEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefLockEnabled) ?? false;
  }

  Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_prefBiometricEnabled) ?? false;
  }

  Future<bool> hasPin() async {
    final hash = await _readSecret(_securePinHash);
    return hash != null && hash.isNotEmpty;
  }

  Future<void> setLockEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefLockEnabled, enabled);
    if (!enabled) {
      await setBiometricEnabled(false);
      await _deleteSecret(_securePinHash);
      await _deleteSecret(_securePinSalt);
    }
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefBiometricEnabled, enabled);
  }

  Future<void> savePin(String pin) async {
    if (!_isValidPin(pin)) {
      throw ArgumentError('PIN must be 4–6 digits');
    }
    final salt = DateTime.now().microsecondsSinceEpoch.toString();
    final hash = _hashPin(pin, salt);
    await _writeSecret(_securePinSalt, salt);
    await _writeSecret(_securePinHash, hash);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefLockEnabled, true);
  }

  Future<bool> verifyPin(String pin) async {
    final storedHash = await _readSecret(_securePinHash);
    final salt = await _readSecret(_securePinSalt);
    if (storedHash == null || salt == null) return false;
    return storedHash == _hashPin(pin, salt);
  }

  bool _isValidPin(String pin) {
    final regex = RegExp(r'^\d{4,6}$');
    return regex.hasMatch(pin);
  }

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }

  Future<bool> deviceSupportsBiometrics() async {
    if (kIsWeb) return false;
    try {
      final supported = await _localAuth.isDeviceSupported();
      if (!supported) return false;
      return await _localAuth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  Future<String> biometricTypeLabel() async {
    try {
      final types = await _localAuth.getAvailableBiometrics();
      if (types.contains(BiometricType.face)) {
        return defaultTargetPlatform == TargetPlatform.iOS
            ? 'Face ID'
            : 'Face unlock';
      }
      if (types.contains(BiometricType.fingerprint)) {
        return defaultTargetPlatform == TargetPlatform.iOS
            ? 'Touch ID'
            : 'Fingerprint';
      }
      if (types.contains(BiometricType.iris)) return 'Iris unlock';
      if (types.contains(BiometricType.strong) ||
          types.contains(BiometricType.weak)) {
        return 'Biometrics';
      }
    } catch (_) {}
    return 'Biometrics';
  }

  Future<bool> authenticateWithBiometrics({
    String reason = 'Unlock Fundelyn',
  }) async {
    if (kIsWeb) return false;
    try {
      final canUse = await deviceSupportsBiometrics();
      if (!canUse) return false;
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}