import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'alarms.dart';

const names = ['İmsak', 'Güneş', 'Öğle', 'İkindi', 'Akşam', 'Yatsı'];
const buildNo = int.fromEnvironment('BUILD', defaultValue: 0);
const repo = 'ibrahimsivas5826-afk/dartex-namaz';
const apkUrl = 'https://github.com/$repo/releases/latest/download/dartex-namaz.apk';
const nativeCh = MethodChannel('dartex/native');

// Ramazan: first and last day (Diyanet). For later years add a line.
const ramRanges = [
  ['2027-02-08', '2027-03-08'],
];

// Word of the day for the widgets (short ayet and hadis lines)
const widgetWords = [
  'Rabbim, ilmimi artır. (Taha 114)',
  'Bizi doğru yola ilet. (Fatiha 6)',
  'Din nasihattir. (Hadis, Müslim)',
  'Haya imandandır. (Hadis, Buhari)',
  'Allah kimseye gücünün yettiğinden fazlasını yüklemez. (Bakara 286)',
  'Şüphesiz zorlukla beraber bir kolaylık vardır. (İnşirah 6)',
  'Allah sabredenlerle beraberdir. (Bakara 153)',
  "Kalpler ancak Allah'ı anmakla huzur bulur. (Ra'd 28)",
  'Beni anın, ben de sizi anayım. (Bakara 152)',
  'Rabbim, göğsümü genişlet, işimi kolaylaştır. (Taha 25-26)',
  "Allah'a güvenene Allah yeter. (Talak 3)",
  'Rabbim, beni namazı devamlı kılanlardan eyle. (İbrahim 40)',
  'Rabbimiz, bize dünyada da ahirette de iyilik ver. (Bakara 201)',
  'Rabbim, verdiğin nimete şükretmemi sağla. (Neml 19)',
  'Ameller niyetlere göredir. (Hadis, Buhari)',
  'Temizlik imanın yarısıdır. (Hadis, Müslim)',
  'Güzel söz sadakadır. (Hadis, Buhari)',
  'Tebessüm sadakadır. (Hadis, Tirmizi)',
  'Kolaylaştırın, zorlaştırmayın. (Hadis, Buhari)',
  'Namaz, hayasızlıktan ve kötülükten alıkoyar. (Ankebut 45)',
  'Rabbimiz, unutursak ya da yanılırsak bizi sorumlu tutma. (Bakara 286)',
  "Rabbimiz, bizi bağışla ve bize acı. (A'râf 23)",
];

String two(int n) => n.toString().padLeft(2, '0');

class Place {
  Place(this.name, this.lat, this.lon, this.zone);
  String name;
  double lat;
  double lon;
  String zone;
  String get key => '${lat.toStringAsFixed(2)},${lon.toStringAsFixed(2)}';
  Map<String, dynamic> toJson() => {'n': name, 'a': lat, 'o': lon, 'z': zone};
  factory Place.fromJson(Map<String, dynamic> j) =>
      Place(j['n'] as String, (j['a'] as num).toDouble(), (j['o'] as num).toDouble(), j['z'] as String);
}

class SoundItem {
  SoundItem(this.key, this.name, {this.uri, this.raw});
  final String key;
  final String name;
  final String? uri; // a sound that the person added (system media address)
  final String? raw; // a sound that comes with the app
  Map<String, dynamic> toJson() => {'k': key, 'n': name, 'u': uri};
  factory SoundItem.fromJson(Map<String, dynamic> j) => SoundItem(j['k'] as String, j['n'] as String, uri: j['u'] as String?);
}

class AlarmCfg {
  AlarmCfg({this.on = false, this.pre = false, this.before = 10, this.sound = 'varsayilan', this.preSound = 'varsayilan'});
  bool on; // ring at the prayer time
  bool pre; // ring before the prayer time
  int before; // minutes before, for the "pre" alarm
  String sound;
  String preSound;
  Map<String, dynamic> toJson() => {'on': on, 'pre': pre, 'b': before, 's': sound, 'ps': preSound};
  factory AlarmCfg.fromJson(Map<String, dynamic> j) {
    if (j.containsKey('pre')) {
      return AlarmCfg(
          on: j['on'] as bool,
          pre: j['pre'] as bool,
          before: j['b'] as int,
          sound: j['s'] as String,
          preSound: (j['ps'] as String?) ?? (j['s'] as String));
    }
    // old format: one alarm, "b" minutes before (0 = at the time)
    final on = j['on'] as bool;
    final b = j['b'] as int;
    final snd = j['s'] as String;
    return AlarmCfg(on: on && b == 0, pre: on && b > 0, before: b > 0 ? b : 10, sound: snd, preSound: snd);
  }
}

