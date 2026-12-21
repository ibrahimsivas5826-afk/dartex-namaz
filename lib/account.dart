import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data.dart';

const adminEmail = 'dartextools@gmail.com';
const _ink = Color(0xFFFFFFFF);
const _soft = Color(0xFFC8DBE3);
const _gold = Color(0xFFFED48C);
const _ground = Color(0xFF045A7E);
const _box = Color(0xFF014867);

Widget _card(Widget child) =>
    Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: _box, borderRadius: BorderRadius.circular(16)), child: child);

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
      error = (e.code.contains('cancel')) ? 'Giriş iptal edildi' : 'Giriş yapılamadı (${e.code})';
    } catch (_) {
      error = 'Giriş yapılamadı, internet bağlantını kontrol et';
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
        return 'Güvenlik için çıkış yapıldı. Yeniden giriş yapıp tekrar dene.';
      }
      return 'Silinemedi (${e.code})';
    } catch (_) {
      return 'Silinemedi, internet bağlantını kontrol et';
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
                padding: const EdgeInsets.all(28),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.nights_stay, size: 84, color: _gold),
                  const SizedBox(height: 16),
                  const Text('Dartex Namaz Vakti', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: _ink)),
                  const SizedBox(height: 8),
                  const Text('Devam etmek için giriş yap', style: TextStyle(fontSize: 16, color: _soft)),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54), backgroundColor: Colors.white, foregroundColor: Colors.black87),
                      onPressed: a.busy ? null : a.signInGoogle,
                      icon: a.busy
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.account_circle),
                      label: const Text('Google (Gmail) ile giriş yap', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  if (a.error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 14), child: Text(a.error, style: const TextStyle(color: _gold))),
                  const SizedBox(height: 28),
                  const Text(
                    'Giriş yapınca adın ve e-posta adresin kaydedilir. Uygulamanın sahibi üye listesini görebilir. Verilerini istediğin zaman Ayarlar bölümündeki "Hesabımı sil" ile silebilirsin.',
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
              const Text('Hesabım', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              if ((u.displayName ?? '').isNotEmpty) Text(u.displayName!, style: const TextStyle(fontSize: 16)),
              Text(u.email ?? '', style: const TextStyle(color: _soft)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                OutlinedButton.icon(onPressed: a.signOut, icon: const Icon(Icons.logout), label: const Text('Çıkış yap')),
                OutlinedButton.icon(onPressed: () => _confirmDelete(context), icon: const Icon(Icons.delete_outline), label: const Text('Hesabımı sil')),
              ]),
            ])),
            const SizedBox(height: 12),
            _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Geri bildirim', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              const Text('Hata, öneri ya da istediğin bir özelliği bize yaz.', style: TextStyle(color: _soft)),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackPage())),
                icon: const Icon(Icons.rate_review),
                label: const Text('Geri bildirim gönder'),
              ),
            ])),
            const SizedBox(height: 12),
          ],
          if (a.ready && a.isAdmin) ...[
            _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Yönetici', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: _gold)),
              const SizedBox(height: 6),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.people),
                title: const Text('Üyeler'),
                subtitle: const Text('Kimler üye oldu, e-posta adresleri'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembersPage())),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.inbox),
                title: const Text('Gelen geri bildirimler'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackAdminPage())),
              ),
            ])),
            const SizedBox(height: 12),
          ],
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Hakkında', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('Dartex Namaz Vakti · Sürüm 0.1.$buildNo', style: const TextStyle(color: _soft)),
            const SizedBox(height: 4),
            const Text('Namaz vakitleri, imsakiye, alarm, oruç sayar ve ana ekran widget\'ları. Vakitler Diyanet hesabına göre alınır.', style: TextStyle(color: _soft)),
            const SizedBox(height: 8),
            const Text('Gizlilik: Giriş yaptığında adın ve e-posta adresin kaydedilir; konumun cihazından çıkmaz, sadece şehrini bulmak için kullanılır. Oruç kayıtların telefonunda durur. İstediğin zaman "Hesabımı sil" ile verilerini sildirebilirsin.',
                style: TextStyle(color: _soft, fontSize: 13)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              TextButton.icon(
                onPressed: () => launchUrl(Uri.parse('https://dartextools.com'), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.language),
                label: const Text('dartextools.com'),
              ),
              TextButton.icon(
                onPressed: () => launchUrl(Uri.parse('mailto:$adminEmail'), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.mail_outline),
                label: const Text('İletişim'),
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
        title: const Text('Hesabın silinsin mi?'),
        content: const Text('Üyelik kaydın silinir ve çıkış yapılır. Bu işlem geri alınamaz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Sil')),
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Teşekkürler, geri bildirimin gönderildi' : 'Gönderilemedi, internet bağlantını kontrol et')));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ground,
      appBar: AppBar(backgroundColor: _ground, title: const Text('Geri bildirim')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Expanded(
            child: TextField(
              controller: c,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              maxLength: 1000,
              decoration: const InputDecoration(hintText: 'Düşüncelerini yaz...', border: OutlineInputBorder()),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: sending ? null : send,
              icon: const Icon(Icons.send),
              label: Text(sending ? 'Gönderiliyor...' : 'Gönder'),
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
      appBar: AppBar(backgroundColor: _ground, title: const Text('Üyeler')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Liste açılamadı. Firestore kuralları yüklenmemiş ya da bu hesap yönetici değil.', style: TextStyle(color: _gold)),
            );
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs.map((d) => d.data()).toList();
          DateTime? created(Map<String, dynamic> m) => (m['createdAt'] as Timestamp?)?.toDate();
          docs.sort((a, b) => (created(b) ?? DateTime(2000)).compareTo(created(a) ?? DateTime(2000)));
          final emails = docs.map((m) => (m['email'] ?? '').toString()).where((e) => e.isNotEmpty).toList();
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(children: [
                Expanded(child: Text('${docs.length} üye', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: emails.join('\n')));
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('E-posta adresleri kopyalandı')));
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Adresleri kopyala'),
                ),
              ]),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: docs.length,
                itemBuilder: (c, i) {
                  final m = docs[i];
                  final last = (m['lastLogin'] as Timestamp?)?.toDate();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text((m['name'] ?? '').toString().isEmpty ? '(isimsiz)' : m['name'].toString(), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      SelectableText((m['email'] ?? '').toString(), style: const TextStyle(color: _gold)),
                      const SizedBox(height: 4),
                      Text('Üyelik: ${dateText(created(m))}', style: const TextStyle(color: _soft, fontSize: 12)),
                      Text('Son giriş: ${dateText(last)} · Sürüm ${m['version'] ?? '-'}', style: const TextStyle(color: _soft, fontSize: 12)),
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
      appBar: AppBar(backgroundColor: _ground, title: const Text('Geri bildirimler')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('feedback').snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Liste açılamadı. Firestore kuralları yüklenmemiş ya da bu hesap yönetici değil.', style: TextStyle(color: _gold)),
            );
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs.toList();
          DateTime? when(QueryDocumentSnapshot<Map<String, dynamic>> d) => (d.data()['createdAt'] as Timestamp?)?.toDate();
          docs.sort((a, b) => (when(b) ?? DateTime(2000)).compareTo(when(a) ?? DateTime(2000)));
          if (docs.isEmpty) return const Center(child: Text('Henüz geri bildirim yok', style: TextStyle(color: _soft)));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (c, i) {
              final d = docs[i];
              final m = d.data();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text('${m['name'] ?? ''} · ${m['email'] ?? ''}', style: const TextStyle(color: _gold, fontSize: 13))),
                    IconButton(
                      tooltip: 'Sil',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => d.reference.delete(),
                    ),
                  ]),
                  SelectableText((m['text'] ?? '').toString()),
                  const SizedBox(height: 4),
                  Text('${dateText(when(d))} · Sürüm ${m['version'] ?? '-'}', style: const TextStyle(color: _soft, fontSize: 12)),
                ])),
              );
            },
          );
        },
      ),
    );
  }
}
