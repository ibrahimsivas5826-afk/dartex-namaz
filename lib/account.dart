import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data.dart';
import 'l10n.dart';
import 'langbar.dart';

const adminEmail = 'dartextools@gmail.com';
const _ink = Color(0xFFFFFFFF);
const _soft = Color(0xFFC8DBE3);
const _gold = Color(0xFFFED48C);
const _ground = Color(0xFF045A7E);
const _box = Color(0xFF014867);

Widget _card(Widget child) =>
    Container(width: double.infinity, padding: EdgeInsets.all(16), decoration: BoxDecoration(color: _box, borderRadius: BorderRadius.circular(16)), child: child);

String dateText(DateTime? d) => d == null ? '-' : '${two(d.day)}.${two(d.month)}.${d.year} ${two(d.hour)}:${two(d.minute)}';

class Account extends ChangeNotifier {
  Account._();
  static final Account i = Account._();

  bool ready = false; // Firebase is set up in this build
  User? user;
  String error = '';
  bool busy = false;

  bool get isAdmin => (user?.email ?? '').toLowerCase() == adminEmail;

  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      ready = true;
      user = FirebaseAuth.instance.currentUser;
      FirebaseAuth.instance.authStateChanges().listen((u) {
        user = u;
        notifyListeners();
      });
      if (user != null) _touch();
    } catch (_) {
      ready = false;
    }
  }

  Future<void> signInGoogle() async {
    busy = true;
    error = '';
    notifyListeners();
    try {
      final p = GoogleAuthProvider();
      p.setCustomParameters({'prompt': 'select_account'});
      final cred = await FirebaseAuth.instance.signInWithProvider(p);
      user = cred.user;
      await _touch();
    } on FirebaseAuthException catch (e) {
      error = (e.code.contains('cancel')) ? L.t('a_login_cancel') : L.f('a_login_err', {'c': e.code});
    } catch (_) {
      error = L.t('a_login_net');
    }
    busy = false;
    notifyListeners();
  }

  Future<void> _touch() async {
    final u = user;
    if (u == null) return;
    try {
      final ref = FirebaseFirestore.instance.collection('users').doc(u.uid);
      final snap = await ref.get();
      final data = <String, dynamic>{
        'email': u.email ?? '',
        'name': u.displayName ?? '',
        'lastLogin': FieldValue.serverTimestamp(),
        'version': '0.1.$buildNo',
      };
      if (!snap.exists) data['createdAt'] = FieldValue.serverTimestamp();
      await ref.set(data, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    user = null;
    notifyListeners();
  }

  Future<String?> deleteAccount() async {
    final u = user;
    if (u == null) return null;
    try {
      await FirebaseFirestore.instance.collection('users').doc(u.uid).delete();
      await u.delete();
      user = null;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        await signOut();
        return L.t('a_relogin');
      }
      return L.f('a_del_err', {'c': e.code});
    } catch (_) {
      return L.t('a_del_net');
    }
  }

  Future<bool> sendFeedback(String text) async {
    final u = user;
    if (u == null) return false;
    try {
      await FirebaseFirestore.instance.collection('feedback').add({
        'uid': u.uid,
        'email': u.email ?? '',
        'name': u.displayName ?? '',
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
        'version': '0.1.$buildNo',
      });
      return true;
    } catch (_) {
      return false;
    }
  }
}

