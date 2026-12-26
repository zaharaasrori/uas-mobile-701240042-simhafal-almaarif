
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings: settings);
  }

  Future<void> mintaIzin() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await android?.requestNotificationsPermission();
  }

  Future<void> tesNotifikasi() async {
    await _notifications.show(
      id: 101,
      title: 'Tes SIMAHFAL',
      body: 'Notifikasi SIMAHFAL berhasil ditampilkan.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'rekap_orang_tua',
          'Pengingat Rekap Orang Tua',
          channelDescription: 'Pengingat jadwal pengiriman laporan santri',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> jadwalkanPengingat({
    required DateTime tanggal,
    required int jam,
    required int menit,
  }) async {
    await _notifications.cancel(id: 100);

    final jadwal = tz.TZDateTime(
      tz.local,
      tanggal.year,
      tanggal.month,
      tanggal.day,
      jam,
      menit,
    );

    final sekarang = tz.TZDateTime.now(tz.local);

    if (!jadwal.isAfter(sekarang)) {
      throw Exception('Tanggal dan jam pengingat harus di masa depan.');
    }

    await _notifications.zonedSchedule(
      id: 100,
      title: 'Pengingat Rekap SIMAHFAL',
      body: 'Saatnya mengirim laporan hafalan dan presensi kepada orang tua.',
      scheduledDate: jadwal,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'rekap_orang_tua',
          'Pengingat Rekap Orang Tua',
          channelDescription: 'Pengingat jadwal pengiriman laporan santri',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> batalkanPengingat() async {
    await _notifications.cancel(id: 100);
  }
}
