import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'data.dart';

const fastTypes = ['kaza', 'pazartesi', 'persembe', 'nafile', 'ramazan'];
const fastNames = {
  'kaza': 'Kaza orucu',
  'pazartesi': 'Pazartesi orucu',
  'persembe': 'Perşembe orucu',
  'nafile': 'Nafile oruç',
  'ramazan': 'Ramazan orucu',
};

String dayStr(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

class FastEntry {
  FastEntry(this.date, this.type);
  String date; // yyyy-mm-dd
  String type;
  Map<String, dynamic> toJson() => {'d': date, 't': type};
  factory FastEntry.fromJson(Map<String, dynamic> j) => FastEntry(j['d'] as String, j['t'] as String);
}

class Fasts extends ChangeNotifier {
  Fasts._();
  static final Fasts i = Fasts._();

  int kazaTotal = 0;
  List<FastEntry> list = [];

  Future<void> load() async {
    try {
      final s = Store.i.prefs.getString('fasts');
      if (s != null) {
        final j = jsonDecode(s) as Map<String, dynamic>;
        kazaTotal = (j['total'] as int?) ?? 0;
        list = ((j['list'] as List?) ?? []).map((e) => FastEntry.fromJson(e as Map<String, dynamic>)).toList();
        _sort();
      }
    } catch (_) {}
    _push();
  }

  void _sort() => list.sort((a, b) => b.date.compareTo(a.date));

  int count(String t) => list.where((e) => e.type == t).length;
  int get kazaDone => count('kaza');
  int get kazaLeft => math.max(0, kazaTotal - kazaDone);
  double get kazaRatio => kazaTotal <= 0 ? 0 : math.min(1.0, kazaDone / kazaTotal);
  FastEntry? onDay(String d) {
    for (final e in list) {
      if (e.date == d) return e;
    }
    return null;
  }

  Future<void> _save() async {
    await Store.i.prefs.setString('fasts', jsonEncode({'total': kazaTotal, 'list': list.map((e) => e.toJson()).toList()}));
    await _push();
    notifyListeners();
  }

  Future<void> _push() async {
    try {
      await Store.i.prefs.setString(
          'fast_json',
          jsonEncode({
            'total': kazaTotal,
            'kaza': kazaDone,
            'left': kazaLeft,
            'pzt': count('pazartesi'),
            'per': count('persembe'),
            'naf': count('nafile'),
            'ram': count('ramazan'),
            'last': list.take(3).map((e) => e.toJson()).toList(),
          }));
      await nativeCh.invokeMethod('updateWidget');
    } catch (_) {}
  }

  // one fast per day: adding to a day that already has one replaces it
  Future<void> add(String date, String type) async {
    list.removeWhere((e) => e.date == date);
    list.add(FastEntry(date, type));
    _sort();
    await _save();
  }

  Future<void> remove(FastEntry e) async {
    list.remove(e);
    await _save();
  }

  Future<void> setTotal(int n) async {
    kazaTotal = math.max(0, n);
    await _save();
  }
}
