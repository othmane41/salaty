import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // Identifiants fixes par prière pour pouvoir annuler/reprogrammer.
  static const int _idFajr = 1;
  static const int _idSunrise = 2;
  static const int _idDhuhr = 3;
  static const int _idAsr = 4;
  static const int _idMaghrib = 5;
  static const int _idIsha = 6;

  // ── Initialisation ────────────────────────────────────────────────────────

  /// Initialise le plugin et demande les permissions nécessaires.
  /// À appeler une seule fois au démarrage de l'application (dans main()).
  static Future<void> initialize() async {
    // Charger les données de fuseaux horaires pour les notifications planifiées.
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Demande explicite de permission sur Android 13+.
    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();

    // Demande de permission sur iOS.
    final iosPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // ── Programmation des notifications ──────────────────────────────────────

  /// Programme une notification pour chacune des 6 prières du jour.
  /// Les notifications déjà passées sont ignorées automatiquement.
  static Future<void> scheduleAdhanNotifications(PrayerTimes times) async {
    // Annuler d'abord les notifications existantes pour éviter les doublons.
    await cancelAll();

    final prayers = <int, _PrayerInfo>{
      _idFajr: _PrayerInfo('Fajr', 'وقت صلاة الفجر', times.fajr),
      _idSunrise: _PrayerInfo('Shurûq', 'وقت شروق الشمس', times.sunrise),
      _idDhuhr: _PrayerInfo('Dhuhr', 'وقت صلاة الظهر', times.dhuhr),
      _idAsr: _PrayerInfo('Asr', 'وقت صلاة العصر', times.asr),
      _idMaghrib: _PrayerInfo('Maghrib', 'وقت صلاة المغرب', times.maghrib),
      _idIsha: _PrayerInfo('Isha', 'وقت صلاة العشاء', times.isha),
    };

    final now = DateTime.now();

    for (final entry in prayers.entries) {
      final id = entry.key;
      final info = entry.value;

      // Ignorer les prières déjà passées.
      if (info.time.isBefore(now)) continue;

      await _scheduleNotification(
        id: id,
        title: 'Adhan — ${info.name}',
        body: info.arabicName,
        scheduledTime: info.time,
      );
    }
  }

  /// Annule toutes les notifications programmées.
  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  /// Annule la notification d'une prière spécifique par son identifiant.
  static Future<void> cancelById(int id) async {
    await _plugin.cancel(id);
  }

  // ── Helpers internes ──────────────────────────────────────────────────────

  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    final tzScheduled = tz.TZDateTime.from(scheduledTime, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'adhan_channel',
      'Adhan',
      channelDescription: 'Notifications des horaires de prière',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzScheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static void _onNotificationTap(NotificationResponse response) {
    // Callback lors du tap sur une notification.
    // Peut être étendu pour naviguer vers l'écran des prières.
    // ignore: avoid_print
    print('[NotificationService] Notification tappée : ${response.id}');
  }
}

// ── Modèle interne ────────────────────────────────────────────────────────────

class _PrayerInfo {
  final String name;
  final String arabicName;
  final DateTime time;

  const _PrayerInfo(this.name, this.arabicName, this.time);
}
