import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'account.dart';
import 'alarms.dart';
import 'data.dart';
import 'fasts.dart';
import 'oruc.dart';

const ink = Color(0xFFFFFFFF);
const soft = Color(0xFFC8DBE3);
const gold = Color(0xFFFED48C);
const ground = Color(0xFF045A7E);
const box = Color(0xFF014867);
const months = ['', 'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.i.init();
  await Fasts.i.load();
  await Account.i.init();
  runApp(const NamazApp());
  Store.i.refresh();
  Store.i.checkUpdate();
}

class NamazApp extends StatelessWidget {
  const NamazApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dartex Namaz Vakti',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorSchemeSeed: ground,
        scaffoldBackgroundColor: ground,
      ),
      home: const Shell(),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Store.i.refresh();
      Store.i.checkUpdate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Account.i,
      builder: (context, _) => (Account.i.ready && Account.i.user == null) ? const LoginPage() : appBody(context),
    );
  }

  Widget appBody(BuildContext context) {
    final pages = [const HomePage(), const RamadanPage(), const OrucPage(), const AlarmPage(), const SettingsPage()];
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          ListenableBuilder(
            listenable: Store.i,
            builder: (context, _) {
              if (!Store.i.updateAvailable) return const SizedBox.shrink();
              return Material(
                color: gold,
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.system_update, color: Colors.black87),
                  title: const Text('Yeni sürüm var', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Dokun: APK iner, eskisinin üstüne kurulur', style: TextStyle(color: Colors.black87)),
                  onTap: () => launchUrl(Uri.parse(apkUrl), mode: LaunchMode.externalApplication),
                ),
              );
            },
          ),
          Expanded(child: pages[tab]),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.access_time), label: 'Vakitler'),
          NavigationDestination(icon: Icon(Icons.nights_stay), label: 'İmsakiye'),
          NavigationDestination(icon: Icon(Icons.task_alt), label: 'Oruç'),
          NavigationDestination(icon: Icon(Icons.alarm), label: 'Alarmlar'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Ayarlar'),
        ],
      ),
    );
  }
}

Widget card(Widget child, {EdgeInsets pad = const EdgeInsets.all(16)}) =>
    Container(width: double.infinity, padding: pad, decoration: BoxDecoration(color: box, borderRadius: BorderRadius.circular(16)), child: child);

// ===================================================================== home

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String left(int ms) {
    var s = ((ms - DateTime.now().millisecondsSinceEpoch) / 1000).ceil();
    if (s < 0) s = 0;
    return '${two(s ~/ 3600)}:${two(s % 3600 ~/ 60)}:${two(s % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final st = Store.i;
        final n = st.next();
        return RefreshIndicator(
          onRefresh: st.refresh,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [
              const Icon(Icons.place, size: 18, color: soft),
              const SizedBox(width: 6),
              Expanded(child: Text(st.place.name, style: const TextStyle(color: soft, fontSize: 16))),
              IconButton(onPressed: st.busy ? null : st.refresh, icon: const Icon(Icons.refresh, color: soft)),
            ]),
            if (st.status.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(st.status, style: const TextStyle(color: gold))),
            if (n == null)
              card(const Text('Vakitler yükleniyor. İnternet bağlantısı gerekir.', style: TextStyle(fontSize: 18)))
            else ...[
              card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Sıradaki vakit', style: TextStyle(color: soft, fontSize: 15)),
                const SizedBox(height: 4),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(child: Text(st.nameOf(n.idx, n.day), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600))),
                  Text(st.hm(n.ms), style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  Text(left(n.ms), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: gold, fontFeatures: [FontFeature.tabularFigures()])),
                  const Text('  kaldı', style: TextStyle(fontSize: 18, color: soft)),
                ]),
              ])),
              const SizedBox(height: 12),
              card(Column(children: [
                for (var i = 0; i < 6; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(children: [
                      Expanded(
                          child: Text(st.nameOf(i, n.day),
                              style: TextStyle(fontSize: 18, fontWeight: i == n.idx ? FontWeight.bold : FontWeight.normal, color: i == n.idx ? gold : (st.days[n.day]![i] <= DateTime.now().millisecondsSinceEpoch ? soft : ink)))),
                      Text(st.hm(st.days[n.day]![i]),
                          style: TextStyle(fontSize: 18, fontWeight: i == n.idx ? FontWeight.bold : FontWeight.normal, color: i == n.idx ? gold : (st.days[n.day]![i] <= DateTime.now().millisecondsSinceEpoch ? soft : ink))),
                    ]),
                  ),
              ])),
              const SizedBox(height: 12),
              ramCard(st),
            ],
          ]),
        );
      },
    );
  }

  Widget ramCard(Store st) {
    final r = st.ram;
    if (r == null) return const SizedBox.shrink();
    final t = Store.dayNumber(st.today), s = Store.dayNumber(r[0]), e = Store.dayNumber(r[1]);
    final text = t < s ? 'Ramazan\'a ${s - t} gün' : (t <= e ? 'Ramazan ${t - s + 1}. gün' : '');
    if (text.isEmpty) return const SizedBox.shrink();
    return card(Row(children: [
      const Icon(Icons.nights_stay, color: gold),
      const SizedBox(width: 12),
      Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: gold)),
    ]));
  }
}

