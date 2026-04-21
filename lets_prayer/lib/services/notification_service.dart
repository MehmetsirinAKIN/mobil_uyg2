import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'prayer_times_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  // Bildirim servisini başlat
  static Future<void> initialize() async {
    if (_initialized) return;

    // Timezone verilerini yükle
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    // Android ayarları
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // iOS ayarları
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  // Bildirime tıklandığında
  static void _onNotificationTapped(NotificationResponse response) {
    // Bildirime tıklandığında yapılacak işlemler
    print('Bildirime tıklandı: ${response.payload}');
  }

  // Namaz vakitleri için bildirimleri zamanla
  static Future<void> schedulePrayerNotifications() async {
    await initialize();

    // Önceki bildirimleri iptal et
    await _notifications.cancelAll();

    // Namaz vakitlerini al
    final prayerTimes = await PrayerTimesService.getPrayerTimes();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final prayerNames = {
      'İmsak': 'İmsak vakti yaklaşıyor',
      'Öğle': 'Öğle namazı vakti yaklaşıyor',
      'İkindi': 'İkindi namazı vakti yaklaşıyor',
      'Akşam': 'Akşam namazı vakti yaklaşıyor',
      'Yatsı': 'Yatsı namazı vakti yaklaşıyor',
    };

    int notificationId = 1;

    for (final entry in prayerTimes.entries) {
      final prayerName = entry.key;
      final timeStr = entry.value;

      // İmsak, Güneş, Öğle, İkindi, Akşam, Yatsı için bildirim
      if (prayerName == 'Güneş') continue; // Güneş için bildirim yok

      final parts = timeStr.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      // Bugünkü vakit
      DateTime scheduledDate = DateTime(today.year, today.month, today.day, hour, minute);
      
      // Eğer vakit geçtiyse yarınki vakti al
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      // 5 dakika önceden bildirim gönder
      final notificationTime = scheduledDate.subtract(const Duration(minutes: 5));

      // Bildirimi zamanla
      await _scheduleNotification(
        id: notificationId++,
        title: prayerNames[prayerName] ?? '$prayerName vakti',
        body: '$prayerName namazı için hazırlanın. Vakit: $timeStr',
        scheduledDate: notificationTime,
        payload: prayerName,
      );

      // Vakit geldiğinde de bildirim gönder
      await _scheduleNotification(
        id: notificationId++,
        title: '$prayerName vakti geldi',
        body: '$prayerName namazını kılma zamanı.',
        scheduledDate: scheduledDate,
        payload: prayerName,
      );
    }
  }

  // Bildirimi zamanla
  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    // Eğer geçmiş bir tarihse zamanlama
    if (scheduledDate.isBefore(DateTime.now())) {
      return;
    }

    final tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tzScheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'prayer_times_channel',
          'Namaz Vakitleri',
          channelDescription: 'Namaz vakitleri bildirimleri',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  // Bildirimleri iptal et
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Belirli bir bildirimi iptal et
  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // Bildirim izni iste (Android 13+)
  static Future<bool> requestPermissions() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }
}


