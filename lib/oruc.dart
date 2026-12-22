import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'fasts.dart';
import 'l10n.dart';

const _bg1 = Color(0xFF06161F);
const _bg2 = Color(0xFF0B3340);
const _mint = Color(0xFF34E0A1);
const _sun = Color(0xFFFFC857);
const _glass = Color(0x1AFFFFFF);
const _dim = Color(0xFFA9C2CC);

String niceDate(String d) {
  final now = DateTime.now();
  if (d == dayStr(now)) return L.t('today');
  if (d == dayStr(now.subtract(Duration(days: 1)))) return L.t('yesterday');
  final p = d.split('-');
  return '${int.parse(p[2])} ${L.monthShort(int.parse(p[1]))}';
}

IconData typeIcon(String t) {
  switch (t) {
    case 'kaza':
      return Icons.event_repeat;
    case 'pazartesi':
      return Icons.looks_one_outlined;
    case 'persembe':
      return Icons.looks_4_outlined;
    case 'ramazan':
      return Icons.nights_stay_outlined;
    default:
      return Icons.favorite_border;
  }
}

class RingPainter extends CustomPainter {
  RingPainter(this.ratio);
  final double ratio;

  @override
  void paint(Canvas c, Size s) {
    const w = 14.0;
    final rect = const Offset(w / 2, w / 2) & Size(s.width - w, s.height - w);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = const Color(0x24FFFFFF);
    c.drawArc(rect, 0, math.pi * 2, false, track);
    if (ratio > 0) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: [Color(0xFF1FBF86), Color(0xFF8CFFD3)],
        ).createShader(rect);
      c.drawArc(rect, -math.pi / 2, math.pi * 2 * ratio, false, p);
    }
  }

  @override
  bool shouldRepaint(RingPainter o) => o.ratio != ratio;
}

Widget glass(Widget child, {EdgeInsets pad = const EdgeInsets.all(16), double radius = 24, Color color = _glass}) => Container(
      width: double.infinity,
      padding: pad,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Color(0x14FFFFFF)),
      ),
      child: child,
    );

class OrucPage extends StatelessWidget {
  OrucPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_bg1, _bg2])),
      child: ListenableBuilder(
        listenable: Fasts.i,
        builder: (context, _) {
          final f = Fasts.i;
          final todayDone = f.onDay(dayStr(DateTime.now())) != null;
          return ListView(padding: EdgeInsets.fromLTRB(16, 18, 16, 24), children: [
            Row(children: [
              Expanded(child: Text(L.t('my_fasts'), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white))),
              IconButton(
                tooltip: L.t('adj_debt'),
                onPressed: () => askTotal(context),
                icon: Icon(Icons.tune, color: _dim),
              ),
            ]),
            SizedBox(height: 10),
            glass(
              Row(children: [
                SizedBox(
                  width: 132,
                  height: 132,
                  child: Stack(alignment: Alignment.center, children: [
                    Positioned.fill(child: CustomPaint(painter: RingPainter(f.kazaRatio))),
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('${f.kazaLeft}', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white, height: 1)),
                      SizedBox(height: 2),
                      Text(L.t('days_left'), style: TextStyle(fontSize: 12, color: _dim)),
                    ]),
                  ]),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(L.t('kaza_t'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                    SizedBox(height: 4),
                    Text(
                      f.kazaTotal == 0 ? L.t('enter_debt_hint') : L.f('kaza_prog', {'d': f.kazaDone, 't': f.kazaTotal, 'p': (f.kazaRatio * 100).round()}),
                      style: TextStyle(color: _dim),
                    ),
                    SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      if (f.kazaTotal == 0)
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: _mint, foregroundColor: Colors.black),
                          onPressed: () => askTotal(context),
                          child: Text(L.t('enter_debt')),
                        )
                      else
                        FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: _mint, foregroundColor: Colors.black),
                          onPressed: todayDone ? null : () => Fasts.i.add(dayStr(DateTime.now()), 'kaza'),
                          icon: Icon(Icons.check),
                          label: Text(todayDone ? L.t('today_done') : L.t('fasted_today')),
                        ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: Color(0x55FFFFFF))),
                        onPressed: () => askAdd(context),
                        icon: Icon(Icons.add),
                        label: Text(L.t('add_debt')),
                      ),
                    ]),
                  ]),
                ),
              ]),
              radius: 28,
            ),
            SizedBox(height: 12),
            Row(children: [
              Expanded(child: tile(context, 'pazartesi', L.t('tile_pazartesi'), f.count('pazartesi'))),
              SizedBox(width: 12),
              Expanded(child: tile(context, 'persembe', L.t('tile_persembe'), f.count('persembe'))),
            ]),
            SizedBox(height: 12),
            Row(children: [
              Expanded(child: tile(context, 'nafile', L.t('tile_nafile'), f.count('nafile'))),
              SizedBox(width: 12),
              Expanded(child: tile(context, 'ramazan', L.t('tile_ramazan'), f.count('ramazan'))),
            ]),
            SizedBox(height: 12),
            glass(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(L.t('recent'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _sun)),
              SizedBox(height: 8),
              if (f.list.isEmpty) Text(L.t('no_record'), style: TextStyle(color: _dim)),
              for (final e in f.list.take(3))
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 5),
                  child: Row(children: [
                    Icon(typeIcon(e.type), size: 20, color: _mint),
                    SizedBox(width: 10),
                    Expanded(child: Text(fastName(e.type), style: TextStyle(color: Colors.white))),
                    Text(niceDate(e.date), style: TextStyle(color: _dim)),
                  ]),
                ),
            ])),
            SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: Color(0x44FFFFFF)), minimumSize: Size.fromHeight(50)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryPage())),
                  icon: Icon(Icons.history),
                  label: Text(L.t('see_history')),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _sun, foregroundColor: Colors.black, minimumSize: Size.fromHeight(50)),
                  onPressed: () => addSheet(context),
                  icon: Icon(Icons.add),
                  label: Text(L.t('add_fast')),
                ),
              ),
            ]),
          ]);
        },
      ),
    );
  }

  Widget tile(BuildContext context, String type, String label, int n) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => addSheet(context, type: type),
      child: glass(
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(typeIcon(type), size: 20, color: _mint),
            SizedBox(width: 8),
            Expanded(child: Text(label, style: TextStyle(color: _dim, fontWeight: FontWeight.w600), maxLines: 1)),
          ]),
          SizedBox(height: 8),
          Text('$n', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white, height: 1)),
          SizedBox(height: 2),
          Text(L.t('unit_days'), style: TextStyle(fontSize: 12, color: _dim)),
        ]),
      ),
    );
  }

  Future<void> askAdd(BuildContext context) async {
    final c = TextEditingController(text: '1');
    final v = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(L.t('add_debt_t')),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(hintText: L.t('how_many'), suffixText: L.t('unit_days')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(d, c.text), child: Text(L.t('add'))),
        ],
      ),
    );
    final n = int.tryParse((v ?? '').trim());
    if (n != null && n > 0) await Fasts.i.setTotal(Fasts.i.kazaTotal + n);
  }

  Future<void> askTotal(BuildContext context) async {
    final c = TextEditingController(text: Fasts.i.kazaTotal == 0 ? '' : '${Fasts.i.kazaTotal}');
    final v = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(L.t('total_t')),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(hintText: L.t('eg8'), suffixText: L.t('unit_days')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(d, c.text), child: Text(L.t('save'))),
        ],
      ),
    );
    final n = int.tryParse((v ?? '').trim());
    if (n != null) await Fasts.i.setTotal(n);
  }
}