// ===================================================================== imsakiye

class RamadanPage extends StatelessWidget {
  const RamadanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final st = Store.i;
        final r = st.ram;
        final keys = st.days.keys.toList()..sort();
        final list = r == null ? <String>[] : keys.where((k) => k.compareTo(r[0]) >= 0 && k.compareTo(r[1]) <= 0).toList();
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text('Ramazan imsakiyesi · ${st.place.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (r == null)
            card(const Text('Ramazan tarihleri henüz tanımlı değil.'))
          else if (list.isEmpty)
            card(const Text('İmsakiye için internet bağlantısı gerekir; vakitler alınınca burada görünür.'))
          else
            card(
              Column(children: [
                const Row(children: [
                  Expanded(child: Text('Gün', style: TextStyle(color: soft))),
                  SizedBox(width: 70, child: Text('İmsak', textAlign: TextAlign.end, style: TextStyle(color: soft))),
                  SizedBox(width: 70, child: Text('İftar', textAlign: TextAlign.end, style: TextStyle(color: soft))),
                ]),
                for (final k in list) ...[
                  const Divider(height: 14),
                  Row(children: [
                    Expanded(
                        child: Text('${Store.dayNumber(k) - Store.dayNumber(r[0]) + 1}. gün · ${int.parse(k.split('-')[2])} ${months[int.parse(k.split('-')[1])]}',
                            style: TextStyle(fontWeight: k == st.today ? FontWeight.bold : FontWeight.normal, color: k == st.today ? gold : ink))),
                    SizedBox(width: 70, child: Text(st.hm(st.days[k]![0]), textAlign: TextAlign.end, style: TextStyle(color: k == st.today ? gold : ink))),
                    SizedBox(width: 70, child: Text(st.hm(st.days[k]![4]), textAlign: TextAlign.end, style: TextStyle(color: k == st.today ? gold : ink))),
                  ]),
                ],
              ]),
            ),
        ]);
      },
    );
  }
}

// ===================================================================== alarms

