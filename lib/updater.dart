import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data.dart';
import 'l10n.dart';

/// In-app update: the native side (Updater.kt) downloads the APK and installs it over this version.
class Updater extends ChangeNotifier {
  Updater._() {
    nativeCh.setMethodCallHandler((c) async {
      if (c.method == 'update') {
        final a = c.arguments as Map;
        state = '${a['state']}';
        pct = (a['pct'] as int?) ?? 0;
        notifyListeners();
      }
    });
  }
  static final Updater i = Updater._();

  String state = ''; // '', perm, downloading, installing, failed, cancelled
  int pct = 0;

  bool get busy => state == 'downloading' || state == 'installing';

  void _set(String s) {
    state = s;
    notifyListeners();
  }

  Future<void> start() async {
    if (busy) return;
    if (state == 'failed') {
      // second try goes through the browser
      _set('');
      await launchUrl(Uri.parse(apkUrl), mode: LaunchMode.externalApplication);
      return;
    }
    try {
      if (await nativeCh.invokeMethod<bool>('updAllowed') != true) {
        _set('perm');
        await nativeCh.invokeMethod('updAsk');
        return;
      }
      pct = 0;
      _set('downloading');
      await nativeCh.invokeMethod('updStart', {'url': apkUrl});
    } catch (_) {
      _set('failed');
    }
  }

  /// Back from the permission screen: go on by itself when it was granted.
  Future<void> resumed() async {
    if (state != 'perm') return;
    try {
      if (await nativeCh.invokeMethod<bool>('updAllowed') == true) {
        _set('');
        await start();
      }
    } catch (_) {}
  }

  String get text {
    switch (state) {
      case 'perm':
        return L.t('upd_perm');
      case 'downloading':
        return L.f('upd_down', {'p': pct});
      case 'installing':
        return L.t('upd_inst');
      case 'failed':
        return L.t('upd_fail');
      default:
        return L.t('update_s');
    }
  }
}

class UpdateBanner extends StatelessWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final u = Updater.i;
    return ListenableBuilder(
      listenable: Listenable.merge([Store.i, u]),
      builder: (context, _) {
        if (!Store.i.updateAvailable) return SizedBox.shrink();
        return Material(
          color: Color(0xFFFED48C),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              leading: Icon(Icons.system_update, color: Colors.black87),
              title: Text(L.t('update_t'), style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
              subtitle: Text(u.text, style: TextStyle(color: Colors.black87)),
              trailing: u.busy
                  ? null
                  : FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Color(0xFF014867), foregroundColor: Colors.white),
                      onPressed: u.start,
                      child: Text(L.t('upd_btn')),
                    ),
              onTap: u.busy ? null : u.start,
            ),
            if (u.busy)
              LinearProgressIndicator(
                value: u.state == 'downloading' && u.pct > 0 ? u.pct / 100 : null,
                color: Color(0xFF014867),
                backgroundColor: Colors.black12,
              ),
          ]),
        );
      },
    );
  }
}
