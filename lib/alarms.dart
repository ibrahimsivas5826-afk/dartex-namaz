import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'data.dart';

class Alarms {
  static final plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    await plugin.initialize(const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')));
  }

  static AndroidFlutterLocalNotificationsPlugin? get android =>
      plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  static Future<void> askPermissions() async {
    final a = android;
    await a?.requestNotificationsPermission();
    await a?.requestExactAlarmsPermission();
  }

  static AndroidNotificationSound _sound(SoundItem s) {
    if (s.raw != null) return RawResourceAndroidNotificationSound(s.raw);
    if (s.uri != null) return UriAndroidNotificationSound(s.uri!);
    return UriAndroidNotificationSound('content://settings/system/alarm_alert');
  }

  static Future<NotificationDetails> _details(SoundItem s, bool insistent, Set<String> made) async {
    final id = 'vakit2_${s.key}';
    final name = 'Vakit: ${s.name}';
    final snd = _sound(s);
    if (!made.contains(id)) {
      await android?.createNotificationChannel(AndroidNotificationChannel(
        id,
        name,
        description: 'Namaz vakti alarmları',
        importance: Importance.max,
        playSound: true,
        sound: snd,
        enableVibration: true,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ));
      made.add(id);
    }
    return NotificationDetails(
      android: AndroidNotificationDetails(
        id,
        name,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: snd,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        category: AndroidNotificationCategory.alarm,
        additionalFlags: insistent ? Int32List.fromList(<int>[4]) : null,
        autoCancel: true,
      ),
    );
  }

  static SoundItem _find(Store st, String key) {
    final all = st.allSounds;
    return all.firstWhere((x) => x.key == key, orElse: () => all.first);
  }

  static Future<void> test(Store st, SoundItem s) async {
    final d = await _details(s, false, <String>{});
    await plugin.show(1, 'Deneme', 'Ses böyle çalacak', d);
  }

  static Future<void> scheduleAll(Store st) async {
    await plugin.cancelAll();
    if (!st.alarms.any((a) => a.on || a.pre) && !st.sahurOn) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final keys = st.days.keys.toList()..sort();
    final made = <String>{};

    Future<void> put(int id, String title, String body, int at, SoundItem s) async {
      if (at <= now + 5000) return;
      final d = await _details(s, st.insistent, made);
      final when = tz.TZDateTime.fromMillisecondsSinceEpoch(tz.UTC, at);
      try {
        await plugin.zonedSchedule(id, title, body, when, d, androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);
      } catch (_) {
        await plugin.zonedSchedule(id, title, body, when, d, androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
      }
    }

    if (st.sahurOn) {
      for (final k in keys) {
        if (!st.inRam(k)) continue;
        final v = st.days[k]!;
        final base = Store.dayNumber(k) % 100000 * 20;
        await put(base + 16, 'Sahur vakti', 'Sahura kalk · imsak ${st.hm(v[0])} · ${st.place.name}', v[0] - st.sahurBefore * 60000,
            _find(st, st.sahurSound));
      }
    }

    for (final k in keys.take(22)) {
      final v = st.days[k]!;
      for (var i = 0; i < 6; i++) {
        final a = st.alarms[i];
        final n = st.nameOf(i, k);
        final body = '${st.hm(v[i])} · ${st.place.name}';
        final base = Store.dayNumber(k) % 100000 * 20;
        if (a.on) await put(base + i, '$n vakti', body, v[i], _find(st, a.sound));
        if (a.pre) {
          await put(base + 10 + i, '$n vaktine ${a.before} dakika kaldı', body, v[i] - a.before * 60000, _find(st, a.preSound));
        }
      }
    }
  }
}
