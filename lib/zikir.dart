import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'fasts.dart' show dayStr;
import 'l10n.dart';
import 'oruc.dart' show glass;

const _bg1 = Color(0xFF06161F);
const _bg2 = Color(0xFF0B3340);
const _mint = Color(0xFF34E0A1);
const _sun = Color(0xFFFFC857);
const _dim = Color(0xFFA9C2CC);

const _builtin = {'subhan': 33, 'hamd': 33, 'ekber': 33, 'tevhid': 100, 'istigfar': 100, 'salavat': 100, 'serbest': 0};
const _arabic = {
  'subhan': 'سبحان الله',
  'hamd': 'الحمد لله',
  'ekber': 'الله أكبر',
  'tevhid': 'لا إله إلا الله',
  'istigfar': 'أستغفر الله',
  'salavat': 'اللهم صل على سيدنا محمد',
};

class ZikirItem {
  ZikirItem(this.id, this.custom, this.goal, {this.count = 0, this.rounds = 0, this.total = 0});
  final String id; // built-in key, or '' for an own dhikr
  final String custom; // name of an own dhikr
  int goal; // 0 = no goal
  int count;
  int rounds;
  int total;

  bool get own => id.isEmpty;
  String get name => own ? custom : L.t('zk_$id');
  bool get done => goal > 0 && count >= goal;

  Map<String, dynamic> toJson() => {'id': id, 'custom': custom, 'name': name, 'goal': goal, 'c': count, 'r': rounds, 't': total};
  factory ZikirItem.fromJson(Map<String, dynamic> j) => ZikirItem(
        (j['id'] as String?) ?? '',
        (j['custom'] as String?) ?? '',
        (j['goal'] as int?) ?? 0,
        count: (j['c'] as int?) ?? 0,
        rounds: (j['r'] as int?) ?? 0,
        total: (j['t'] as int?) ?? 0,
      );
}

/// Dhikr counter state. The home screen widget (ZikirWidget.kt) reads and writes the same json with the same rules.
class Zikir extends ChangeNotifier {
  Zikir._();
  static final Zikir i = Zikir._();

  List<ZikirItem> items = [for (final e in _builtin.entries) ZikirItem(e.key, '', e.value)];
  int cur = 0;
  bool vib = true;
  String _day = '';
  int _dayn = 0;

  ZikirItem get item => items[cur];
  int get today => _day == dayStr(DateTime.now()) ? _dayn : 0;

  Future<void> _read() async {
    try {
      await Store.i.prefs.reload();
      final s = Store.i.prefs.getString('zikir_json');
      if (s == null) return;
      final j = jsonDecode(s) as Map<String, dynamic>;
      final l = ((j['items'] as List?) ?? []).map((e) => ZikirItem.fromJson(e as Map<String, dynamic>)).toList();
      if (l.isNotEmpty) items = l;
      cur = ((j['cur'] as int?) ?? 0).clamp(0, items.length - 1);
      vib = (j['vib'] as bool?) ?? true;
      _day = (j['day'] as String?) ?? '';
      _dayn = (j['dayn'] as int?) ?? 0;
    } catch (_) {}
  }

  Future<void> load() async {
    await _read();
    notifyListeners();
    await _save();
  }

  /// Writes the names again in the chosen language.
  Future<void> refreshWidget() => load();

  Future<void> _save() async {
    try {
      await Store.i.prefs.setString(
          'zikir_json',
          jsonEncode({
            'items': [for (final e in items) e.toJson()],
            'cur': cur,
            'vib': vib,
            'day': _day,
            'dayn': _dayn,
            'L': L.widgetLabels(),
          }));
      await nativeCh.invokeMethod('updateZikir');
    } catch (_) {}
  }

  Future<void> _changed() {
    notifyListeners();
    return _save();
  }

  void _buzz(bool strong) {
    if (vib) nativeCh.invokeMethod('zikirBuzz', {'strong': strong}).catchError((_) => null);
  }

  void tap() {
    final z = item;
    if (z.done) z.count = 0;
    z.count++;
    if (z.done) z.rounds++;
    z.total++;
    _dayn = today + 1;
    _day = dayStr(DateTime.now());
    _buzz(z.done);
    _changed();
  }

  void undo() {
    final z = item;
    if (z.count <= 0) return;
    if (z.done) z.rounds = math.max(0, z.rounds - 1);
    z.count--;
    z.total = math.max(0, z.total - 1);
    if (today > 0) _dayn--;
    _changed();
  }