// ===================================================================== login

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ground,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Account.i,
          builder: (context, _) {
            final a = Account.i;
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(28),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  LangBar(),
                  SizedBox(height: 20),
                  Icon(Icons.nights_stay, size: 84, color: _gold),
                  SizedBox(height: 16),
                  Text('Dartex Namaz Vakti', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: _ink)),
                  SizedBox(height: 8),
                  Text(L.t('a_login_sub'), style: TextStyle(fontSize: 16, color: _soft)),
                  SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: Size.fromHeight(54), backgroundColor: Colors.white, foregroundColor: Colors.black87),
                      onPressed: a.busy ? null : a.signInGoogle,
                      icon: a.busy
                          ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Icon(Icons.account_circle),
                      label: Text(L.t('a_google'), style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  if (a.error.isNotEmpty) Padding(padding: EdgeInsets.only(top: 14), child: Text(a.error, style: TextStyle(color: _gold))),
                  SizedBox(height: 28),
                  Text(
                    L.t('a_privacy_login'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _soft, fontSize: 13),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ===================================================================== settings part

class AccountSection extends StatelessWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Account.i,
      builder: (context, _) {
        final a = Account.i;
        final u = a.user;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (a.ready && u != null) ...[
            _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(L.t('a_my'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              SizedBox(height: 6),
              if ((u.displayName ?? '').isNotEmpty) Text(u.displayName!, style: TextStyle(fontSize: 16)),
              Text(u.email ?? '', style: TextStyle(color: _soft)),
              SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                OutlinedButton.icon(onPressed: a.signOut, icon: Icon(Icons.logout), label: Text(L.t('a_logout'))),
                OutlinedButton.icon(onPressed: () => _confirmDelete(context), icon: Icon(Icons.delete_outline), label: Text(L.t('a_delete'))),
              ]),
            ])),
            SizedBox(height: 12),
            _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(L.t('a_fb'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              SizedBox(height: 6),
              Text(L.t('a_fb_d'), style: TextStyle(color: _soft)),
              SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FeedbackPage())),
                icon: Icon(Icons.rate_review),
                label: Text(L.t('a_fb_send')),
              ),
            ])),
            SizedBox(height: 12),
          ],
          if (a.ready && a.isAdmin) ...[
            _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Yönetici', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: _gold)),
              SizedBox(height: 6),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.people),
                title: Text('Üyeler'),
                subtitle: Text('Kimler üye oldu, e-posta adresleri'),
                trailing: Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MembersPage())),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.inbox),
                title: Text('Gelen geri bildirimler'),
                trailing: Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FeedbackAdminPage())),
              ),
            ])),
            SizedBox(height: 12),
          ],
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(L.t('a_about'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 6),
            Text('Dartex Namaz Vakti · ${L.f('version', {'n': buildNo})}', style: TextStyle(color: _soft)),
            SizedBox(height: 4),
            Text(L.t('a_about_d'), style: TextStyle(color: _soft)),
            SizedBox(height: 8),
            Text(L.t('a_priv_about'), style: TextStyle(color: _soft, fontSize: 13)),
            SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              TextButton.icon(
                onPressed: () => launchUrl(Uri.parse('https://dartextools.com'), mode: LaunchMode.externalApplication),
                icon: Icon(Icons.language),
                label: Text('dartextools.com'),
              ),
              TextButton.icon(
                onPressed: () => launchUrl(Uri.parse('mailto:$adminEmail'), mode: LaunchMode.externalApplication),
                icon: Icon(Icons.mail_outline),
                label: Text(L.t('a_contact')),
              ),
            ]),
          ])),
        ]);
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(L.t('a_del_q')),
        content: Text(L.t('a_del_body')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(L.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(L.t('del'))),
        ],
      ),
    );
    if (ok != true) return;
    final err = await Account.i.deleteAccount();
    if (err != null && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
  }
}

// ===================================================================== feedback

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final c = TextEditingController();
  bool sending = false;

  Future<void> send() async {
    final t = c.text.trim();
    if (t.isEmpty) return;
    setState(() => sending = true);
    final ok = await Account.i.sendFeedback(t);
    if (!mounted) return;
    setState(() => sending = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? L.t('a_fb_thanks') : L.t('a_fb_fail'))));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ground,
      appBar: AppBar(backgroundColor: _ground, title: Text(L.t('a_fb'))),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          Expanded(
            child: TextField(
              controller: c,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              maxLength: 1000,
              decoration: InputDecoration(hintText: L.t('a_fb_hint'), border: OutlineInputBorder()),
            ),
          ),
          SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: Size.fromHeight(50)),
              onPressed: sending ? null : send,
              icon: Icon(Icons.send),
              label: Text(sending ? L.t('a_sending') : L.t('a_send')),
            ),
          ),
        ]),
      ),
    );
  }
}