class AlarmPage extends StatelessWidget {
  const AlarmPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final st = Store.i;
        return ListView(padding: const EdgeInsets.all(16), children: [
          const Text('Alarmlar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Her vakit için istersen vaktinde, istersen vaktinden önce (dakikasını sen seç), istersen ikisi de çalsın. Her biri için ayrı ses seçebilirsin.', style: TextStyle(color: soft)),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              await Alarms.askPermissions();
              await st.afterChange();
            },
            icon: const Icon(Icons.notifications_active),
            label: const Text('Bildirim ve alarm izinlerini ver'),
          ),
          const SizedBox(height: 12),
          sahurTile(context, st),
          for (var i = 0; i < 6; i++) alarmTile(context, st, i),
          const SizedBox(height: 12),
          card(SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Kapatılana kadar çal'),
            subtitle: const Text('Ses bitince yeniden başlar, bildirimi kapatınca durur'),
            value: st.insistent,
            onChanged: (v) {
              st.insistent = v;
              st.changed();
            },
          )),
          const SizedBox(height: 12),
          const Text('Sesler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          card(Column(children: [
            for (final s in st.allSounds)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.name),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      icon: const Icon(Icons.play_arrow),
                      tooltip: 'Dene',
                      onPressed: () async {
                        await Alarms.askPermissions();
                        await Alarms.test(st, s);
                      }),
                  if (s.uri != null) IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Sil', onPressed: () => st.removeSound(s)),
                ]),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final n = await st.addSound();
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(n > 0 ? '$n ses eklendi' : 'Ses eklenmedi')));
                }
              },
              icon: const Icon(Icons.library_music),
              label: const Text('Telefondan ses ekle (birden fazla seçebilirsin)'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => askLink(context, st),
              icon: const Icon(Icons.link),
              label: const Text('Linkten ses ekle (ezan vb.)'),
            ),
          ])),
        ]);
      },
    );
  }

  Future<void> askLink(BuildContext context, Store st) async {
    final c = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Ses linki'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'https://.../ezan.mp3'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(d, c.text), child: const Text('İndir ve ekle')),
        ],
      ),
    );
    if (url == null || url.trim().isEmpty) return;
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('İndiriliyor...')));
    final ok = await st.addSoundFromUrl(url);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ok ? 'Ses eklendi' : 'Ses indirilemedi, linkin doğrudan bir ses dosyası (mp3, wav...) olması gerekir')));
    }
  }

  Widget soundPick(Store st, String value, void Function(String) set) {
    return DropdownButton<String>(
      isExpanded: true,
      value: st.allSounds.any((s) => s.key == value) ? value : 'varsayilan',
      items: [for (final s in st.allSounds) DropdownMenuItem(value: s.key, child: Text(s.name))],
      onChanged: (v) {
        if (v == null) return;
        set(v);
        st.changed();
      },
    );
  }

  Widget sahurTile(BuildContext context, Store st) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Sahur davulu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const Text('Ramazan boyunca her gün imsaktan önce davul çalar, sahura kalkarsın.', style: TextStyle(color: soft)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Sahurda davul çalsın'),
          value: st.sahurOn,
          onChanged: (v) {
            st.sahurOn = v;
            st.changed();
          },
        ),
        if (st.sahurOn) ...[
          Text('İmsaktan ${st.sahurBefore} dakika önce'),
          Row(children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: st.sahurBefore > 5
                  ? () {
                      st.sahurBefore -= 5;
                      st.changed();
                    }
                  : null,
            ),
            Expanded(
              child: Slider(
                min: 5,
                max: 180,
                divisions: 35,
                value: st.sahurBefore.toDouble().clamp(5, 180),
                label: '${st.sahurBefore} dk',
                onChanged: (v) {
                  st.sahurBefore = v.round();
                  st.touch();
                },
                onChangeEnd: (v) {
                  st.sahurBefore = v.round();
                  st.changed();
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: st.sahurBefore < 180
                  ? () {
                      st.sahurBefore += 5;
                      st.changed();
                    }
                  : null,
            ),
          ]),
          soundPick(st, st.sahurSound, (v) => st.sahurSound = v),
        ],
      ])),
    );
  }

  Widget alarmTile(BuildContext context, Store st, int i) {
    final a = st.alarms[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(names[i], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Vaktinde çal'),
          value: a.on,
          onChanged: (v) {
            a.on = v;
            st.changed();
          },
        ),
        if (a.on) soundPick(st, a.sound, (v) => a.sound = v),
        const Divider(),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Vakitten önce çal'),
          value: a.pre,
          onChanged: (v) {
            a.pre = v;
            st.changed();
          },
        ),
        if (a.pre) ...[
          Row(children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: a.before > 1
                  ? () {
                      a.before--;
                      st.changed();
                    }
                  : null,
            ),
            Expanded(
                child: Text('Vaktinden ${a.before} dakika önce',
                    textAlign: TextAlign.center, style: const TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.w600))),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: a.before < 180
                  ? () {
                      a.before++;
                      st.changed();
                    }
                  : null,
            ),
          ]),
          Slider(
            value: a.before.clamp(1, 120).toDouble(),
            min: 1,
            max: 120,
            divisions: 119,
            label: '${a.before} dk',
            onChanged: (v) {
              a.before = v.round();
              st.touch();
            },
            onChangeEnd: (v) => st.changed(),
          ),
          soundPick(st, a.preSound, (v) => a.preSound = v),
        ],
      ])),
    );
  }
}