class Hit {
  Hit(this.place, this.sub);
  final Place place;
  final String sub;
}

class Next {
  Next(this.day, this.idx, this.ms);
  final String day;
  final int idx;
  final int ms;
}

class Store extends ChangeNotifier {
  Store._();
  static final Store i = Store._();

  late SharedPreferences prefs;
  Place place = Place('İstanbul', 41.0082, 28.9784, 'Europe/Istanbul');
  bool auto = true;
  Map<String, List<int>> days = {};
  Map<String, List<int>> hij = {}; // day key -> [hijri day, hijri month, hijri year]
  String daysKey = '';
  List<AlarmCfg> alarms = List.generate(6, (_) => AlarmCfg());
  List<SoundItem> sounds = [];
  bool insistent = false;
  bool sahurOn = false; // sahur drum in Ramazan
  int sahurBefore = 60; // minutes before imsak
  String sahurSound = 'ramazan_davulcusu';
  String status = '';
  bool busy = false;
  int? latest;

  List<SoundItem> get allSounds => [
        SoundItem('varsayilan', 'Telefonun alarm sesi'),
        SoundItem('davul', 'Davul (örnek)', raw: 'davul'),
        SoundItem('ramazan_davulcusu', 'Ramazan davulcusu', raw: 'ramazan_davulcusu'),
        SoundItem('ezan_1', 'Ezan 1', raw: 'ezan_1'),
        SoundItem('ezan_2', 'Ezan 2', raw: 'ezan_2'),
        SoundItem('ezan_3', 'Ezan 3', raw: 'ezan_3'),
        ...sounds,
      ];

  tz.Location get loc {
    try {
      return tz.getLocation(place.zone);
    } catch (_) {
      return tz.getLocation('Europe/Istanbul');
    }
  }

