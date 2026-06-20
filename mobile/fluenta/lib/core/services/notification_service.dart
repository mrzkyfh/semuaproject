import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Pengingat belajar harian berbasis local notification.
///
/// Preferensi (aktif/jam/menit) disimpan di SharedPreferences sehingga jadwal
/// dapat dipasang ulang setelah aplikasi dibuka kembali.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _kEnabled = 'reminder_enabled';
  static const _kHour = 'reminder_hour';
  static const _kMinute = 'reminder_minute';
  static const int _dailyReminderId = 1001;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    // Zona waktu untuk penjadwalan yang akurat.
    tz.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('NotificationService: gagal set timezone lokal: $e');
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _plugin.initialize(
      settings: const InitializationSettings(android: androidInit, iOS: iosInit),
    );

    _initialized = true;

    // Pasang ulang jadwal bila user sebelumnya mengaktifkan pengingat.
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_kEnabled) ?? false) {
      await _schedule(
        prefs.getInt(_kHour) ?? 19,
        prefs.getInt(_kMinute) ?? 0,
      );
    }
  }

  /// Meminta izin notifikasi (Android 13+ & iOS). Mengembalikan true bila
  /// diizinkan (atau platform tidak memerlukan izin eksplisit).
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? true;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          true;
    }
    return true;
  }

  // ── Preferensi ──────────────────────────────────────────────────────────────
  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kEnabled) ?? false;
  }

  Future<TimeOfDayValue> reminderTime() async {
    final prefs = await SharedPreferences.getInstance();
    return TimeOfDayValue(
      hour: prefs.getInt(_kHour) ?? 19,
      minute: prefs.getInt(_kMinute) ?? 0,
    );
  }

  /// Mengaktifkan pengingat harian pada [hour]:[minute]. Mengembalikan false
  /// bila izin ditolak.
  Future<bool> enableReminder(int hour, int minute) async {
    await init();
    final granted = await requestPermission();
    if (!granted) return false;

    await _schedule(hour, minute);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEnabled, true);
    await prefs.setInt(_kHour, hour);
    await prefs.setInt(_kMinute, minute);
    return true;
  }

  Future<void> disableReminder() async {
    await _plugin.cancel(id: _dailyReminderId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEnabled, false);
  }

  // ── Internal ──────────────────────────────────────────────────────────────
  Future<void> _schedule(int hour, int minute) async {
    await _plugin.zonedSchedule(
      id: _dailyReminderId,
      title: 'Waktunya belajar! 🔥',
      body: 'Jaga streak-mu — selesaikan satu sesi singkat di Fluenta hari ini.',
      scheduledDate: _nextInstanceOf(hour, minute),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Pengingat Harian',
          channelDescription: 'Pengingat belajar harian Fluenta',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // ulang tiap hari
    );
  }

  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}

/// Nilai jam:menit sederhana (menghindari ketergantungan ke widget TimeOfDay
/// di layer service).
class TimeOfDayValue {
  final int hour;
  final int minute;
  const TimeOfDayValue({required this.hour, required this.minute});
}
