import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintrack_app/debug_log.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-app + Firestore preferences for **server-sent FCM** (morning / afternoon / evening).
class NotificationSettingsService {
  NotificationSettingsService._();

  static final NotificationSettingsService instance =
      NotificationSettingsService._();

  static const prefMaster = 'notifications_enabled';
  static const prefMorningEnabled = 'reminder_morning_enabled';
  static const prefAfternoonEnabled = 'reminder_afternoon_enabled';
  static const prefEveningEnabled = 'reminder_evening_enabled';
  static const prefMorningMinutes = 'reminder_morning_minutes';
  static const prefAfternoonMinutes = 'reminder_afternoon_minutes';
  static const prefEveningMinutes = 'reminder_evening_minutes';

  static const defaultMorningMinutes = 8 * 60;
  static const defaultAfternoonMinutes = 13 * 60;
  static const defaultEveningMinutes = 19 * 60;

  Future<NotificationPreferences> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return NotificationPreferences(
      masterEnabled: prefs.getBool(prefMaster) ?? true,
      morningEnabled: prefs.getBool(prefMorningEnabled) ?? true,
      afternoonEnabled: prefs.getBool(prefAfternoonEnabled) ?? true,
      eveningEnabled: prefs.getBool(prefEveningEnabled) ?? true,
      morningMinutes: prefs.getInt(prefMorningMinutes) ?? defaultMorningMinutes,
      afternoonMinutes:
          prefs.getInt(prefAfternoonMinutes) ?? defaultAfternoonMinutes,
      eveningMinutes: prefs.getInt(prefEveningMinutes) ?? defaultEveningMinutes,
    );
  }

  Future<void> setMasterEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefMaster, enabled);
    await syncToFirestore();
  }

  Future<void> setSlotEnabled(ReminderSlot slot, bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_slotEnabledKey(slot), enabled);
    await syncToFirestore();
  }

  Future<void> setSlotTime(ReminderSlot slot, int minutesFromMidnight) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_slotMinutesKey(slot), minutesFromMidnight);
    await syncToFirestore();
  }

  /// Writes push prefs for the logged-in user so your FCM backend / Cloud Function can filter sends.
  Future<void> syncToFirestore({String? fcmToken}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final prefs = await loadPreferences();
    String? timezoneName;
    try {
      timezoneName = await FlutterTimezone.getLocalTimezone();
    } catch (_) {
      timezoneName = null;
    }

    final data = <String, dynamic>{
      'notificationsEnabled': prefs.masterEnabled,
      'pushMorningEnabled': prefs.morningEnabled,
      'pushAfternoonEnabled': prefs.afternoonEnabled,
      'pushEveningEnabled': prefs.eveningEnabled,
      'pushMorningMinutes': prefs.morningMinutes,
      'pushAfternoonMinutes': prefs.afternoonMinutes,
      'pushEveningMinutes': prefs.eveningMinutes,
      'timezone': timezoneName,
      'pushPrefsUpdatedAt': FieldValue.serverTimestamp(),
    };
    if (fcmToken != null) {
      data['fcmToken'] = fcmToken;
      data['fcmTokenUpdatedAt'] = FieldValue.serverTimestamp();
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set(data, SetOptions(merge: true));

    appLog(
      'FCM: synced push prefs enabled=${prefs.masterEnabled} '
      'slots=m${prefs.morningEnabled}/a${prefs.afternoonEnabled}/e${prefs.eveningEnabled}',
    );
  }

  Future<void> clearTokenInFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fcmToken': FieldValue.delete(),
      'notificationsEnabled': false,
    }, SetOptions(merge: true));
  }

  static String formatMinutes(int minutes) {
    final dt = DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60);
    return DateFormat.jm().format(dt);
  }

  static String _slotEnabledKey(ReminderSlot slot) => switch (slot) {
        ReminderSlot.morning => prefMorningEnabled,
        ReminderSlot.afternoon => prefAfternoonEnabled,
        ReminderSlot.evening => prefEveningEnabled,
      };

  static String _slotMinutesKey(ReminderSlot slot) => switch (slot) {
        ReminderSlot.morning => prefMorningMinutes,
        ReminderSlot.afternoon => prefAfternoonMinutes,
        ReminderSlot.evening => prefEveningMinutes,
      };
}

enum ReminderSlot { morning, afternoon, evening }

class NotificationPreferences {
  const NotificationPreferences({
    required this.masterEnabled,
    required this.morningEnabled,
    required this.afternoonEnabled,
    required this.eveningEnabled,
    required this.morningMinutes,
    required this.afternoonMinutes,
    required this.eveningMinutes,
  });

  final bool masterEnabled;
  final bool morningEnabled;
  final bool afternoonEnabled;
  final bool eveningEnabled;
  final int morningMinutes;
  final int afternoonMinutes;
  final int eveningMinutes;

  bool slotEnabled(ReminderSlot slot) => switch (slot) {
        ReminderSlot.morning => morningEnabled,
        ReminderSlot.afternoon => afternoonEnabled,
        ReminderSlot.evening => eveningEnabled,
      };

  int slotMinutes(ReminderSlot slot) => switch (slot) {
        ReminderSlot.morning => morningMinutes,
        ReminderSlot.afternoon => afternoonMinutes,
        ReminderSlot.evening => eveningMinutes,
      };

  String slotLabel(ReminderSlot slot) => switch (slot) {
        ReminderSlot.morning => 'Morning',
        ReminderSlot.afternoon => 'Afternoon',
        ReminderSlot.evening => 'Evening',
      };
}