  bool get canReset => today > 0 || items.any((e) => e.count > 0 || e.rounds > 0 || e.total > 0);

  /// 1 = counter and rounds of this dhikr, 2 = today's number, 3 = total of this dhikr, 4 = everything
  void reset(int what) {
    for (final e in what == 4 ? items : [item]) {
      if (what == 1 || what == 4) {
        e.count = 0;
        e.rounds = 0;
      }
      if (what == 3 || what == 4) e.total = 0;
    }
    if (what == 2 || what == 4) _dayn = 0;
    _changed();
  }

  void select(int n) {
    cur = n;
    _changed();
  }

  void setGoal(int g) {
    item.goal = math.max(0, g);
    if (item.done) item.count = 0;
    _changed();
  }

  void toggleVib() {
    vib = !vib;
    _buzz(false);
    _changed();
  }

  void add(String name, int goal) {
    items.add(ZikirItem('', name, math.max(0, goal)));
    cur = items.length - 1;
    _changed();
  }

  void removeCurrent() {
    if (!item.own) return;
    items.removeAt(cur);
    cur = math.min(cur, items.length - 1);
    _changed();
  }
}

class _Ring extends CustomPainter {
  _Ring(this.ratio, this.color);
  final double ratio;
  final Color color;

  @override
  void paint(Canvas c, Size s) {
    final w = s.width * 0.07;
    final rect = Offset(w / 2, w / 2) & Size(s.width - w, s.height - w);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = Color(0x24FFFFFF);
    c.drawArc(rect, 0, math.pi * 2, false, p);
    if (ratio > 0) c.drawArc(rect, -math.pi / 2, math.pi * 2 * ratio, false, p..color = color);
  }

  @override
  bool shouldRepaint(_Ring o) => o.ratio != ratio || o.color != color;
}

