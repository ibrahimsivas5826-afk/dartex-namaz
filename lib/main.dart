import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'account.dart';
import 'alarms.dart';
import 'data.dart';
import 'fasts.dart';
import 'l10n.dart';
import 'langbar.dart';
import 'oruc.dart';
import 'updater.dart';
import 'zikir.dart';

const ink = Color(0xFFFFFFFF);
const soft = Color(0xFFC8DBE3);
const gold = Color(0xFFFED48C);
const ground = Color(0xFF045A7E);
const box = Color(0xFF014867);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.i.init();
  await Fasts.i.load();
  await Zikir.i.load();
  await Account.i.init();
  runApp(NamazApp());
  Store.i.refresh();
  Store.i.checkUpdate();
}

class NamazApp extends StatelessWidget {
  const NamazApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: L.i,
      builder: (context, _) => MaterialApp(
        title: 'Dartex Namaz Vakti',
        debugShowCheckedModeBanner: false,
        locale: Locale(L.code),
        supportedLocales: [for (final c in langCodes) Locale(c)],
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          brightness: Brightness.dark,
          useMaterial3: true,
          colorSchemeSeed: ground,
          scaffoldBackgroundColor: ground,
        ),
        home: Shell(),
      ),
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
      Zikir.i.load(); // the widget may have counted meanwhile
      Store.i.refresh();
      Store.i.checkUpdate();
      Updater.i.resumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([Account.i, L.i]),
      builder: (context, _) => (Account.i.ready && Account.i.user == null) ? LoginPage() : appBody(context),
    );
  }

  Widget appBody(BuildContext context) {
    final pages = [HomePage(), RamadanPage(), ZikirPage(), OrucPage(), AlarmPage(), SettingsPage()];
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          UpdateBanner(),
          Expanded(child: KeyedSubtree(key: ValueKey(L.code), child: pages[tab])),
        ]),
      ),
      bottomNavigationBar: BottomMenu(
        selected: tab,
        onSelected: (i) => setState(() => tab = i),
        items: [
          (Icons.access_time, L.t('nav_times')),
          (Icons.nights_stay, L.t('nav_imsak')),
          (Icons.fingerprint, L.t('nav_zikir')),
          (Icons.task_alt, L.t('nav_fast')),
          (Icons.alarm, L.t('nav_alarms')),
          (Icons.settings, L.t('nav_set_s')),
        ],
      ),
    );
  }
}

/// Bottom menu with equal cells and fixed row heights: a long name or a large system font
/// shrinks the text instead of wrapping it and pushing the icons around on narrow phones.
class BottomMenu extends StatelessWidget {
  const BottomMenu({super.key, required this.selected, required this.onSelected, required this.items});

