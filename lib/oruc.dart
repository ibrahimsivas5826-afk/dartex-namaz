import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'fasts.dart';

const _bg1 = Color(0xFF06161F);
const _bg2 = Color(0xFF0B3340);
const _mint = Color(0xFF34E0A1);
const _sun = Color(0xFFFFC857);
const _glass = Color(0x1AFFFFFF);
const _dim = Color(0xFFA9C2CC);
const _mon = ['', 'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];

String niceDate(String d) {
  final now = DateTime.now();
  if (d == dayStr(now)) return 'Bugün';
  if (d == dayStr(now.subtract(const Duration(days: 1)))) return 'Dün';
  final p = d.split('-');
  return '${int.parse(p[2])} ${_mon[int.parse(p[1])]}';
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
        border: Border.all(color: const Color(0x14FFFFFF)),
      ),
      child: child,
    );

class OrucPage extends StatelessWidget {
  const OrucPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_bg1, _bg2])),
      child: ListenableBuilder(
        listenable: Fasts.i,
        builder: (context, _) {
          final f = Fasts.i;
          final todayDone = f.onDay(dayStr(DateTime.now())) != null;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 18, 16, 24), children: [
            Row(children: [
              const Expanded(child: Text('Oruçlarım', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white))),
              IconButton(
                tooltip: 'Kaza borcunu ayarla',
                onPressed: () => askTotal(context),
                icon: const Icon(Icons.tune, color: _dim),
              ),
            ]),
            const SizedBox(height: 10),
            glass(
              Row(children: [
                SizedBox(
                  width: 132,
                  height: 132,
                  child: Stack(alignment: Alignment.center, children: [
                    Positioned.fill(child: CustomPaint(painter: RingPainter(f.kazaRatio))),
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('${f.kazaLeft}', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white, height: 1)),
                      const SizedBox(height: 2),
                      const Text('gün kaldı', style: TextStyle(fontSize: 12, color: _dim)),
                    ]),
                  ]),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Kaza orucu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(
                      f.kazaTotal == 0 ? 'Borcunu gir, kalanı sayayım' : '${f.kazaDone} / ${f.kazaTotal} tutuldu · %${(f.kazaRatio * 100).round()}',
                      style: const TextStyle(color: _dim),
                    ),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      if (f.kazaTotal == 0)
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: _mint, foregroundColor: Colors.black),
                          onPressed: () => askTotal(context),
                          child: const Text('Borcu gir'),
                        )
                      else
                        FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: _mint, foregroundColor: Colors.black),
                          onPressed: todayDone ? null : () => Fasts.i.add(dayStr(DateTime.now()), 'kaza'),
                          icon: const Icon(Icons.check),
                          label: Text(todayDone ? 'Bugün işlendi' : 'Bugün tuttum'),
                        ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0x55FFFFFF))),
                        onPressed: () => askAdd(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Borç ekle'),
                      ),
                    ]),
                  ]),
                ),
              ]),
              radius: 28,
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: tile(context, 'pazartesi', 'Pazartesi', f.count('pazartesi'))),
              const SizedBox(width: 12),
              Expanded(child: tile(context, 'persembe', 'Perşembe', f.count('persembe'))),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: tile(context, 'nafile', 'Nafile', f.count('nafile'))),
              const SizedBox(width: 12),
              Expanded(child: tile(context, 'ramazan', 'Ramazan', f.count('ramazan'))),
            ]),
            const SizedBox(height: 12),
            glass(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Son tutulanlar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _sun)),
              const SizedBox(height: 8),
              if (f.list.isEmpty) const Text('Henüz kayıt yok', style: TextStyle(color: _dim)),
              for (final e in f.list.take(3))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(children: [
                    Icon(typeIcon(e.type), size: 20, color: _mint),
                    const SizedBox(width: 10),
                    Expanded(child: Text(fastNames[e.type] ?? e.type, style: const TextStyle(color: Colors.white))),
                    Text(niceDate(e.date), style: const TextStyle(color: _dim)),
                  ]),
                ),
            ])),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Color(0x44FFFFFF)), minimumSize: const Size.fromHeight(50)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryPage())),
                  icon: const Icon(Icons.history),
                  label: const Text('Geçmişi gör'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: _sun, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(50)),
                  onPressed: () => addSheet(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Oruç ekle'),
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
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: const TextStyle(color: _dim, fontWeight: FontWeight.w600), maxLines: 1)),
          ]),
          const SizedBox(height: 8),
          Text('$n', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white, height: 1)),
          const SizedBox(height: 2),
          const Text('gün', style: TextStyle(fontSize: 12, color: _dim)),
        ]),
      ),
    );
  }

  Future<void> askAdd(BuildContext context) async {
    final c = TextEditingController(text: '1');
    final v = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Kaza borcuna ekle'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Kaç gün?', suffixText: 'gün'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(d, c.text), child: const Text('Ekle')),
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
        title: const Text('Toplam kaza orucu borcu'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Örn: 8', suffixText: 'gün'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(d, c.text), child: const Text('Kaydet')),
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
    backgroundColor: const Color(0xFF0C2A36),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (c) => StatefulBuilder(
      builder: (c, set) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Oruç ekle', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final k in fastTypes)
                ChoiceChip(
                  label: Text(fastNames[k]!),
                  selected: t == k,
                  onSelected: (_) => set(() => t = k),
                ),
            ]),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size.fromHeight(48)),
              onPressed: () async {
                final p = await showDatePicker(context: c, initialDate: date, firstDate: DateTime(2020), lastDate: now);
                if (p != null) set(() => date = p);
              },
              icon: const Icon(Icons.calendar_today),
              label: Text(niceDate(dayStr(date))),
            ),
            if (Fasts.i.onDay(dayStr(date)) != null)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Bu güne zaten kayıt var, kaydedersen yenisiyle değişir.', style: TextStyle(color: _sun)),
              ),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _mint, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(50)),
              onPressed: () async {
                Navigator.pop(c);
                await Fasts.i.add(dayStr(date), t);
              },
              child: const Text('Kaydet'),
            ),
          ]),
        ),
      ),
    ),
  );
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg1,
      appBar: AppBar(backgroundColor: _bg1, title: const Text('Geçmiş')),
      body: ListenableBuilder(
        listenable: Fasts.i,
        builder: (context, _) {
          final l = Fasts.i.list;
          if (l.isEmpty) return const Center(child: Text('Henüz kayıt yok', style: TextStyle(color: _dim)));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: l.length,
            itemBuilder: (c, i) {
              final e = l[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: glass(
                  Row(children: [
                    Icon(typeIcon(e.type), color: _mint),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(fastNames[e.type] ?? e.type, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        Text(niceDate(e.date) == 'Bugün' || niceDate(e.date) == 'Dün' ? '${niceDate(e.date)} · ${e.date}' : e.date, style: const TextStyle(color: _dim, fontSize: 12)),
                      ]),
                    ),
                    IconButton(
                      tooltip: 'Sil',
                      icon: const Icon(Icons.delete_outline, color: _dim),
                      onPressed: () => Fasts.i.remove(e),
                    ),
                  ]),
                  pad: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