  void touch() => notifyListeners();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    prefs = await SharedPreferences.getInstance();
    try {
      final s = prefs.getString('cfg');
      if (s != null) {
        final j = jsonDecode(s) as Map<String, dynamic>;
        place = Place.fromJson(j['place'] as Map<String, dynamic>);
        auto = j['auto'] as bool;
        insistent = (j['insistent'] as bool?) ?? false;
        sahurOn = (j['sahurOn'] as bool?) ?? false;
        sahurBefore = (j['sahurBefore'] as int?) ?? 60;
        sahurSound = (j['sahurSound'] as String?) ?? 'ramazan_davulcusu';
        alarms = (j['alarms'] as List).map((e) => AlarmCfg.fromJson(e as Map<String, dynamic>)).toList();
        sounds = (j['sounds'] as List).map((e) => SoundItem.fromJson(e as Map<String, dynamic>)).toList();
        daysKey = (j['daysKey'] as String?) ?? '';
      }
      final d = prefs.getString('days');
      if (d != null) {
        final j = jsonDecode(d) as Map<String, dynamic>;
        days = j.map((k, v) => MapEntry(k, (v as List).map((e) => e as int).toList()));
      }
      final h = prefs.getString('hij');
      if (h != null) {
        final j = jsonDecode(h) as Map<String, dynamic>;
        hij = j.map((k, v) => MapEntry(k, (v as List).map((e) => e as int).toList()));
      }
    } catch (_) {}
    try {
      await Alarms.init();
    } catch (_) {}
  }

  Future<void> save() async {
    await prefs.setString(
        'cfg',
        jsonEncode({
          'place': place.toJson(),
          'auto': auto,
          'insistent': insistent,
          'sahurOn': sahurOn,
          'sahurBefore': sahurBefore,
          'sahurSound': sahurSound,
          'alarms': alarms.map((a) => a.toJson()).toList(),
          'sounds': sounds.map((s) => s.toJson()).toList(),
          'daysKey': daysKey,
        }));
    await prefs.setString('days', jsonEncode(days));
    await prefs.setString('hij', jsonEncode(hij));
  }

  // ---------------------------------------------------------------- time helpers
  String hm(int ms) {
    final d = tz.TZDateTime.fromMillisecondsSinceEpoch(loc, ms);
    return '${two(d.hour)}:${two(d.minute)}';
  }

  String dayKey(tz.TZDateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';
  String get today => dayKey(tz.TZDateTime.now(loc));

  static int dayNumber(String key) {
    final p = key.split('-');
    return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2])).millisecondsSinceEpoch ~/ 86400000;
  }

  List<String>? get ram {
    final t = today;
    for (final r in ramRanges) {
      if (r[1].compareTo(t) >= 0) return r;
    }
    return null;
  }

  bool inRam(String key) {
    for (final r in ramRanges) {
      if (key.compareTo(r[0]) >= 0 && key.compareTo(r[1]) <= 0) return true;
    }
    return false;
  }

  String nameOf(int idx, String dayKeyStr) => (idx == 4 && inRam(dayKeyStr)) ? 'İftar' : names[idx];

  Next? next() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final keys = days.keys.toList()..sort();
    for (final k in keys) {
      final v = days[k]!;
      for (var i = 0; i < 6; i++) {
        if (v[i] > now) return Next(k, i, v[i]);
      }
    }
    return null;
  }

  // ---------------------------------------------------------------- places
  Future<Place?> _locate() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return null;
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      Position? pos = await Geolocator.getLastKnownPosition();
      pos ??= await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 20)));
      var name = 'Konumum';
      try {
        await setLocaleIdentifier('tr_TR');
        final pm = await placemarkFromCoordinates(pos.latitude, pos.longitude);
        if (pm.isNotEmpty) {
          final p = pm.first;
          final a = (p.administrativeArea ?? '').trim();
          final l = (p.locality ?? '').trim();
          name = a.isNotEmpty ? a : (l.isNotEmpty ? l : name);
        }
      } catch (_) {}
      return Place(name, pos.latitude, pos.longitude, place.zone);
    } catch (_) {
      return null;
    }
  }

  Future<List<Hit>> search(String q) async {
    final r = await http
        .get(Uri.parse('https://geocoding-api.open-meteo.com/v1/search?count=8&language=tr&format=json&name=${Uri.encodeQueryComponent(q)}'))
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw Exception('http ${r.statusCode}');
    final res = (jsonDecode(r.body)['results'] as List?) ?? [];
    return res.map((g) {
      final m = g as Map<String, dynamic>;
      final sub = [m['admin1'], m['country']].where((x) => x != null && '$x'.isNotEmpty).join(', ');
      return Hit(Place(m['name'] as String, (m['latitude'] as num).toDouble(), (m['longitude'] as num).toDouble(),
          (m['timezone'] as String?) ?? 'Europe/Istanbul'), sub);
    }).toList();
  }

  Future<void> setManual(Place p) async {
    place = p;
    auto = false;
    days = {};
    daysKey = '';
    await save();
    notifyListeners();
    await refresh();
  }

  Future<void> setAuto(bool on) async {
    auto = on;
    await save();
    notifyListeners();
    if (on) await refresh();
  }

  // ---------------------------------------------------------------- times
  Future<void> _fetchMonth(int y, int m, Map<String, List<int>> out) async {
    final r = await http
        .get(Uri.parse('https://api.aladhan.com/v1/calendar/$y/$m?latitude=${place.lat}&longitude=${place.lon}&method=13'))
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw Exception('http ${r.statusCode}');
    final data = jsonDecode(r.body)['data'] as List;
    for (final e in data) {
      final zone = e['meta']['timezone'] as String;
      final l = tz.getLocation(zone);
      place.zone = zone;
      final g = (e['date']['gregorian']['date'] as String).split('-'); // dd-mm-yyyy
      final t = e['timings'] as Map;
      final list = <int>[];
      for (final k in ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
        final mt = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(t[k] as String)!;
        list.add(tz
            .TZDateTime(l, int.parse(g[2]), int.parse(g[1]), int.parse(g[0]), int.parse(mt.group(1)!), int.parse(mt.group(2)!))
            .millisecondsSinceEpoch);
      }
      final key = '${g[2]}-${g[1]}-${g[0]}';
      out[key] = list;
      try {
        final h = e['date']['hijri'];
        hij[key] = [int.parse(h['day'] as String), (h['month']['number'] as num).toInt(), int.parse(h['year'] as String)];
      } catch (_) {}
    }
  }

  Future<void> refresh() async {
    if (busy) return;
    busy = true;
    status = 'Güncelleniyor...';
    notifyListeners();
    try {
      if (auto) {
        final p = await _locate();
        if (p != null) {
          place = p;
        } else {
          status = 'Konum alınamadı, kayıtlı şehir kullanılıyor';
        }
      }
      if (daysKey != place.key) {
        days = {};
        hij = {};
        daysKey = place.key;
      }
      final now = tz.TZDateTime.now(loc);
      final want = <String>{};
      void add(int y, int m) {
        while (m > 12) {
          m -= 12;
          y++;
        }
        want.add('$y-$m');
      }

      add(now.year, now.month);
      add(now.year, now.month + 1);
      final t = dayKey(now);
      for (final r in ramRanges) {
        if (r[1].compareTo(t) >= 0) {
          for (final s in [r[0], r[1]]) {
            final p = s.split('-');
            add(int.parse(p[0]), int.parse(p[1]));
          }
        }
      }
      final fresh = <String, List<int>>{};
      for (final w in want) {
        final p = w.split('-');
        await _fetchMonth(int.parse(p[0]), int.parse(p[1]), fresh);
      }
      days.addAll(fresh);
      final cut = dayKey(now.subtract(const Duration(days: 2)));
      days.removeWhere((k, v) => k.compareTo(cut) < 0 && !inRam(k));
      hij.removeWhere((k, v) => k.compareTo(cut) < 0 && !inRam(k));
      if (!status.startsWith('Konum')) status = '';
    } catch (e) {
      status = 'İnternet yok ya da vakitler alınamadı; kayıtlı vakitler gösteriliyor';
    }
    busy = false;
    await save();
    notifyListeners();
    await afterChange();
  }

  Future<void> afterChange() async {
    try {
      await Alarms.scheduleAll(this);
    } catch (e) {
      status = 'Alarmlar kurulamadı: izinleri kontrol et';
      notifyListeners();
    }
    await pushWidget();
  }

  Future<void> pushWidget() async {
    final r = ram;
    await prefs.setString(
        'widget_json',
        jsonEncode({
          'city': place.name,
          'zone': place.zone,
          'days': days,
          'hij': hij,
          'words': widgetWords,
          'ramStart': r == null ? '' : r[0],
          'ramEnd': r == null ? '' : r[1],
        }));
    try {
      await nativeCh.invokeMethod('updateWidget');
    } catch (_) {}
  }

  // ---------------------------------------------------------------- alarms and sounds
  Future<void> changed() async {
    await save();
    notifyListeners();
    await afterChange();
  }

  Future<int> addSound() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.audio, allowMultiple: true);
    if (r == null || r.files.isEmpty) return 0;
    var n = 0;
    for (final f in r.files) {
      if (f.path == null) continue;
      if (await _register(f.path!, f.name)) n++;
    }
    if (n > 0) {
      await save();
      notifyListeners();
    }
    return n;
  }

  Future<bool> _register(String path, String name) async {
    try {
      final uri = await nativeCh.invokeMethod<String>('addSound', {'path': path, 'name': name});
      if (uri == null) return false;
      sounds.add(SoundItem(
          '${DateTime.now().microsecondsSinceEpoch}', name.replaceAll(RegExp(r'\.[^.]+$'), ''),
          uri: uri));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Downloads a sound from a link (mp3, wav, ogg, m4a) and adds it to the list.
  Future<bool> addSoundFromUrl(String url) async {
    try {
      final u = Uri.parse(url.trim());
      if (!u.hasScheme) return false;
      final r = await http.get(u).timeout(const Duration(seconds: 60));
      if (r.statusCode != 200 || r.bodyBytes.length < 2000) return false;
      var name = Uri.decodeComponent(u.pathSegments.isNotEmpty ? u.pathSegments.last : 'ezan');
      if (!RegExp(r'\.(mp3|wav|ogg|m4a|aac)$', caseSensitive: false).hasMatch(name)) name = '$name.mp3';
      final f = File('${Directory.systemTemp.path}/$name');
      await f.writeAsBytes(r.bodyBytes);
      final ok = await _register(f.path, name);
      try {
        await f.delete();
      } catch (_) {}
      if (ok) {
        await save();
        notifyListeners();
      }
      return ok;
    } catch (_) {
      return false;
    }
  }

  Future<void> removeSound(SoundItem s) async {
    sounds.removeWhere((x) => x.key == s.key);
    for (final a in alarms) {
      if (a.sound == s.key) a.sound = 'varsayilan';
      if (a.preSound == s.key) a.preSound = 'varsayilan';
    }
    await changed();
  }

  // ---------------------------------------------------------------- update notice
  Future<void> checkUpdate() async {
    try {
      final r = await http
          .get(Uri.parse('https://api.github.com/repos/$repo/releases/tags/son-surum'), headers: {'Accept': 'application/vnd.github+json'})
          .timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return;
      final m = RegExp(r'surum:(\d+)').firstMatch('${jsonDecode(r.body)['body'] ?? ''}');
      if (m != null) {
        latest = int.parse(m.group(1)!);
        notifyListeners();
      }
    } catch (_) {}
  }

  bool get updateAvailable => buildNo > 0 && latest != null && latest! > buildNo;
}