// ===================================================================== admin

class MembersPage extends StatelessWidget {
  const MembersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ground,
      appBar: AppBar(backgroundColor: _ground, title: Text('Üyeler')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Padding(
              padding: EdgeInsets.all(20),
              child: Text('Liste açılamadı. Firestore kuralları yüklenmemiş ya da bu hesap yönetici değil.', style: TextStyle(color: _gold)),
            );
          }
          if (!snap.hasData) return Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs.map((d) => d.data()).toList();
          DateTime? created(Map<String, dynamic> m) => (m['createdAt'] as Timestamp?)?.toDate();
          docs.sort((a, b) => (created(b) ?? DateTime(2000)).compareTo(created(a) ?? DateTime(2000)));
          final emails = docs.map((m) => (m['email'] ?? '').toString()).where((e) => e.isNotEmpty).toList();
          return Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(children: [
                Expanded(child: Text('${docs.length} üye', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: emails.join('\n')));
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('E-posta adresleri kopyalandı')));
                  },
                  icon: Icon(Icons.copy),
                  label: Text('Adresleri kopyala'),
                ),
              ]),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: docs.length,
                itemBuilder: (c, i) {
                  final m = docs[i];
                  final last = (m['lastLogin'] as Timestamp?)?.toDate();
                  return Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text((m['name'] ?? '').toString().isEmpty ? '(isimsiz)' : m['name'].toString(), style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      SelectableText((m['email'] ?? '').toString(), style: TextStyle(color: _gold)),
                      SizedBox(height: 4),
                      Text('Üyelik: ${dateText(created(m))}', style: TextStyle(color: _soft, fontSize: 12)),
                      Text('Son giriş: ${dateText(last)} · Sürüm ${m['version'] ?? '-'}', style: TextStyle(color: _soft, fontSize: 12)),
                    ])),
                  );
                },
              ),
            ),
          ]);
        },
      ),
    );
  }
}

class FeedbackAdminPage extends StatelessWidget {
  const FeedbackAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ground,
      appBar: AppBar(backgroundColor: _ground, title: Text('Geri bildirimler')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('feedback').snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Padding(
              padding: EdgeInsets.all(20),
              child: Text('Liste açılamadı. Firestore kuralları yüklenmemiş ya da bu hesap yönetici değil.', style: TextStyle(color: _gold)),
            );
          }
          if (!snap.hasData) return Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs.toList();
          DateTime? when(QueryDocumentSnapshot<Map<String, dynamic>> d) => (d.data()['createdAt'] as Timestamp?)?.toDate();
          docs.sort((a, b) => (when(b) ?? DateTime(2000)).compareTo(when(a) ?? DateTime(2000)));
          if (docs.isEmpty) return Center(child: Text('Henüz geri bildirim yok', style: TextStyle(color: _soft)));
          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (c, i) {
              final d = docs[i];
              final m = d.data();
              return Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text('${m['name'] ?? ''} · ${m['email'] ?? ''}', style: TextStyle(color: _gold, fontSize: 13))),
                    IconButton(
                      tooltip: 'Sil',
                      icon: Icon(Icons.delete_outline),
                      onPressed: () => d.reference.delete(),
                    ),
                  ]),
                  SelectableText((m['text'] ?? '').toString()),
                  SizedBox(height: 4),
                  Text('${dateText(when(d))} · Sürüm ${m['version'] ?? '-'}', style: TextStyle(color: _soft, fontSize: 12)),
                ])),
              );
            },
          );
        },
      ),
    );
  }
}