// ===================================================================== settings

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final ctl = TextEditingController();
  List<Hit> hits = [];
  String msg = '';

  Future<void> pin(BuildContext context, String type) async {
    bool ok = false;
    try {
      ok = (await nativeCh.invokeMethod<bool>('pinWidget', {'type': type})) ?? false;
    } catch (_) {}
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Ana ekrana uzun bas, Widget\'lar > Dartex Namaz Vakti')));
    }
  }

  Widget widgetChoice(BuildContext context, BuildContext sheet, String type, String title, String sub, String img) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Container(
        decoration: BoxDecoration(color: box, borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(img, fit: BoxFit.fitWidth, width: double.infinity)),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(color: soft)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.pop(sheet);
                pin(context, type);
              },
              icon: const Icon(Icons.add),
              label: const Text('Bunu ekle'),
            ),
          ),
        ]),
      ),
    );
  }

  void pickWidget(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ground,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text('Hangi widget\'ı ekleyelim?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text('Ekledikten sonra boyutunu değiştirmek için ana ekranda widget\'a uzun bas, kenarlardaki tutamaçları çek. Küçültünce sadeleşir, büyütünce daha çok bilgi gösterir.',
                  style: TextStyle(color: soft)),
            ),
            widgetChoice(context, c, 'namaz', 'Namaz Vakti', 'Sıradaki vakit, geri sayım, 6 vakit, tarih ve günün sözü', 'assets/preview/namaz.png'),
            widgetChoice(context, c, 'oruc', 'Oruç Sayar', 'Kaza orucundan kalan gün, halka ve Pazartesi, Perşembe, nafile, Ramazan sayıları', 'assets/preview/oruc.png'),
            widgetChoice(context, c, 'imsak', 'İmsakiye', 'Ramazan\'ın tüm günleri; tutulan oruçların üstü çizilir, güncel oruç işaretlenir', 'assets/preview/imsak.png'),
          ]),
        ),
      ),
    );
  }

  Future<void> find() async {
    final q = ctl.text.trim();
    if (q.isEmpty) return;
    setState(() => msg = 'Aranıyor...');
    try {
      final r = await Store.i.search(q);
      setState(() {
        hits = r;
        msg = r.isEmpty ? 'Şehir bulunamadı' : '';
      });
    } catch (_) {
      setState(() => msg = 'Arama yapılamadı, internet bağlantısını kontrol et');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final st = Store.i;
        return ListView(padding: const EdgeInsets.all(16), children: [
          const Text('Ayarlar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Şehir: ${st.place.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Konuma göre otomatik'),
              subtitle: const Text('Uygulamayı açınca konumuna göre şehir seçilir'),
              value: st.auto,
              onChanged: (v) {
                if (v) {
                  st.setAuto(true);
                } else {
                  st.auto = false;
                  st.changed();
                }
              },
            ),
            const SizedBox(height: 8),
            const Text('Şehri elle seç', style: TextStyle(color: soft)),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: TextField(controller: ctl, textInputAction: TextInputAction.search, onSubmitted: (_) => find(), decoration: const InputDecoration(hintText: 'Şehir adı yaz', border: OutlineInputBorder()))),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: find, icon: const Icon(Icons.search)),
            ]),
            if (msg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(msg, style: const TextStyle(color: gold))),
            for (final h in hits)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(h.place.name),
                subtitle: Text(h.sub),
                onTap: () async {
                  await st.setManual(h.place);
                  if (mounted) setState(() => hits = []);
                },
              ),
          ])),
          const SizedBox(height: 12),
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Ana ekran widget\'ı', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            const Text('İki widget var: Namaz Vakti (sıradaki vakit, geri sayım, günün vakitleri) ve İmsakiye (tüm Ramazan günleri). İkisinde de tarih ve günün sözü görünür.', style: TextStyle(color: soft)),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => pickWidget(context),
              icon: const Icon(Icons.widgets),
              label: const Text('Ana ekrana widget ekle'),
            ),
          ])),
          const SizedBox(height: 12),
          const AccountSection(),
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Dartex Namaz Vakti', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            Text('Sürüm 0.1.$buildNo', style: const TextStyle(color: soft)),
            const SizedBox(height: 6),
            Text(st.updateAvailable ? 'Yeni sürüm var' : 'Güncel', style: const TextStyle(color: gold)),
            const SizedBox(height: 6),
            OutlinedButton(onPressed: st.checkUpdate, child: const Text('Güncellemeyi kontrol et')),
          ])),
        ]);
      },
    );
  }
}