Future<void> addSheet(BuildContext context, {String? type}) async {
  final now = DateTime.now();
  var t = type ?? (now.weekday == DateTime.monday ? 'pazartesi' : now.weekday == DateTime.thursday ? 'persembe' : 'kaza');
  var date = now;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Color(0xFF0C2A36),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (c) => StatefulBuilder(
      builder: (c, set) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(L.t('add_fast'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
            SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final k in fastTypes)
                ChoiceChip(
                  label: Text(fastName(k)),
                  selected: t == k,
                  onSelected: (_) => set(() => t = k),
                ),
            ]),
            SizedBox(height: 14),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white, minimumSize: Size.fromHeight(48)),
              onPressed: () async {
                final p = await showDatePicker(context: c, initialDate: date, firstDate: DateTime(2020), lastDate: now);
                if (p != null) set(() => date = p);
              },
              icon: Icon(Icons.calendar_today),
              label: Text(niceDate(dayStr(date))),
            ),
            if (Fasts.i.onDay(dayStr(date)) != null)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(L.t('dup_day'), style: TextStyle(color: _sun)),
              ),
            SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _mint, foregroundColor: Colors.black, minimumSize: Size.fromHeight(50)),
              onPressed: () async {
                Navigator.pop(c);
                await Fasts.i.add(dayStr(date), t);
              },
              child: Text(L.t('save')),
            ),
          ]),
        ),
      ),
    ),
  );
}

class HistoryPage extends StatelessWidget {
  HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg1,
      appBar: AppBar(backgroundColor: _bg1, title: Text(L.t('history'))),
      body: ListenableBuilder(
        listenable: Fasts.i,
        builder: (context, _) {
          final l = Fasts.i.list;
          if (l.isEmpty) return Center(child: Text(L.t('no_record'), style: TextStyle(color: _dim)));
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: l.length,
            itemBuilder: (c, i) {
              final e = l[i];
              return Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: glass(
                  Row(children: [
                    Icon(typeIcon(e.type), color: _mint),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(fastName(e.type), style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        Text(niceDate(e.date) == L.t('today') || niceDate(e.date) == L.t('yesterday') ? '${niceDate(e.date)} · ${e.date}' : e.date, style: TextStyle(color: _dim, fontSize: 12)),
                      ]),
                    ),
                    IconButton(
                      tooltip: L.t('del'),
                      icon: Icon(Icons.delete_outline, color: _dim),
                      onPressed: () => Fasts.i.remove(e),
                    ),
                  ]),
                  pad: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  radius: 18,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