class ZikirPage extends StatelessWidget {
  const ZikirPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_bg1, _bg2])),
      child: LayoutBuilder(
        builder: (context, box) => ListenableBuilder(
          listenable: Zikir.i,
          builder: (context, _) {
            final k = Zikir.i;
            final z = k.item;
            final arabic = L.code == 'ar' ? null : _arabic[z.id];
            final d = math.max(190.0, math.min(box.maxWidth - 48, box.maxHeight - 392)).clamp(190.0, 420.0);
            return ListView(padding: EdgeInsets.fromLTRB(16, 14, 16, 20), children: [
              Row(children: [
                Expanded(child: Text(L.t('zk_title'), style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white))),
                if (z.own)
                  IconButton(tooltip: L.t('del'), onPressed: () => _askDelete(context, z), icon: Icon(Icons.delete_outline, color: _dim)),
                IconButton(
                  tooltip: k.vib ? L.t('zk_vib_on') : L.t('zk_vib_off'),
                  onPressed: k.toggleVib,
                  icon: Icon(k.vib ? Icons.vibration : Icons.mobile_off, color: k.vib ? _mint : _dim),
                ),
              ]),
              SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (var n = 0; n < k.items.length; n++)
                    Padding(
                      padding: EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(label: Text(k.items[n].name), selected: n == k.cur, onSelected: (_) => k.select(n)),
                    ),
                  ActionChip(avatar: Icon(Icons.add, size: 18), label: Text(L.t('zk_add')), onPressed: () => _askAdd(context)),
                ]),
              ),
              SizedBox(height: 10),
              Text(z.name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: _sun)),
              if (arabic != null) Text(arabic, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 20, color: Colors.white)),
              SizedBox(height: 10),
              Center(
                child: Semantics(
                  button: true,
                  label: '${z.count}. ${L.t('zk_tap')}',
                  excludeSemantics: true,
                  onTap: k.tap,
                  child: SizedBox(
                    width: d,
                    height: d,
                    child: Material(
                      color: Color(0x14FFFFFF),
                      shape: CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: k.tap,
                        child: CustomPaint(
                          painter: _Ring(z.goal <= 0 ? 0 : math.min(1.0, z.count / z.goal), z.done ? _sun : _mint),
                          child: Padding(
                            padding: EdgeInsets.all(d * 0.14),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Flexible(
                                child: FittedBox(
                                  child: Text('${z.count}', style: TextStyle(fontSize: d * 0.34, fontWeight: FontWeight.w800, color: Colors.white, height: 1.05)),
                                ),
                              ),
                              FittedBox(
                                child: Text(
                                  z.done ? '✓ ${L.t('zk_done')}' : (z.goal > 0 ? '/ ${z.goal}' : L.t('zk_tap')),
                                  style: TextStyle(fontSize: 18, color: z.done ? _sun : _dim, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 14),
              Row(children: [
                Expanded(child: _btn(Icons.undo, L.t('zk_undo'), z.count > 0 ? k.undo : null)),
                SizedBox(width: 8),
                Expanded(child: _btn(Icons.flag_outlined, L.t('zk_goal'), () => _askGoal(context, z))),
                SizedBox(width: 8),
                Expanded(child: _btn(Icons.restart_alt, L.t('zk_reset'), k.canReset ? () => _askReset(context) : null)),
              ]),
              SizedBox(height: 10),
              glass(
                Row(children: [
                  _stat(L.t('today'), k.today),
                  _stat(L.t('zk_rounds'), z.rounds),
                  _stat(L.t('zk_total'), z.total),
                ]),
                pad: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                radius: 18,
              ),
              SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: Color(0x44FFFFFF)), minimumSize: Size.fromHeight(48)),
                onPressed: () => _pin(context),
                icon: Icon(Icons.widgets_outlined),
                label: Text(L.t('zk_w_btn'), textAlign: TextAlign.center),
              ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _stat(String label, int n) => Expanded(
        child: Column(children: [
          Text('$n', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: _dim)),
        ]),
      );

  Widget _btn(IconData icon, String label, VoidCallback? onTap) => OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Color(0x44FFFFFF)),
          padding: EdgeInsets.symmetric(horizontal: 6),
          minimumSize: Size.fromHeight(44),
        ),
        onPressed: onTap,
        child: FittedBox(child: Row(children: [Icon(icon, size: 18), SizedBox(width: 6), Text(label)])),
      );

  Future<void> _pin(BuildContext context) async {
    var ok = false;
    try {
      ok = (await nativeCh.invokeMethod<bool>('pinWidget', {'type': 'zikir'})) ?? false;
    } catch (_) {}
    if (!ok && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.t('pin_fb'))));
  }

  Future<bool> _confirm(BuildContext context, String text, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(L.t('cancel'))),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(yes)),
          ],
        ),
      ) ??
      false;

  Future<void> _askReset(BuildContext context) async {
    final v = await showDialog<int>(
      context: context,
      builder: (d) => SimpleDialog(
        title: Text(L.t('zk_reset_t')),
        children: [
          for (final (n, key) in [(1, 'zk_reset_c'), (2, 'zk_reset_d'), (3, 'zk_reset_o'), (4, 'zk_reset_b')])
            SimpleDialogOption(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              onPressed: () => Navigator.pop(d, n),
              child: Text(L.t(key), style: TextStyle(fontSize: 17)),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: TextButton(onPressed: () => Navigator.pop(d), child: Text(L.t('cancel'))),
            ),
          ),
        ],
      ),
    );
    if (v != null) Zikir.i.reset(v);
  }

  Future<void> _askDelete(BuildContext context, ZikirItem z) async {
    if (await _confirm(context, L.f('zk_del_q', {'n': z.name}), L.t('del'))) Zikir.i.removeCurrent();
  }

  Future<void> _askGoal(BuildContext context, ZikirItem z) async {
    final c = TextEditingController(text: '${z.goal}');
    final v = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(L.t('zk_goal')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Wrap(spacing: 8, children: [
            for (final n in [33, 99, 100, 500, 1000]) ActionChip(label: Text('$n'), onPressed: () => Navigator.pop(d, '$n')),
          ]),
          SizedBox(height: 8),
          TextField(controller: c, keyboardType: TextInputType.number, decoration: InputDecoration(helperText: L.t('zk_goal_h'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(d, c.text), child: Text(L.t('save'))),
        ],
      ),
    );
    final n = int.tryParse((v ?? '').trim());
    if (n != null && n <= 1000000) Zikir.i.setGoal(n);
  }

  Future<void> _askAdd(BuildContext context) async {
    final name = TextEditingController();
    final goal = TextEditingController(text: '100');
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(L.t('zk_add')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, autofocus: true, maxLength: 40, decoration: InputDecoration(labelText: L.t('zk_name'))),
          TextField(controller: goal, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: L.t('zk_goal'), helperText: L.t('zk_goal_h'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(L.t('add'))),
        ],
      ),
    );
    final n = name.text.trim();
    if (ok == true && n.isNotEmpty) Zikir.i.add(n, math.min(1000000, int.tryParse(goal.text.trim()) ?? 0));
  }
}