  final int selected;
  final ValueChanged<int> onSelected;
  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selected,
                    child: InkWell(
                      onTap: () => onSelected(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 48,
                            height: 30,
                            decoration: BoxDecoration(
                              color: i == selected ? scheme.secondaryContainer : Colors.transparent,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Icon(items[i].$1, size: 23, color: i == selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 18,
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            alignment: Alignment.center,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(items[i].$2, maxLines: 1, softWrap: false, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: ink)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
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
    timer = Timer.periodic(Duration(seconds: 1), (_) {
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
          child: ListView(padding: EdgeInsets.all(16), children: [
            LangBar(),
            SizedBox(height: 4),
            Row(children: [
              Icon(Icons.place, size: 18, color: soft),
              SizedBox(width: 6),
              Expanded(child: Text(st.place.name, style: TextStyle(color: soft, fontSize: 16))),
              IconButton(onPressed: st.busy ? null : st.refresh, icon: Icon(Icons.refresh, color: soft)),
            ]),
            if (st.status.isNotEmpty) Padding(padding: EdgeInsets.only(bottom: 8), child: Text(st.status, style: TextStyle(color: gold))),
            if (n == null)
              card(Text(L.t('loading'), style: TextStyle(fontSize: 18)))
            else ...[
              card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(L.t('next_prayer'), style: TextStyle(color: soft, fontSize: 15)),
                SizedBox(height: 4),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(child: Text(st.nameOf(n.idx, n.day), style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600))),
                  Text(st.hm(n.ms), style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
                ]),
                SizedBox(height: 6),
                Row(children: [
                  Text(left(n.ms), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: gold, fontFeatures: [FontFeature.tabularFigures()])),
                  Text('  ${L.t('left')}', style: TextStyle(fontSize: 18, color: soft)),
                ]),
              ])),
              SizedBox(height: 12),
              card(Column(children: [
                for (var i = 0; i < 6; i++)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 9),
                    child: Row(children: [
                      Expanded(
                          child: Text(st.nameOf(i, n.day),
                              style: TextStyle(fontSize: 18, fontWeight: i == n.idx ? FontWeight.bold : FontWeight.normal, color: i == n.idx ? gold : (st.days[n.day]![i] <= DateTime.now().millisecondsSinceEpoch ? soft : ink)))),
                      Text(st.hm(st.days[n.day]![i]),
                          style: TextStyle(fontSize: 18, fontWeight: i == n.idx ? FontWeight.bold : FontWeight.normal, color: i == n.idx ? gold : (st.days[n.day]![i] <= DateTime.now().millisecondsSinceEpoch ? soft : ink))),
                    ]),
                  ),
              ])),
              SizedBox(height: 12),
              ramCard(st),
            ],
          ]),
        );
      },
    );
  }

  Widget ramCard(Store st) {
    final r = st.ram;
    if (r == null) return SizedBox.shrink();
    final t = Store.dayNumber(st.today), s = Store.dayNumber(r[0]), e = Store.dayNumber(r[1]);
    final text = t < s ? L.f('ram_to', {'n': s - t}) : (t <= e ? L.f('ram_day', {'n': t - s + 1}) : '');
    if (text.isEmpty) return SizedBox.shrink();
    return card(Row(children: [
      Icon(Icons.nights_stay, color: gold),
      SizedBox(width: 12),
      Text(text, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: gold)),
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
        return ListView(padding: EdgeInsets.all(16), children: [
          Text(L.f('imsak_title', {'city': st.place.name}), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          if (r == null)
            card(Text(L.t('ram_undef')))
          else if (list.isEmpty)
            card(Text(L.t('imsak_net')))
          else
            card(
              Column(children: [
                Row(children: [
                  Expanded(child: Text(L.t('col_day'), style: TextStyle(color: soft))),
                  SizedBox(width: 70, child: Text(L.pname(0), textAlign: TextAlign.end, style: TextStyle(color: soft))),
                  SizedBox(width: 70, child: Text(L.t('iftar'), textAlign: TextAlign.end, style: TextStyle(color: soft))),
                ]),
                for (final k in list) ...[
                  Divider(height: 14),
                  Row(children: [
                    Expanded(
                        child: Text(L.f('day_row', {'n': Store.dayNumber(k) - Store.dayNumber(r[0]) + 1, 'd': int.parse(k.split('-')[2]), 'm': L.monthShort(int.parse(k.split('-')[1]))}),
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
        return ListView(padding: EdgeInsets.all(16), children: [
          Text(L.t('nav_alarms'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text(L.t('alarms_intro'), style: TextStyle(color: soft)),
          SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              await Alarms.askPermissions();
              await st.afterChange();
            },
            icon: Icon(Icons.notifications_active),
            label: Text(L.t('perm_btn')),
          ),
          SizedBox(height: 12),
          sahurTile(context, st),
          for (var i = 0; i < 6; i++) alarmTile(context, st, i),
          SizedBox(height: 12),
          card(SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(L.t('insist_t')),
            subtitle: Text(L.t('insist_s')),
            value: st.insistent,
            onChanged: (v) {
              st.insistent = v;
              st.changed();
            },
          )),
          SizedBox(height: 12),
          Text(L.t('sounds'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          card(Column(children: [
            for (final s in st.allSounds)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.name),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      icon: Icon(Icons.play_arrow),
                      tooltip: L.t('try'),
                      onPressed: () async {
                        await Alarms.askPermissions();
                        await Alarms.test(st, s);
                      }),
                  if (s.uri != null) IconButton(icon: Icon(Icons.delete_outline), tooltip: L.t('del'), onPressed: () => st.removeSound(s)),
                ]),
              ),
            SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final n = await st.addSound();
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(n > 0 ? L.f('sound_added', {'n': n}) : L.t('sound_none'))));
                }
              },
              icon: Icon(Icons.library_music),
              label: Text(L.t('add_phone')),
            ),
            SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => askLink(context, st),
              icon: Icon(Icons.link),
              label: Text(L.t('add_link')),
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
        title: Text(L.t('link_title')),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(hintText: 'https://.../ezan.mp3'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(d, c.text), child: Text(L.t('dl_add'))),
        ],
      ),
    );
    if (url == null || url.trim().isEmpty) return;
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.t('downloading'))));
    final ok = await st.addSoundFromUrl(url);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ok ? L.t('sound_ok') : L.t('sound_fail'))));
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
      padding: EdgeInsets.only(bottom: 10),
      child: card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(L.t('sahur_t'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        Text(L.t('sahur_d'), style: TextStyle(color: soft)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(L.t('sahur_sw')),
          value: st.sahurOn,
          onChanged: (v) {
            st.sahurOn = v;
            st.changed();
          },
        ),
        if (st.sahurOn) ...[
          Text(L.f('sahur_before', {'n': st.sahurBefore})),
          Row(children: [
            IconButton(
              icon: Icon(Icons.remove_circle_outline),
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
                label: '${st.sahurBefore} ${L.t('min_short')}',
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
              icon: Icon(Icons.add_circle_outline),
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
      padding: EdgeInsets.only(bottom: 10),
      child: card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(L.pname(i), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(L.t('at_time')),
          value: a.on,
          onChanged: (v) {
            a.on = v;
            st.changed();
          },
        ),
        if (a.on) soundPick(st, a.sound, (v) => a.sound = v),
        Divider(),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(L.t('before_time')),
          value: a.pre,
          onChanged: (v) {
            a.pre = v;
            st.changed();
          },
        ),
        if (a.pre) ...[
          Row(children: [
            IconButton(
              icon: Icon(Icons.remove_circle_outline),
              onPressed: a.before > 1
                  ? () {
                      a.before--;
                      st.changed();
                    }
                  : null,
            ),
            Expanded(
                child: Text(L.f('before_n', {'n': a.before}),
                    textAlign: TextAlign.center, style: TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.w600))),
            IconButton(
              icon: Icon(Icons.add_circle_outline),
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
            label: '${a.before} ${L.t('min_short')}',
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
          .showSnackBar(SnackBar(content: Text(L.t('pin_fb'))));
    }
  }

  Widget widgetChoice(BuildContext context, BuildContext sheet, String type, String title, String sub, String img) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Container(
        decoration: BoxDecoration(color: box, borderRadius: BorderRadius.circular(16)),
        padding: EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(img, fit: BoxFit.fitWidth, width: double.infinity)),
          SizedBox(height: 10),
          Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          SizedBox(height: 2),
          Text(sub, style: TextStyle(color: soft)),
          SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                Navigator.pop(sheet);
                pin(context, type);
              },
              icon: Icon(Icons.add),
              label: Text(L.t('add_this')),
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
            Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(L.t('pick_t'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(L.t('pick_d'), style: TextStyle(color: soft)),
            ),
            widgetChoice(context, c, 'namaz', L.t('w_namaz'), L.t('w_namaz_s'), 'assets/preview/namaz.png'),
            widgetChoice(context, c, 'zikir', L.t('zk_title'), L.t('zk_widget_s'), 'assets/preview/zikir.png'),
            widgetChoice(context, c, 'oruc', L.t('w_oruc'), L.t('w_oruc_s'), 'assets/preview/oruc.png'),
            widgetChoice(context, c, 'imsak', L.t('w_imsak'), L.t('w_imsak_s'), 'assets/preview/imsak.png'),
          ]),
        ),
      ),
    );
  }

  Future<void> find() async {
    final q = ctl.text.trim();
    if (q.isEmpty) return;
    setState(() => msg = L.t('searching'));
    try {
      final r = await Store.i.search(q);
      setState(() {
        hits = r;
        msg = r.isEmpty ? L.t('city_none') : '';
      });
    } catch (_) {
      setState(() => msg = L.t('search_fail'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Store.i,
      builder: (context, _) {
        final st = Store.i;
        return ListView(padding: EdgeInsets.all(16), children: [
          Text(L.t('nav_settings'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(L.f('city_is', {'c': st.place.name}), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(L.t('auto_loc')),
              subtitle: Text(L.t('auto_loc_s')),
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
            SizedBox(height: 8),
            Text(L.t('pick_city'), style: TextStyle(color: soft)),
            SizedBox(height: 6),
            Row(children: [
              Expanded(child: TextField(controller: ctl, textInputAction: TextInputAction.search, onSubmitted: (_) => find(), decoration: InputDecoration(hintText: L.t('city_hint'), border: OutlineInputBorder()))),
              SizedBox(width: 8),
              IconButton.filled(onPressed: find, icon: Icon(Icons.search)),
            ]),
            if (msg.isNotEmpty) Padding(padding: EdgeInsets.only(top: 8), child: Text(msg, style: TextStyle(color: gold))),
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
          SizedBox(height: 12),
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(L.t('widget_t'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            Text(L.t('widget_d'), style: TextStyle(color: soft)),
            SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => pickWidget(context),
              icon: Icon(Icons.widgets),
              label: Text(L.t('widget_btn')),
            ),
          ])),
          SizedBox(height: 12),
          AccountSection(),
          card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Dartex Namaz Vakti', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            Text(L.f('version', {'n': buildNo}), style: TextStyle(color: soft)),
            SizedBox(height: 6),
            Text(st.updateAvailable ? L.t('update_t') : L.t('up_to_date'), style: TextStyle(color: gold)),
            SizedBox(height: 6),
            OutlinedButton(onPressed: st.checkUpdate, child: Text(L.t('check_update'))),
          ])),
        ]);
      },
    );
  }
}
