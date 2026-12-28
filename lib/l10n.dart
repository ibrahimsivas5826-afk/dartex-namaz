// Generated text table: 6 languages (tr, en, ar, de, fr, es). Do not edit by hand; see the l10n generator.
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const langCodes = ['tr', 'en', 'ar', 'de', 'fr', 'es'];
const langNames = {
  'tr': 'Türkçe',
  'en': 'English',
  'ar': 'العربية',
  'de': 'Deutsch',
  'fr': 'Français',
  'es': 'Español',
};

class L extends ChangeNotifier {
  L._();
  static final L i = L._();
  static String code = 'tr';

  static int get idx {
    final n = langCodes.indexOf(code);
    return n < 0 ? 0 : n;
  }

  void ping() => notifyListeners();

  static void load(SharedPreferences p) {
    final s = p.getString('lang');
    if (s != null && langCodes.contains(s)) {
      code = s;
      return;
    }
    final d = PlatformDispatcher.instance.locale.languageCode;
    code = langCodes.contains(d) ? d : 'tr';
  }

  static Future<void> set(SharedPreferences p, String c) async {
    code = c;
    await p.setString('lang', c);
    i.ping();
  }

  static String t(String k) {
    final v = _s[k];
    if (v == null) return k;
    return v[idx];
  }

  static String f(String k, Map<String, Object> a) {
    var s = t(k);
    a.forEach((x, y) => s = s.replaceAll('{$x}', '$y'));
    return s;
  }

  static List<String> arr(String k) => _a[k]![idx].split('|');
  static String month(int m) => arr('months')[m - 1];
  static String monthShort(int m) => arr('mshort')[m - 1];
  static String pname(int i) => t('pn$i');
  static List<String> words() => [for (final w in _w) w[idx]];

  /// Texts that the native widgets (Kotlin) show; written into the widget json.
  static Map<String, dynamic> widgetLabels() => {
        'left': t('left'),
        'namaz': t('w_namaz'),
        'imsakiye': t('w_imsak'),
        'open_app': t('open_app'),
        'ram_over': t('ram_over'),
        'to_ram': t('to_ram'),
        'n_days': t('n_days_w'),
        'first_fast': t('first_fast'),
        'fast_n': t('fast_n'),
        'no_debt': t('no_debt'),
        'enter_app': t('enter_app'),
        'ft_kaza': t('ft_kaza'),
        'done_short': t('done_short'),
        'pct_done': t('pct_done'),
        'last_fast': t('last_fast'),
        'no_fast_rec': t('no_fast_rec'),
        'days_left': t('days_left'),
        'kaza_title': t('kaza_t'),
        'today': t('today'),
        'yesterday': t('yesterday'),
        'c_pzt': t('c_pzt'),
        'c_per': t('c_per'),
        'c_naf': t('tile_nafile'),
        'c_ram': t('tile_ramazan'),
        't_pazartesi': t('tile_pazartesi'),
        't_persembe': t('tile_persembe'),
        't_nafile': t('tile_nafile'),
        't_ramazan': t('tile_ramazan'),
        'iftar': t('iftar'),
        'zk_title': t('zk_title'),
        'zk_today': t('zk_today'),
        'zk_done': t('zk_done'),
        'zk_tap': t('zk_tap'),
        'zk_reset': t('zk_reset'),
        'zk_next': t('zk_next'),
        'pnames': [for (var n = 0; n < 6; n++) t('pn$n')],
        'months': arr('months'),
        'mshort': arr('mshort'),
        'hijri': arr('hijri'),
        'dow': arr('dow'),
      };
}

const _s = <String, List<String>>{
  'pn0': ['İmsak', 'Fajr', 'الفجر', 'Fadschr', 'Fajr', 'Fajr'],
  'pn1': ['Güneş', 'Sunrise', 'الشروق', 'Sonnenaufgang', 'Lever du soleil', 'Amanecer'],
  'pn2': ['Öğle', 'Dhuhr', 'الظهر', 'Dhuhr', 'Dhuhr', 'Dhuhr'],
  'pn3': ['İkindi', 'Asr', 'العصر', 'Asr', 'Asr', 'Asr'],
  'pn4': ['Akşam', 'Maghrib', 'المغرب', 'Maghrib', 'Maghrib', 'Maghrib'],
  'pn5': ['Yatsı', 'Isha', 'العشاء', 'Ischa', 'Isha', 'Isha'],
  'iftar': ['İftar', 'Iftar', 'الإفطار', 'Iftar', 'Iftar', 'Iftar'],
  'update_t': ['Yeni sürüm var', 'New version available', 'يتوفر إصدار جديد', 'Neue Version verfügbar', 'Nouvelle version disponible', 'Nueva versión disponible'],
  'update_s': ['Uygulamanın içinden iner ve kurulur', 'Downloads and installs right in the app', 'يتم التنزيل والتثبيت من داخل التطبيق', 'Wird direkt in der App geladen und installiert', 'Se télécharge et s\'installe dans l\'application', 'Se descarga e instala dentro de la aplicación'],
  'upd_btn': ['Güncelle', 'Update', 'تحديث', 'Aktualisieren', 'Mettre à jour', 'Actualizar'],
  'upd_down': ['İndiriliyor: %{p}', 'Downloading: {p}%', 'جارٍ التنزيل: {p}%', 'Wird geladen: {p} %', 'Téléchargement : {p} %', 'Descargando: {p} %'],
  'upd_inst': ['Kuruluyor. Uygulama kapanırsa yeniden aç.', 'Installing. If the app closes, open it again.', 'جارٍ التثبيت. إذا أُغلق التطبيق فافتحه مجددًا.', 'Wird installiert. Falls die App schließt, öffne sie erneut.', 'Installation en cours. Si l\'application se ferme, rouvrez-la.', 'Instalando. Si la aplicación se cierra, vuelve a abrirla.'],
  'upd_ready': ['İndi ama henüz kurulmadı. "Kur"a bas, açılan ekranda onayla.', 'Downloaded but not installed yet. Tap "Install" and confirm.', 'تم التنزيل ولم يُثبَّت بعد. اضغط «تثبيت» ثم أكّد.', 'Geladen, aber noch nicht installiert. Auf „Installieren“ tippen und bestätigen.', 'Téléchargée mais pas encore installée. Appuyez sur « Installer » et confirmez.', 'Descargada pero aún no instalada. Toca «Instalar» y confirma.'],
  'upd_inst_btn': ['Kur', 'Install', 'تثبيت', 'Installieren', 'Installer', 'Instalar'],
  'upd_perm': ['Bir kerelik izin gerekiyor: açılan ekranda izni aç, sonra geri dön', 'One-time permission needed: turn it on in the screen that opens, then come back', 'يلزم إذن لمرة واحدة: فعّله في الشاشة التي تظهر ثم ارجع', 'Einmalige Erlaubnis nötig: im geöffneten Bildschirm einschalten, dann zurückkehren', 'Autorisation unique nécessaire : activez-la dans l\'écran qui s\'ouvre, puis revenez', 'Se necesita un permiso único: actívalo en la pantalla que se abre y vuelve'],
  'upd_fail': ['Olmadı. Tekrar dokunursan tarayıcıdan iner.', 'It did not work. Tap again to download in the browser.', 'لم ينجح ذلك. اضغط مجددًا للتنزيل من المتصفح.', 'Hat nicht geklappt. Erneut tippen, um im Browser zu laden.', 'Échec. Appuyez encore pour télécharger dans le navigateur.', 'No funcionó. Toca otra vez para descargar en el navegador.'],
  'nav_times': ['Vakitler', 'Times', 'الأوقات', 'Zeiten', 'Horaires', 'Horarios'],
  'nav_imsak': ['İmsakiye', 'Ramadan', 'إمساكية', 'Ramadan', 'Ramadan', 'Ramadán'],
  'nav_fast': ['Oruç', 'Fasting', 'الصيام', 'Fasten', 'Jeûne', 'Ayuno'],
  'nav_alarms': ['Alarmlar', 'Alarms', 'التنبيهات', 'Alarme', 'Alarmes', 'Alarmas'],
  'nav_settings': ['Ayarlar', 'Settings', 'الإعدادات', 'Einstellungen', 'Réglages', 'Ajustes'],
  'loading': ['Vakitler yükleniyor. İnternet bağlantısı gerekir.', 'Loading prayer times. An internet connection is needed.', 'جارٍ تحميل الأوقات. يلزم اتصال بالإنترنت.', 'Gebetszeiten werden geladen. Internetverbindung erforderlich.', 'Chargement des horaires. Une connexion Internet est nécessaire.', 'Cargando horarios. Se necesita conexión a Internet.'],
  'next_prayer': ['Sıradaki vakit', 'Next prayer', 'الصلاة القادمة', 'Nächstes Gebet', 'Prochaine prière', 'Próxima oración'],
  'left': ['kaldı', 'left', 'متبقي', 'verbleiben', 'restant', 'restante'],
  'ram_to': ['Ramazan\'a {n} gün', '{n} days to Ramadan', 'باقي {n} يوم على رمضان', 'Noch {n} Tage bis Ramadan', '{n} jours avant le Ramadan', 'Faltan {n} días para Ramadán'],
  'ram_day': ['Ramazan {n}. gün', 'Ramadan day {n}', 'رمضان اليوم {n}', 'Ramadan, Tag {n}', 'Ramadan, jour {n}', 'Ramadán, día {n}'],
  'imsak_title': ['Ramazan imsakiyesi · {city}', 'Ramadan timetable · {city}', 'إمساكية رمضان · {city}', 'Ramadan-Kalender · {city}', 'Calendrier du Ramadan · {city}', 'Calendario de Ramadán · {city}'],
  'ram_undef': ['Ramazan tarihleri henüz tanımlı değil.', 'Ramadan dates are not defined yet.', 'لم يتم تحديد تواريخ رمضان بعد.', 'Die Ramadan-Daten sind noch nicht festgelegt.', 'Les dates du Ramadan ne sont pas encore définies.', 'Las fechas de Ramadán aún no están definidas.'],
  'imsak_net': ['İmsakiye için internet bağlantısı gerekir; vakitler alınınca burada görünür.', 'An internet connection is needed for the timetable; it appears here once the times are loaded.', 'يلزم اتصال بالإنترنت للإمساكية؛ تظهر هنا بعد تحميل الأوقات.', 'Für den Kalender wird Internet benötigt; er erscheint hier, sobald die Zeiten geladen sind.', 'Une connexion Internet est nécessaire pour le calendrier ; il apparaît ici une fois les horaires chargés.', 'Se necesita Internet para el calendario; aparecerá aquí cuando se carguen los horarios.'],
  'col_day': ['Gün', 'Day', 'اليوم', 'Tag', 'Jour', 'Día'],
  'day_row': ['{n}. gün · {d} {m}', 'Day {n} · {d} {m}', 'اليوم {n} · {d} {m}', 'Tag {n} · {d}. {m}', 'Jour {n} · {d} {m}', 'Día {n} · {d} {m}'],
  'nav_zikir': ['Zikir', 'Dhikr', 'الذكر', 'Dhikr', 'Dhikr', 'Dhikr'],
  'nav_set_s': ['Ayarlar', 'Settings', 'الإعدادات', 'Optionen', 'Réglages', 'Ajustes'],
  'zk_title': ['Zikirmatik', 'Dhikr Counter', 'المسبحة', 'Dhikr-Zähler', 'Compteur de dhikr', 'Contador de dhikr'],
  'zk_widget_s': ['Ana ekranda dokundukça sayar; zikri değiştirir, sıfırlar. Sayı uygulamayla aynıdır.', 'Counts on the home screen as you tap; switch the dhikr or reset it. The count is shared with the app.', 'تعدّ على الشاشة الرئيسية مع كل لمسة، ويمكنك تغيير الذكر أو التصفير. العدد مشترك مع التطبيق.', 'Zählt beim Tippen auf dem Startbildschirm; Dhikr wechseln oder zurücksetzen. Der Stand ist derselbe wie in der App.', 'Compte à chaque appui sur l\'écran d\'accueil ; changez de dhikr ou remettez à zéro. Le compte est le même que dans l\'application.', 'Cuenta con cada toque en la pantalla de inicio; cambia de dhikr o reinicia. La cuenta es la misma que en la aplicación.'],
  'zk_subhan': ['Sübhanallah', 'Subhanallah', 'سبحان الله', 'Subhanallah', 'Subhanallah', 'Subhanallah'],
  'zk_hamd': ['Elhamdülillah', 'Alhamdulillah', 'الحمد لله', 'Alhamdulillah', 'Alhamdulillah', 'Alhamdulillah'],
  'zk_ekber': ['Allahu ekber', 'Allahu akbar', 'الله أكبر', 'Allahu akbar', 'Allahu akbar', 'Allahu akbar'],
  'zk_tevhid': ['La ilahe illallah', 'La ilaha illallah', 'لا إله إلا الله', 'La ilaha illallah', 'La ilaha illallah', 'La ilaha illallah'],
  'zk_istigfar': ['Estağfirullah', 'Astaghfirullah', 'أستغفر الله', 'Astaghfirullah', 'Astaghfirullah', 'Astaghfirullah'],
  'zk_salavat': ['Salavat', 'Salawat', 'الصلاة على النبي', 'Salawat', 'Salawat', 'Salawat'],
  'zk_serbest': ['Serbest sayım', 'Free count', 'عدّ حر', 'Freies Zählen', 'Comptage libre', 'Conteo libre'],
  'zk_today': ['Bugün: {n}', 'Today: {n}', 'اليوم: {n}', 'Heute: {n}', 'Aujourd\'hui : {n}', 'Hoy: {n}'],
  'zk_total': ['Toplam', 'Total', 'المجموع', 'Gesamt', 'Total', 'Total'],
  'zk_rounds': ['Tur', 'Rounds', 'الجولات', 'Runden', 'Tours', 'Vueltas'],
  'zk_done': ['Tamam', 'Done', 'تم', 'Fertig', 'Terminé', 'Hecho'],
  'zk_tap': ['Saymak için dokun', 'Tap to count', 'المس للعدّ', 'Zum Zählen tippen', 'Appuyez pour compter', 'Toca para contar'],
  'zk_reset': ['Sıfırla', 'Reset', 'تصفير', 'Zurücksetzen', 'Remettre à zéro', 'Reiniciar'],
  'zk_reset_t': ['Neyi sıfırlayalım?', 'What should be reset?', 'ما الذي تريد تصفيره؟', 'Was soll zurückgesetzt werden?', 'Que faut-il remettre à zéro ?', '¿Qué quieres reiniciar?'],
  'zk_reset_c': ['Bu zikrin sayacı ve turları', 'Count and rounds of this dhikr', 'عداد هذا الذكر وجولاته', 'Zähler und Runden dieses Dhikr', 'Compteur et tours de ce dhikr', 'Contador y vueltas de este dhikr'],
  'zk_reset_d': ['Bugünkü zikir sayısı', 'Today\'s dhikr count', 'عدد أذكار اليوم', 'Heutige Dhikr-Zahl', 'Nombre de dhikr du jour', 'Número de dhikr de hoy'],
  'zk_reset_o': ['Bu zikrin toplam sayısı', 'Total of this dhikr', 'مجموع هذا الذكر', 'Gesamtzahl dieses Dhikr', 'Total de ce dhikr', 'Total de este dhikr'],
  'zk_reset_b': ['Hepsi (bütün zikirlerin tüm sayıları)', 'Everything (all counts of all dhikrs)', 'الكل (جميع أعداد كل الأذكار)', 'Alles (alle Zahlen aller Dhikrs)', 'Tout (tous les nombres de tous les dhikrs)', 'Todo (todos los números de todos los dhikrs)'],
  'zk_undo': ['Geri al', 'Undo', 'تراجع', 'Rückgängig', 'Annuler', 'Deshacer'],
  'zk_goal': ['Hedef', 'Goal', 'الهدف', 'Ziel', 'Objectif', 'Objetivo'],
  'zk_goal_h': ['0 yazarsan hedefsiz sayar', '0 counts without a goal', 'اكتب 0 للعدّ بلا هدف', '0 zählt ohne Ziel', '0 compte sans objectif', '0 cuenta sin objetivo'],
  'zk_add': ['Zikir ekle', 'Add dhikr', 'إضافة ذكر', 'Dhikr hinzufügen', 'Ajouter un dhikr', 'Añadir dhikr'],
  'zk_name': ['Zikrin adı', 'Name of the dhikr', 'اسم الذكر', 'Name des Dhikr', 'Nom du dhikr', 'Nombre del dhikr'],
  'zk_del_q': ['"{n}" silinsin mi?', 'Delete "{n}"?', 'هل تريد حذف "{n}"؟', '"{n}" löschen?', 'Supprimer « {n} » ?', '¿Eliminar "{n}"?'],
  'zk_vib': ['Titreşim', 'Vibration', 'الاهتزاز', 'Vibration', 'Vibration', 'Vibración'],
  'zk_vib_on': ['Titreşim açık', 'Vibration on', 'الاهتزاز مفعّل', 'Vibration an', 'Vibration activée', 'Vibración activada'],
  'zk_vib_off': ['Titreşim kapalı', 'Vibration off', 'الاهتزاز متوقف', 'Vibration aus', 'Vibration désactivée', 'Vibración desactivada'],
  'zk_next': ['Sonraki zikir', 'Next dhikr', 'الذكر التالي', 'Nächster Dhikr', 'Dhikr suivant', 'Dhikr siguiente'],
  'zk_w_btn': ['Zikirmatik widget\'ını ana ekrana ekle', 'Add the counter to the home screen', 'إضافة المسبحة إلى الشاشة الرئيسية', 'Zähler zum Startbildschirm hinzufügen', 'Ajouter le compteur à l\'écran d\'accueil', 'Añadir el contador a la pantalla de inicio'],
  'alarms_intro': ['Her vakit için istersen vaktinde, istersen vaktinden önce (dakikasını sen seç), istersen ikisi de çalsın. Her biri için ayrı ses seçebilirsin.', 'For each prayer you can have an alarm at the prayer time, before it (you choose the minutes), or both. You can pick a separate sound for each.', 'لكل صلاة يمكنك ضبط تنبيه عند الوقت أو قبله (تختار الدقائق) أو كليهما. ويمكنك اختيار صوت مختلف لكل تنبيه.', 'Für jedes Gebet kann ein Alarm zur Gebetszeit, davor (Minuten frei wählbar) oder beides läuten. Für jeden kannst du einen eigenen Ton wählen.', 'Pour chaque prière, vous pouvez activer une alarme à l\'heure, avant l\'heure (vous choisissez les minutes) ou les deux. Chaque alarme peut avoir son propre son.', 'Para cada oración puedes activar una alarma a la hora, antes de la hora (tú eliges los minutos) o ambas. Puedes elegir un sonido distinto para cada una.'],
  'perm_btn': ['Bildirim ve alarm izinlerini ver', 'Grant notification and alarm permissions', 'منح أذونات الإشعارات والتنبيهات', 'Benachrichtigungs- und Alarmberechtigung erteilen', 'Accorder les autorisations de notification et d\'alarme', 'Conceder permisos de notificaciones y alarmas'],
  'insist_t': ['Kapatılana kadar çal', 'Ring until dismissed', 'استمر في الرنين حتى الإيقاف', 'Läuten, bis es beendet wird', 'Sonner jusqu\'à l\'arrêt', 'Sonar hasta que se cierre'],
  'insist_s': ['Ses bitince yeniden başlar, bildirimi kapatınca durur', 'The sound restarts when it ends and stops when you dismiss the notification', 'يعاد الصوت عند انتهائه ويتوقف عند إغلاق الإشعار', 'Der Ton startet neu, bis du die Benachrichtigung schließt', 'Le son recommence à la fin et s\'arrête quand vous fermez la notification', 'El sonido se repite al terminar y se detiene al cerrar la notificación'],
  'sounds': ['Sesler', 'Sounds', 'الأصوات', 'Töne', 'Sons', 'Sonidos'],
  'try': ['Dene', 'Test', 'تجربة', 'Testen', 'Tester', 'Probar'],
  'del': ['Sil', 'Delete', 'حذف', 'Löschen', 'Supprimer', 'Eliminar'],
  'sound_added': ['{n} ses eklendi', '{n} sound(s) added', 'تمت إضافة {n} صوت', '{n} Ton/Töne hinzugefügt', '{n} son(s) ajouté(s)', '{n} sonido(s) añadido(s)'],
  'sound_none': ['Ses eklenmedi', 'No sound added', 'لم تتم إضافة أي صوت', 'Kein Ton hinzugefügt', 'Aucun son ajouté', 'No se añadió ningún sonido'],
  'add_phone': ['Telefondan ses ekle (birden fazla seçebilirsin)', 'Add sounds from phone (you can pick several)', 'إضافة أصوات من الهاتف (يمكنك اختيار أكثر من واحد)', 'Töne vom Telefon hinzufügen (mehrere möglich)', 'Ajouter des sons du téléphone (plusieurs possibles)', 'Añadir sonidos del teléfono (puedes elegir varios)'],
  'add_link': ['Linkten ses ekle (ezan vb.)', 'Add sound from link (adhan etc.)', 'إضافة صوت من رابط (أذان وغيره)', 'Ton über Link hinzufügen (Adhan usw.)', 'Ajouter un son depuis un lien (adhan, etc.)', 'Añadir sonido desde un enlace (adhán, etc.)'],
  'link_title': ['Ses linki', 'Sound link', 'رابط الصوت', 'Ton-Link', 'Lien du son', 'Enlace del sonido'],
  'cancel': ['Vazgeç', 'Cancel', 'إلغاء', 'Abbrechen', 'Annuler', 'Cancelar'],
  'dl_add': ['İndir ve ekle', 'Download and add', 'تنزيل وإضافة', 'Laden und hinzufügen', 'Télécharger et ajouter', 'Descargar y añadir'],
  'downloading': ['İndiriliyor...', 'Downloading...', 'جارٍ التنزيل...', 'Wird geladen...', 'Téléchargement...', 'Descargando...'],
  'sound_ok': ['Ses eklendi', 'Sound added', 'تمت إضافة الصوت', 'Ton hinzugefügt', 'Son ajouté', 'Sonido añadido'],
  'sound_fail': ['Ses indirilemedi, linkin doğrudan bir ses dosyası (mp3, wav...) olması gerekir', 'Could not download the sound. The link must point directly to an audio file (mp3, wav...)', 'تعذر تنزيل الصوت. يجب أن يشير الرابط مباشرة إلى ملف صوتي (mp3, wav...)', 'Ton konnte nicht geladen werden. Der Link muss direkt auf eine Audiodatei (mp3, wav...) zeigen', 'Impossible de télécharger le son. Le lien doit pointer directement vers un fichier audio (mp3, wav...)', 'No se pudo descargar el sonido. El enlace debe apuntar directamente a un archivo de audio (mp3, wav...)'],
  'sahur_t': ['Sahur davulu', 'Suhoor drum', 'طبل السحور', 'Sahur-Trommel', 'Tambour du suhoor', 'Tambor del suhoor'],
  'sahur_d': ['Ramazan boyunca her gün imsaktan önce davul çalar, sahura kalkarsın.', 'Throughout Ramadan a drum sounds before Fajr each day so you wake up for suhoor.', 'طوال رمضان يُقرع الطبل كل يوم قبل الفجر لتستيقظ للسحور.', 'Im Ramadan ertönt täglich vor dem Fadschr eine Trommel, damit du zum Sahur aufstehst.', 'Pendant le Ramadan, un tambour retentit chaque jour avant l\'aube pour vous réveiller pour le suhoor.', 'Durante Ramadán suena un tambor cada día antes del Fajr para despertarte al suhoor.'],
  'sahur_sw': ['Sahurda davul çalsın', 'Play the drum at suhoor', 'تشغيل الطبل وقت السحور', 'Trommel zum Sahur abspielen', 'Jouer le tambour au suhoor', 'Sonar el tambor en el suhoor'],
  'sahur_before': ['İmsaktan {n} dakika önce', '{n} minutes before Fajr', 'قبل الفجر بـ {n} دقيقة', '{n} Minuten vor dem Fadschr', '{n} minutes avant l\'aube', '{n} minutos antes del Fajr'],
  'min_short': ['dk', 'min', 'د', 'Min.', 'min', 'min'],
  'at_time': ['Vaktinde çal', 'Ring at prayer time', 'رنين عند وقت الصلاة', 'Zur Gebetszeit läuten', 'Sonner à l\'heure de la prière', 'Sonar a la hora de la oración'],
  'before_time': ['Vakitten önce çal', 'Ring before prayer time', 'رنين قبل وقت الصلاة', 'Vor der Gebetszeit läuten', 'Sonner avant l\'heure de la prière', 'Sonar antes de la hora de la oración'],
  'before_n': ['Vaktinden {n} dakika önce', '{n} minutes before', 'قبل الوقت بـ {n} دقيقة', '{n} Minuten vorher', '{n} minutes avant', '{n} minutos antes'],
  'snd_default': ['Telefonun alarm sesi', 'Phone\'s alarm sound', 'صوت منبه الهاتف', 'Alarmton des Telefons', 'Sonnerie d\'alarme du téléphone', 'Sonido de alarma del teléfono'],
  'snd_drum': ['Davul (örnek)', 'Drum (sample)', 'طبل (عينة)', 'Trommel (Beispiel)', 'Tambour (exemple)', 'Tambor (ejemplo)'],
  'snd_drummer': ['Ramazan davulcusu', 'Ramadan drummer', 'مسحراتي رمضان', 'Ramadan-Trommler', 'Tambour du Ramadan', 'Tamborilero de Ramadán'],
  'snd_azan': ['Ezan', 'Adhan', 'أذان', 'Adhan', 'Adhan', 'Adhán'],
  'city_is': ['Şehir: {c}', 'City: {c}', 'المدينة: {c}', 'Stadt: {c}', 'Ville : {c}', 'Ciudad: {c}'],
  'auto_loc': ['Konuma göre otomatik', 'Automatic by location', 'تلقائي حسب الموقع', 'Automatisch nach Standort', 'Automatique selon la position', 'Automático según la ubicación'],
  'auto_loc_s': ['Uygulamayı açınca konumuna göre şehir seçilir', 'The city is chosen from your location when the app opens', 'يتم اختيار المدينة حسب موقعك عند فتح التطبيق', 'Beim Öffnen der App wird die Stadt nach deinem Standort gewählt', 'La ville est choisie selon votre position à l\'ouverture de l\'application', 'La ciudad se elige según tu ubicación al abrir la aplicación'],
  'pick_city': ['Şehri elle seç', 'Choose the city manually', 'اختر المدينة يدويًا', 'Stadt manuell wählen', 'Choisir la ville manuellement', 'Elegir la ciudad manualmente'],
  'city_hint': ['Şehir adı yaz', 'Type a city name', 'اكتب اسم المدينة', 'Stadtnamen eingeben', 'Saisissez un nom de ville', 'Escribe el nombre de la ciudad'],
  'searching': ['Aranıyor...', 'Searching...', 'جارٍ البحث...', 'Suche läuft...', 'Recherche...', 'Buscando...'],
  'city_none': ['Şehir bulunamadı', 'City not found', 'لم يتم العثور على المدينة', 'Stadt nicht gefunden', 'Ville introuvable', 'Ciudad no encontrada'],
  'search_fail': ['Arama yapılamadı, internet bağlantısını kontrol et', 'Search failed. Check your internet connection', 'تعذر البحث، تحقق من اتصال الإنترنت', 'Suche fehlgeschlagen. Prüfe deine Internetverbindung', 'Recherche impossible. Vérifiez votre connexion Internet', 'No se pudo buscar. Revisa tu conexión a Internet'],
  'widget_t': ['Ana ekran widget\'ı', 'Home screen widget', 'ودجت الشاشة الرئيسية', 'Startbildschirm-Widget', 'Widget d\'écran d\'accueil', 'Widget de pantalla de inicio'],
  'widget_d': ['Dört widget var: Namaz Vakti (sıradaki vakit, geri sayım, günün vakitleri), Zikirmatik (dokundukça sayar), Oruç Sayar ve İmsakiye (tüm Ramazan günleri).', 'Four widgets: Prayer Times (next prayer, countdown, the day\'s times), Dhikr Counter (counts as you tap), Fast Counter, and Ramadan Timetable (all Ramadan days).', 'أربع ودجات: أوقات الصلاة (الصلاة القادمة والعد التنازلي وأوقات اليوم)، والمسبحة (تعدّ مع كل لمسة)، وعداد الصيام، وإمساكية رمضان (كل أيام رمضان).', 'Vier Widgets: Gebetszeiten (nächstes Gebet, Countdown, Zeiten des Tages), Dhikr-Zähler (zählt beim Tippen), Fastenzähler und Ramadan-Kalender (alle Ramadan-Tage).', 'Quatre widgets : Horaires de prière (prochaine prière, compte à rebours, horaires du jour), Compteur de dhikr (compte à chaque appui), Compteur de jeûne et Calendrier du Ramadan (tous les jours du Ramadan).', 'Cuatro widgets: Horarios de oración (próxima oración, cuenta atrás, horarios del día), Contador de dhikr (cuenta con cada toque), Contador de ayuno y Calendario de Ramadán (todos los días de Ramadán).'],
  'widget_btn': ['Ana ekrana widget ekle', 'Add widget to home screen', 'إضافة ودجت إلى الشاشة الرئيسية', 'Widget zum Startbildschirm hinzufügen', 'Ajouter un widget à l\'écran d\'accueil', 'Añadir widget a la pantalla de inicio'],
  'pin_fb': ['Ana ekrana uzun bas, Widget\'lar > Dartex Namaz Vakti', 'Long-press the home screen, then Widgets > Dartex Namaz Vakti', 'اضغط مطولًا على الشاشة الرئيسية ثم الودجات > Dartex Namaz Vakti', 'Startbildschirm lange drücken, dann Widgets > Dartex Namaz Vakti', 'Appuyez longuement sur l\'écran d\'accueil, puis Widgets > Dartex Namaz Vakti', 'Mantén pulsada la pantalla de inicio y ve a Widgets > Dartex Namaz Vakti'],
  'pick_t': ['Hangi widget\'ı ekleyelim?', 'Which widget should we add?', 'أي ودجت تريد إضافته؟', 'Welches Widget soll hinzugefügt werden?', 'Quel widget ajouter ?', '¿Qué widget quieres añadir?'],
  'pick_d': ['Ekledikten sonra boyutunu değiştirmek için ana ekranda widget\'a uzun bas, kenarlardaki tutamaçları çek. Küçültünce sadeleşir, büyütünce daha çok bilgi gösterir.', 'After adding it, long-press the widget on the home screen and drag the edge handles to resize. Smaller shows less, larger shows more.', 'بعد الإضافة اضغط مطولًا على الودجت واسحب المقابض الجانبية لتغيير حجمه. كلما صغر عرض معلومات أقل وكلما كبر عرض أكثر.', 'Nach dem Hinzufügen das Widget lange drücken und an den Griffen die Größe ändern. Kleiner zeigt weniger, größer mehr Informationen.', 'Après l\'ajout, appuyez longuement sur le widget et tirez les poignées pour le redimensionner. Plus petit, il affiche moins ; plus grand, il affiche plus.', 'Tras añadirlo, mantén pulsado el widget y arrastra los tiradores para cambiar su tamaño. Más pequeño muestra menos; más grande, más información.'],
  'w_namaz': ['Namaz Vakti', 'Prayer Times', 'أوقات الصلاة', 'Gebetszeiten', 'Horaires de prière', 'Horarios de oración'],
  'w_namaz_s': ['Sıradaki vakit, geri sayım, 6 vakit, tarih ve günün sözü', 'Next prayer, countdown, the 6 times, date and a saying of the day', 'الصلاة القادمة والعد التنازلي والأوقات الستة والتاريخ وقول اليوم', 'Nächstes Gebet, Countdown, die 6 Zeiten, Datum und Spruch des Tages', 'Prochaine prière, compte à rebours, les 6 horaires, date et parole du jour', 'Próxima oración, cuenta atrás, los 6 horarios, fecha y frase del día'],
  'w_oruc': ['Oruç Sayar', 'Fast Counter', 'عداد الصيام', 'Fastenzähler', 'Compteur de jeûne', 'Contador de ayuno'],
  'w_oruc_s': ['Kaza orucundan kalan gün, halka ve Pazartesi, Perşembe, nafile, Ramazan sayıları', 'Days left of make-up fasts, a progress ring and counts for Monday, Thursday, voluntary and Ramadan fasts', 'الأيام المتبقية من قضاء الصيام وحلقة التقدم وأعداد صيام الاثنين والخميس والتطوع ورمضان', 'Verbleibende Nachhol-Fastentage, Fortschrittsring und Zähler für Montag, Donnerstag, freiwillig und Ramadan', 'Jours de rattrapage restants, anneau de progression et compteurs lundi, jeudi, surérogatoire et Ramadan', 'Días de recuperación restantes, anillo de progreso y contadores de lunes, jueves, voluntario y Ramadán'],
  'w_imsak': ['İmsakiye', 'Ramadan Timetable', 'إمساكية رمضان', 'Ramadan-Kalender', 'Calendrier du Ramadan', 'Calendario de Ramadán'],
  'w_imsak_s': ['Ramazan\'ın tüm günleri; tutulan oruçların üstü çizilir, güncel oruç işaretlenir', 'All days of Ramadan; completed fasts are struck through and the current one is highlighted', 'كل أيام رمضان؛ تُشطب الأيام المنتهية ويُميَّز اليوم الحالي', 'Alle Ramadan-Tage; vergangene Tage sind durchgestrichen, der aktuelle ist markiert', 'Tous les jours du Ramadan ; les jours passés sont barrés, le jour en cours est mis en évidence', 'Todos los días de Ramadán; los pasados aparecen tachados y el actual resaltado'],
  'add_this': ['Bunu ekle', 'Add this', 'أضف هذا', 'Dieses hinzufügen', 'Ajouter celui-ci', 'Añadir este'],
  'version': ['Sürüm 0.1.{n}', 'Version 0.1.{n}', 'الإصدار 0.1.{n}', 'Version 0.1.{n}', 'Version 0.1.{n}', 'Versión 0.1.{n}'],
  'up_to_date': ['Güncel', 'Up to date', 'محدَّث', 'Aktuell', 'À jour', 'Actualizado'],
  'check_update': ['Güncellemeyi kontrol et', 'Check for updates', 'التحقق من التحديثات', 'Nach Updates suchen', 'Rechercher des mises à jour', 'Buscar actualizaciones'],
  'lang_t': ['Dil', 'Language', 'اللغة', 'Sprache', 'Langue', 'Idioma'],
  'status_updating': ['Güncelleniyor...', 'Updating...', 'جارٍ التحديث...', 'Wird aktualisiert...', 'Mise à jour...', 'Actualizando...'],
  'loc_fail': ['Konum alınamadı, kayıtlı şehir kullanılıyor', 'Location unavailable, using the saved city', 'تعذر تحديد الموقع، يتم استخدام المدينة المحفوظة', 'Standort nicht verfügbar, gespeicherte Stadt wird verwendet', 'Position indisponible, la ville enregistrée est utilisée', 'Ubicación no disponible, se usa la ciudad guardada'],
  'net_fail': ['İnternet yok ya da vakitler alınamadı; kayıtlı vakitler gösteriliyor', 'No internet or times could not be loaded; showing saved times', 'لا يوجد إنترنت أو تعذر تحميل الأوقات؛ تُعرض الأوقات المحفوظة', 'Kein Internet oder Zeiten nicht ladbar; gespeicherte Zeiten werden angezeigt', 'Pas de connexion ou horaires indisponibles ; les horaires enregistrés sont affichés', 'Sin Internet o no se pudieron cargar los horarios; se muestran los guardados'],
  'alarm_fail': ['Alarmlar kurulamadı: izinleri kontrol et', 'Could not set alarms: check permissions', 'تعذر ضبط التنبيهات: تحقق من الأذونات', 'Alarme konnten nicht gesetzt werden: Berechtigungen prüfen', 'Impossible de programmer les alarmes : vérifiez les autorisations', 'No se pudieron programar las alarmas: revisa los permisos'],
  'my_loc': ['Konumum', 'My location', 'موقعي', 'Mein Standort', 'Ma position', 'Mi ubicación'],
  'notif_ch_desc': ['Namaz vakti alarmları', 'Prayer time alarms', 'تنبيهات أوقات الصلاة', 'Gebetszeit-Alarme', 'Alarmes des heures de prière', 'Alarmas de horarios de oración'],
  'notif_ch': ['Vakit: {s}', 'Prayer: {s}', 'الصلاة: {s}', 'Gebet: {s}', 'Prière : {s}', 'Oración: {s}'],
  'test_t': ['Deneme', 'Test', 'تجربة', 'Test', 'Test', 'Prueba'],
  'test_b': ['Ses böyle çalacak', 'This is how it will sound', 'هكذا سيكون الصوت', 'So wird der Ton klingen', 'Voici le son', 'Así sonará'],
  'sahur_note_t': ['Sahur vakti', 'Suhoor time', 'وقت السحور', 'Sahur-Zeit', 'Heure du suhoor', 'Hora del suhoor'],
  'sahur_note_b': ['Sahura kalk · imsak {t} · {c}', 'Wake up for suhoor · Fajr {t} · {c}', 'استيقظ للسحور · الفجر {t} · {c}', 'Zum Sahur aufstehen · Fadschr {t} · {c}', 'Levez-vous pour le suhoor · aube {t} · {c}', 'Levántate al suhoor · Fajr {t} · {c}'],
  'at_note': ['{n} vakti', '{n} time', 'وقت {n}', '{n}-Zeit', 'Heure de {n}', 'Hora de {n}'],
  'pre_note': ['{n} vaktine {m} dakika kaldı', '{m} minutes until {n}', 'باقي {m} دقيقة على {n}', 'Noch {m} Minuten bis {n}', 'Plus que {m} minutes avant {n}', 'Faltan {m} minutos para {n}'],
  'today': ['Bugün', 'Today', 'اليوم', 'Heute', 'Aujourd\'hui', 'Hoy'],
  'yesterday': ['Dün', 'Yesterday', 'أمس', 'Gestern', 'Hier', 'Ayer'],
  'my_fasts': ['Oruçlarım', 'My fasts', 'صيامي', 'Meine Fastentage', 'Mes jeûnes', 'Mis ayunos'],
  'adj_debt': ['Kaza borcunu ayarla', 'Adjust make-up fast debt', 'تعديل عدد أيام القضاء', 'Nachhol-Schuld anpassen', 'Ajuster les jours à rattraper', 'Ajustar los días por recuperar'],
  'days_left': ['gün kaldı', 'days left', 'يوم متبقٍ', 'Tage übrig', 'jours restants', 'días restantes'],
  'kaza_t': ['Kaza orucu', 'Make-up fasts', 'قضاء الصيام', 'Nachholfasten', 'Jeûnes de rattrapage', 'Ayunos de recuperación'],
  'enter_debt_hint': ['Borcunu gir, kalanı sayayım', 'Enter your debt and I will count what is left', 'أدخل عدد الأيام وسأحسب المتبقي', 'Gib deine Schuld ein, ich zähle den Rest', 'Saisissez votre dette, je compte le reste', 'Introduce tu deuda y cuento lo que queda'],
  'kaza_prog': ['{d} / {t} tutuldu · %{p}', '{d} / {t} done · {p}%', 'تم {d} / {t} · {p}%', '{d} / {t} erledigt · {p} %', '{d} / {t} effectués · {p} %', '{d} / {t} hechos · {p} %'],
  'enter_debt': ['Borcu gir', 'Enter debt', 'إدخال الأيام', 'Schuld eingeben', 'Saisir la dette', 'Introducir deuda'],
  'today_done': ['Bugün işlendi', 'Recorded today', 'تم تسجيل اليوم', 'Heute eingetragen', 'Enregistré aujourd\'hui', 'Registrado hoy'],
  'fasted_today': ['Bugün tuttum', 'I fasted today', 'صمت اليوم', 'Ich habe heute gefastet', 'J\'ai jeûné aujourd\'hui', 'Hoy ayuné'],
  'add_debt': ['Borç ekle', 'Add debt', 'إضافة أيام', 'Schuld hinzufügen', 'Ajouter des jours', 'Añadir deuda'],
  'tile_pazartesi': ['Pazartesi', 'Monday', 'الاثنين', 'Montag', 'Lundi', 'Lunes'],
  'tile_persembe': ['Perşembe', 'Thursday', 'الخميس', 'Donnerstag', 'Jeudi', 'Jueves'],
  'tile_nafile': ['Nafile', 'Voluntary', 'تطوع', 'Freiwillig', 'Surérogatoire', 'Voluntario'],
  'tile_ramazan': ['Ramazan', 'Ramadan', 'رمضان', 'Ramadan', 'Ramadan', 'Ramadán'],
  'recent': ['Son tutulanlar', 'Recent fasts', 'آخر ما صمت', 'Zuletzt gefastet', 'Derniers jeûnes', 'Últimos ayunos'],
  'no_record': ['Henüz kayıt yok', 'No records yet', 'لا توجد سجلات بعد', 'Noch keine Einträge', 'Aucun enregistrement pour l\'instant', 'Aún no hay registros'],
  'see_history': ['Geçmişi gör', 'View history', 'عرض السجل', 'Verlauf ansehen', 'Voir l\'historique', 'Ver historial'],
  'add_fast': ['Oruç ekle', 'Add fast', 'إضافة صيام', 'Fasten hinzufügen', 'Ajouter un jeûne', 'Añadir ayuno'],
  'unit_days': ['gün', 'days', 'يوم', 'Tage', 'jours', 'días'],
  'add_debt_t': ['Kaza borcuna ekle', 'Add to make-up debt', 'إضافة إلى أيام القضاء', 'Zur Nachhol-Schuld hinzufügen', 'Ajouter aux jours à rattraper', 'Añadir a la deuda de recuperación'],
  'how_many': ['Kaç gün?', 'How many days?', 'كم يومًا؟', 'Wie viele Tage?', 'Combien de jours ?', '¿Cuántos días?'],
  'add': ['Ekle', 'Add', 'إضافة', 'Hinzufügen', 'Ajouter', 'Añadir'],
  'total_t': ['Toplam kaza orucu borcu', 'Total make-up fast debt', 'إجمالي أيام قضاء الصيام', 'Gesamte Nachhol-Schuld', 'Total des jeûnes à rattraper', 'Deuda total de ayunos de recuperación'],
  'eg8': ['Örn: 8', 'E.g. 8', 'مثال: 8', 'Z. B. 8', 'Ex. : 8', 'Ej.: 8'],
  'save': ['Kaydet', 'Save', 'حفظ', 'Speichern', 'Enregistrer', 'Guardar'],
  'dup_day': ['Bu güne zaten kayıt var, kaydedersen yenisiyle değişir.', 'This day already has a record; saving replaces it.', 'يوجد سجل لهذا اليوم؛ سيُستبدل عند الحفظ.', 'Für diesen Tag gibt es schon einen Eintrag; Speichern ersetzt ihn.', 'Ce jour a déjà un enregistrement ; enregistrer le remplace.', 'Este día ya tiene un registro; al guardar se reemplaza.'],
  'history': ['Geçmiş', 'History', 'السجل', 'Verlauf', 'Historique', 'Historial'],
  'fast_kaza': ['Kaza orucu', 'Make-up fast (Qada)', 'صيام القضاء', 'Nachholfasten (Qada)', 'Jeûne de rattrapage (Qada)', 'Ayuno de recuperación (Qada)'],
  'fast_pazartesi': ['Pazartesi orucu', 'Monday fast', 'صيام الاثنين', 'Montags-Fasten', 'Jeûne du lundi', 'Ayuno del lunes'],
  'fast_persembe': ['Perşembe orucu', 'Thursday fast', 'صيام الخميس', 'Donnerstags-Fasten', 'Jeûne du jeudi', 'Ayuno del jueves'],
  'fast_nafile': ['Nafile oruç', 'Voluntary fast', 'صيام تطوع', 'Freiwilliges Fasten', 'Jeûne surérogatoire', 'Ayuno voluntario'],
  'fast_ramazan': ['Ramazan orucu', 'Ramadan fast', 'صيام رمضان', 'Ramadan-Fasten', 'Jeûne du Ramadan', 'Ayuno de Ramadán'],
  'a_login_sub': ['Devam etmek için giriş yap', 'Sign in to continue', 'سجّل الدخول للمتابعة', 'Zum Fortfahren anmelden', 'Connectez-vous pour continuer', 'Inicia sesión para continuar'],
  'a_google': ['Google (Gmail) ile giriş yap', 'Sign in with Google (Gmail)', 'تسجيل الدخول عبر Google (Gmail)', 'Mit Google (Gmail) anmelden', 'Se connecter avec Google (Gmail)', 'Iniciar sesión con Google (Gmail)'],
  'a_privacy_login': ['Giriş yapınca adın ve e-posta adresin kaydedilir. Uygulamanın sahibi üye listesini görebilir. Verilerini istediğin zaman Ayarlar bölümündeki "Hesabımı sil" ile silebilirsin.', 'When you sign in, your name and email address are stored. The app owner can see the member list. You can delete your data at any time with "Delete my account" in Settings.', 'عند تسجيل الدخول يتم حفظ اسمك وبريدك الإلكتروني. يمكن لمالك التطبيق الاطلاع على قائمة الأعضاء. يمكنك حذف بياناتك في أي وقت عبر «حذف حسابي» في الإعدادات.', 'Bei der Anmeldung werden dein Name und deine E-Mail-Adresse gespeichert. Der App-Inhaber kann die Mitgliederliste sehen. Du kannst deine Daten jederzeit unter „Mein Konto löschen“ in den Einstellungen entfernen.', 'À la connexion, votre nom et votre adresse e-mail sont enregistrés. Le propriétaire de l\'application peut voir la liste des membres. Vous pouvez supprimer vos données à tout moment avec « Supprimer mon compte » dans les réglages.', 'Al iniciar sesión se guardan tu nombre y tu correo electrónico. El propietario de la aplicación puede ver la lista de miembros. Puedes borrar tus datos en cualquier momento con «Eliminar mi cuenta» en Ajustes.'],
  'a_login_cancel': ['Giriş iptal edildi', 'Sign-in cancelled', 'تم إلغاء تسجيل الدخول', 'Anmeldung abgebrochen', 'Connexion annulée', 'Inicio de sesión cancelado'],
  'a_login_err': ['Giriş yapılamadı ({c})', 'Could not sign in ({c})', 'تعذر تسجيل الدخول ({c})', 'Anmeldung fehlgeschlagen ({c})', 'Connexion impossible ({c})', 'No se pudo iniciar sesión ({c})'],
  'a_login_net': ['Giriş yapılamadı, internet bağlantını kontrol et', 'Could not sign in. Check your internet connection', 'تعذر تسجيل الدخول، تحقق من اتصال الإنترنت', 'Anmeldung fehlgeschlagen. Prüfe deine Internetverbindung', 'Connexion impossible. Vérifiez votre connexion Internet', 'No se pudo iniciar sesión. Revisa tu conexión a Internet'],
  'a_relogin': ['Güvenlik için çıkış yapıldı. Yeniden giriş yapıp tekrar dene.', 'You were signed out for security. Sign in again and retry.', 'تم تسجيل الخروج لأسباب أمنية. سجّل الدخول مجددًا وحاول من جديد.', 'Aus Sicherheitsgründen wurdest du abgemeldet. Melde dich erneut an und versuche es noch einmal.', 'Vous avez été déconnecté par sécurité. Reconnectez-vous et réessayez.', 'Se cerró la sesión por seguridad. Vuelve a iniciar sesión e inténtalo de nuevo.'],
  'a_del_err': ['Silinemedi ({c})', 'Could not delete ({c})', 'تعذر الحذف ({c})', 'Löschen fehlgeschlagen ({c})', 'Suppression impossible ({c})', 'No se pudo eliminar ({c})'],
  'a_del_net': ['Silinemedi, internet bağlantını kontrol et', 'Could not delete. Check your internet connection', 'تعذر الحذف، تحقق من اتصال الإنترنت', 'Löschen fehlgeschlagen. Prüfe deine Internetverbindung', 'Suppression impossible. Vérifiez votre connexion Internet', 'No se pudo eliminar. Revisa tu conexión a Internet'],
  'a_my': ['Hesabım', 'My account', 'حسابي', 'Mein Konto', 'Mon compte', 'Mi cuenta'],
  'a_logout': ['Çıkış yap', 'Sign out', 'تسجيل الخروج', 'Abmelden', 'Se déconnecter', 'Cerrar sesión'],
  'a_delete': ['Hesabımı sil', 'Delete my account', 'حذف حسابي', 'Mein Konto löschen', 'Supprimer mon compte', 'Eliminar mi cuenta'],
  'a_fb': ['Geri bildirim', 'Feedback', 'ملاحظات', 'Feedback', 'Commentaires', 'Comentarios'],
  'a_fb_d': ['Hata, öneri ya da istediğin bir özelliği bize yaz.', 'Tell us about a bug, a suggestion or a feature you want.', 'اكتب لنا عن خطأ أو اقتراح أو ميزة تريدها.', 'Schreib uns einen Fehler, einen Vorschlag oder einen Funktionswunsch.', 'Écrivez-nous un bug, une suggestion ou une fonctionnalité souhaitée.', 'Cuéntanos un error, una sugerencia o una función que quieras.'],
  'a_fb_send': ['Geri bildirim gönder', 'Send feedback', 'إرسال ملاحظات', 'Feedback senden', 'Envoyer un commentaire', 'Enviar comentarios'],
  'a_about': ['Hakkında', 'About', 'حول التطبيق', 'Über die App', 'À propos', 'Acerca de'],
  'a_about_d': ['Namaz vakitleri, imsakiye, alarm, oruç sayar ve ana ekran widget\'ları. Vakitler Diyanet hesabına göre alınır.', 'Prayer times, Ramadan timetable, alarms, fast counter and home screen widgets. Times follow the Diyanet (Turkey) method.', 'أوقات الصلاة وإمساكية رمضان والتنبيهات وعداد الصيام وودجات الشاشة الرئيسية. تُحسب الأوقات بطريقة رئاسة الشؤون الدينية التركية (ديانت).', 'Gebetszeiten, Ramadan-Kalender, Alarme, Fastenzähler und Startbildschirm-Widgets. Die Zeiten folgen der Diyanet-Methode (Türkei).', 'Horaires de prière, calendrier du Ramadan, alarmes, compteur de jeûne et widgets. Les horaires suivent la méthode de la Diyanet (Turquie).', 'Horarios de oración, calendario de Ramadán, alarmas, contador de ayuno y widgets de inicio. Los horarios siguen el método de la Diyanet (Turquía).'],
  'a_priv_about': ['Gizlilik: Giriş yaptığında adın ve e-posta adresin kaydedilir (Google sunucularında, ABD). Konumun hesabına kaydedilmez; yalnızca vakitleri almak için koordinatlar vakit servisine gönderilir. Oruç kayıtların telefonunda durur. İstediğin zaman "Hesabımı sil" ile verilerini sildirebilirsin.', 'Privacy: When you sign in, your name and email address are stored (on Google servers, USA). Your location is not saved to your account; only coordinates are sent to the prayer-time service to get the times. Your fasting records stay on your phone. You can have your data deleted at any time with "Delete my account".', 'الخصوصية: عند تسجيل الدخول يتم حفظ اسمك وبريدك الإلكتروني (على خوادم Google في الولايات المتحدة). لا يُحفظ موقعك في حسابك؛ تُرسل الإحداثيات فقط إلى خدمة أوقات الصلاة لجلب الأوقات. تبقى سجلات صيامك على هاتفك. يمكنك حذف بياناتك في أي وقت عبر «حذف حسابي».', 'Datenschutz: Bei der Anmeldung werden dein Name und deine E-Mail-Adresse gespeichert (auf Google-Servern, USA). Dein Standort wird nicht in deinem Konto gespeichert; nur die Koordinaten werden an den Gebetszeiten-Dienst gesendet, um die Zeiten abzurufen. Deine Fastenaufzeichnungen bleiben auf deinem Telefon. Du kannst deine Daten jederzeit über „Mein Konto löschen“ entfernen lassen.', 'Confidentialité : à la connexion, votre nom et votre adresse e-mail sont enregistrés (sur les serveurs de Google, États-Unis). Votre position n\'est pas enregistrée dans votre compte ; seules les coordonnées sont envoyées au service d\'horaires de prière pour obtenir les horaires. Vos jeûnes restent sur votre téléphone. Vous pouvez faire supprimer vos données à tout moment avec « Supprimer mon compte ».', 'Privacidad: al iniciar sesión se guardan tu nombre y tu correo (en servidores de Google, EE. UU.). Tu ubicación no se guarda en tu cuenta; solo se envían las coordenadas al servicio de horarios para obtenerlos. Tus registros de ayuno permanecen en tu teléfono. Puedes borrar tus datos en cualquier momento con «Eliminar mi cuenta».'],
  'a_contact': ['İletişim', 'Contact', 'تواصل', 'Kontakt', 'Contact', 'Contacto'],
  'a_del_q': ['Hesabın silinsin mi?', 'Delete your account?', 'هل تريد حذف حسابك؟', 'Konto löschen?', 'Supprimer votre compte ?', '¿Eliminar tu cuenta?'],
  'a_del_body': ['Üyelik kaydın silinir ve çıkış yapılır. Bu işlem geri alınamaz.', 'Your membership record is deleted and you are signed out. This cannot be undone.', 'سيتم حذف سجل عضويتك وتسجيل خروجك. لا يمكن التراجع عن هذا الإجراء.', 'Dein Mitgliedseintrag wird gelöscht und du wirst abgemeldet. Das kann nicht rückgängig gemacht werden.', 'Votre fiche de membre est supprimée et vous êtes déconnecté. Cette action est irréversible.', 'Se elimina tu registro de miembro y se cierra la sesión. Esta acción no se puede deshacer.'],
  'a_fb_thanks': ['Teşekkürler, geri bildirimin gönderildi', 'Thank you, your feedback was sent', 'شكرًا لك، تم إرسال ملاحظاتك', 'Danke, dein Feedback wurde gesendet', 'Merci, votre commentaire a été envoyé', 'Gracias, tus comentarios fueron enviados'],
  'a_fb_fail': ['Gönderilemedi, internet bağlantını kontrol et', 'Could not send. Check your internet connection', 'تعذر الإرسال، تحقق من اتصال الإنترنت', 'Senden fehlgeschlagen. Prüfe deine Internetverbindung', 'Envoi impossible. Vérifiez votre connexion Internet', 'No se pudo enviar. Revisa tu conexión a Internet'],
  'a_fb_hint': ['Düşüncelerini yaz...', 'Write your thoughts...', 'اكتب أفكارك...', 'Schreib deine Gedanken...', 'Écrivez vos remarques...', 'Escribe tus comentarios...'],
  'a_send': ['Gönder', 'Send', 'إرسال', 'Senden', 'Envoyer', 'Enviar'],
  'a_sending': ['Gönderiliyor...', 'Sending...', 'جارٍ الإرسال...', 'Wird gesendet...', 'Envoi...', 'Enviando...'],
  'open_app': ['Uygulamayı bir kez aç', 'Open the app once', 'افتح التطبيق مرة واحدة', 'App einmal öffnen', 'Ouvrez l\'application une fois', 'Abre la aplicación una vez'],
  'ram_over': ['Ramazan bitti', 'Ramadan has ended', 'انتهى رمضان', 'Ramadan ist vorbei', 'Le Ramadan est terminé', 'Ramadán ha terminado'],
  'to_ram': ['Ramazan\'a', 'Until Ramadan', 'حتى رمضان', 'Bis Ramadan', 'Avant le Ramadan', 'Para Ramadán'],
  'n_days_w': ['{n} gün', '{n} days', '{n} يوم', '{n} Tage', '{n} jours', '{n} días'],
  'first_fast': ['{d} {w} ilk oruç', 'First fast: {d} {w}', 'أول صيام: {d} {w}', 'Erster Fastentag: {d} {w}', 'Premier jeûne : {d} {w}', 'Primer ayuno: {d} {w}'],
  'fast_n': ['{n}. oruç · {c}', 'Fast {n} · {c}', 'الصيام {n} · {c}', 'Fastentag {n} · {c}', 'Jeûne {n} · {c}', 'Ayuno {n} · {c}'],
  'no_debt': ['Borç girilmedi', 'No debt entered', 'لم يتم إدخال أيام', 'Keine Schuld eingegeben', 'Aucune dette saisie', 'Sin deuda introducida'],
  'enter_app': ['Uygulamadan gir', 'Enter it in the app', 'أدخلها من التطبيق', 'In der App eingeben', 'Saisir dans l\'application', 'Introdúcela en la app'],
  'ft_kaza': ['Kaza', 'Make-up', 'قضاء', 'Nachholen', 'Rattrapage', 'Recuperación'],
  'done_short': ['{d} / {t} tutuldu', '{d} / {t} done', 'تم {d} / {t}', '{d} / {t} erledigt', '{d} / {t} effectués', '{d} / {t} hechos'],
  'pct_done': ['%{p} tamamlandı', '{p}% completed', 'اكتمل {p}%', '{p} % abgeschlossen', '{p} % terminé', '{p} % completado'],
  'last_fast': ['Son: {d} · {t}', 'Last: {d} · {t}', 'الأخير: {d} · {t}', 'Zuletzt: {d} · {t}', 'Dernier : {d} · {t}', 'Último: {d} · {t}'],
  'no_fast_rec': ['Henüz oruç kaydı yok', 'No fasts recorded yet', 'لا توجد سجلات صيام بعد', 'Noch keine Fastentage erfasst', 'Aucun jeûne enregistré', 'Aún no hay ayunos registrados'],
  'c_pzt': ['Pzt', 'Mon', 'إثن', 'Mo', 'lun', 'lun'],
  'c_per': ['Per', 'Thu', 'خمي', 'Do', 'jeu', 'jue'],
};

const _a = <String, List<String>>{
  'months': ['Ocak|Şubat|Mart|Nisan|Mayıs|Haziran|Temmuz|Ağustos|Eylül|Ekim|Kasım|Aralık', 'January|February|March|April|May|June|July|August|September|October|November|December', 'يناير|فبراير|مارس|أبريل|مايو|يونيو|يوليو|أغسطس|سبتمبر|أكتوبر|نوفمبر|ديسمبر', 'Januar|Februar|März|April|Mai|Juni|Juli|August|September|Oktober|November|Dezember', 'janvier|février|mars|avril|mai|juin|juillet|août|septembre|octobre|novembre|décembre', 'enero|febrero|marzo|abril|mayo|junio|julio|agosto|septiembre|octubre|noviembre|diciembre'],
  'mshort': ['Oca|Şub|Mar|Nis|May|Haz|Tem|Ağu|Eyl|Eki|Kas|Ara', 'Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec', 'يناير|فبراير|مارس|أبريل|مايو|يونيو|يوليو|أغسطس|سبتمبر|أكتوبر|نوفمبر|ديسمبر', 'Jan|Feb|Mär|Apr|Mai|Jun|Jul|Aug|Sep|Okt|Nov|Dez', 'janv.|févr.|mars|avr.|mai|juin|juil.|août|sept.|oct.|nov.|déc.', 'ene|feb|mar|abr|may|jun|jul|ago|sep|oct|nov|dic'],
  'hijri': ['Muharrem|Safer|Rebiülevvel|Rebiülahir|Cemaziyelevvel|Cemaziyelahir|Recep|Şaban|Ramazan|Şevval|Zilkade|Zilhicce', 'Muharram|Safar|Rabi\' al-awwal|Rabi\' al-thani|Jumada al-awwal|Jumada al-thani|Rajab|Sha\'ban|Ramadan|Shawwal|Dhu al-Qi\'dah|Dhu al-Hijjah', 'محرم|صفر|ربيع الأول|ربيع الآخر|جمادى الأولى|جمادى الآخرة|رجب|شعبان|رمضان|شوال|ذو القعدة|ذو الحجة', 'Muharram|Safar|Rabi al-awwal|Rabi ath-thani|Dschumada al-ula|Dschumada ath-thaniya|Radschab|Schaban|Ramadan|Schawwal|Dhu al-Qada|Dhu al-Hiddscha', 'Mouharram|Safar|Rabi al-awwal|Rabi ath-thani|Joumada al-oula|Joumada ath-thania|Rajab|Chaabane|Ramadan|Chawwal|Dhou al-qi\'da|Dhou al-hijja', 'Muharram|Safar|Rabi al-awal|Rabi al-zani|Yumada al-ula|Yumada al-zania|Rayab|Shabán|Ramadán|Shawwal|Dhu al-Qada|Dhu al-Hiyya'],
  'dow': ['Pzt|Sal|Çar|Per|Cum|Cmt|Paz', 'Mon|Tue|Wed|Thu|Fri|Sat|Sun', 'الإثنين|الثلاثاء|الأربعاء|الخميس|الجمعة|السبت|الأحد', 'Mo|Di|Mi|Do|Fr|Sa|So', 'lun|mar|mer|jeu|ven|sam|dim', 'lun|mar|mié|jue|vie|sáb|dom'],
};

const _w = <List<String>>[
  ['Rabbim, ilmimi artır. (Taha 114)', 'My Lord, increase me in knowledge. (Ta-Ha 114)', 'رب زدني علما (طه 114)', 'Mein Herr, mehre mein Wissen. (Ta-Ha 114)', 'Seigneur, accrois mon savoir. (Ta-Ha 114)', 'Señor mío, aumenta mi conocimiento. (Ta-Ha 114)'],
  ['Bizi doğru yola ilet. (Fatiha 6)', 'Guide us to the straight path. (Al-Fatiha 6)', 'اهدنا الصراط المستقيم (الفاتحة 6)', 'Führe uns auf den geraden Weg. (Al-Fatiha 6)', 'Guide-nous dans le droit chemin. (Al-Fatiha 6)', 'Guíanos por el camino recto. (Al-Fatiha 6)'],
  ['Din nasihattir. (Hadis, Müslim)', 'Religion is sincere advice. (Hadith, Muslim)', 'الدين النصيحة (حديث، مسلم)', 'Die Religion ist aufrichtiger Rat. (Hadith, Muslim)', 'La religion est le bon conseil. (Hadith, Muslim)', 'La religión es el buen consejo. (Hadiz, Muslim)'],
  ['Haya imandandır. (Hadis, Buhari)', 'Modesty is part of faith. (Hadith, Bukhari)', 'الحياء من الإيمان (حديث، البخاري)', 'Bescheidenheit gehört zum Glauben. (Hadith, Bukhari)', 'La pudeur fait partie de la foi. (Hadith, Boukhari)', 'El pudor es parte de la fe. (Hadiz, Bujari)'],
  ['Allah kimseye gücünün yettiğinden fazlasını yüklemez. (Bakara 286)', 'Allah does not burden a soul beyond its capacity. (Al-Baqarah 286)', 'لا يكلف الله نفسا إلا وسعها (البقرة 286)', 'Allah belastet keine Seele über ihr Vermögen. (Al-Baqara 286)', 'Allah n\'impose à personne au-delà de sa capacité. (Al-Baqara 286)', 'Allah no impone a nadie más de lo que puede soportar. (Al-Baqara 286)'],
  ['Şüphesiz zorlukla beraber bir kolaylık vardır. (İnşirah 6)', 'Indeed, with hardship comes ease. (Ash-Sharh 6)', 'إن مع العسر يسرا (الشرح 6)', 'Wahrlich, mit der Schwierigkeit kommt Erleichterung. (Asch-Scharh 6)', 'Certes, avec la difficulté vient la facilité. (Ach-Charh 6)', 'En verdad, con la dificultad viene el alivio. (Ash-Sharh 6)'],
  ['Allah sabredenlerle beraberdir. (Bakara 153)', 'Allah is with the patient. (Al-Baqarah 153)', 'إن الله مع الصابرين (البقرة 153)', 'Allah ist mit den Geduldigen. (Al-Baqara 153)', 'Allah est avec les patients. (Al-Baqara 153)', 'Allah está con los pacientes. (Al-Baqara 153)'],
  ['Kalpler ancak Allah\'ı anmakla huzur bulur. (Ra\'d 28)', 'Hearts find rest only in the remembrance of Allah. (Ar-Ra\'d 28)', 'ألا بذكر الله تطمئن القلوب (الرعد 28)', 'Nur im Gedenken Allahs finden die Herzen Ruhe. (Ar-Ra\'d 28)', 'C\'est par l\'évocation d\'Allah que les cœurs se tranquillisent. (Ar-Ra\'d 28)', 'Solo con el recuerdo de Allah se tranquilizan los corazones. (Ar-Ra\'d 28)'],
  ['Beni anın, ben de sizi anayım. (Bakara 152)', 'Remember Me, and I will remember you. (Al-Baqarah 152)', 'فاذكروني أذكركم (البقرة 152)', 'Gedenkt Meiner, so gedenke Ich eurer. (Al-Baqara 152)', 'Souvenez-vous de Moi, Je me souviendrai de vous. (Al-Baqara 152)', 'Recordadme y Yo os recordaré. (Al-Baqara 152)'],
  ['Rabbim, göğsümü genişlet, işimi kolaylaştır. (Taha 25-26)', 'My Lord, expand my chest and ease my task for me. (Ta-Ha 25-26)', 'رب اشرح لي صدري ويسر لي أمري (طه 25-26)', 'Mein Herr, weite mir meine Brust und erleichtere mir meine Aufgabe. (Ta-Ha 25-26)', 'Seigneur, ouvre-moi ma poitrine et facilite ma tâche. (Ta-Ha 25-26)', 'Señor mío, ensancha mi pecho y facilita mi tarea. (Ta-Ha 25-26)'],
  ['Allah\'a güvenene Allah yeter. (Talak 3)', 'Whoever relies on Allah, He is enough for them. (At-Talaq 3)', 'ومن يتوكل على الله فهو حسبه (الطلاق 3)', 'Wer auf Allah vertraut, dem genügt Er. (At-Talaq 3)', 'Quiconque place sa confiance en Allah, Il lui suffit. (At-Talaq 3)', 'A quien confía en Allah, Él le basta. (At-Talaq 3)'],
  ['Rabbim, beni namazı devamlı kılanlardan eyle. (İbrahim 40)', 'My Lord, make me one who establishes prayer. (Ibrahim 40)', 'رب اجعلني مقيم الصلاة (إبراهيم 40)', 'Mein Herr, mache mich zu einem, der das Gebet verrichtet. (Ibrahim 40)', 'Seigneur, fais de moi quelqu\'un qui accomplit la prière. (Ibrahim 40)', 'Señor mío, haz que yo sea de quienes establecen la oración. (Ibrahim 40)'],
  ['Rabbimiz, bize dünyada da ahirette de iyilik ver. (Bakara 201)', 'Our Lord, give us good in this world and good in the Hereafter. (Al-Baqarah 201)', 'ربنا آتنا في الدنيا حسنة وفي الآخرة حسنة (البقرة 201)', 'Unser Herr, gib uns Gutes im Diesseits und Gutes im Jenseits. (Al-Baqara 201)', 'Notre Seigneur, accorde-nous du bien ici-bas et du bien dans l\'au-delà. (Al-Baqara 201)', 'Señor nuestro, danos el bien en esta vida y el bien en la otra. (Al-Baqara 201)'],
  ['Rabbim, verdiğin nimete şükretmemi sağla. (Neml 19)', 'My Lord, enable me to be grateful for Your favor. (An-Naml 19)', 'رب أوزعني أن أشكر نعمتك (النمل 19)', 'Mein Herr, gib mir ein, Deiner Gnade dankbar zu sein. (An-Naml 19)', 'Seigneur, inspire-moi de remercier Ton bienfait. (An-Naml 19)', 'Señor mío, inspírame para agradecer Tu favor. (An-Naml 19)'],
  ['Ameller niyetlere göredir. (Hadis, Buhari)', 'Actions are judged by intentions. (Hadith, Bukhari)', 'إنما الأعمال بالنيات (حديث، البخاري)', 'Die Taten richten sich nach den Absichten. (Hadith, Bukhari)', 'Les actes valent selon les intentions. (Hadith, Boukhari)', 'Las acciones valen según las intenciones. (Hadiz, Bujari)'],
  ['Temizlik imanın yarısıdır. (Hadis, Müslim)', 'Cleanliness is half of faith. (Hadith, Muslim)', 'الطهور شطر الإيمان (حديث، مسلم)', 'Reinheit ist die Hälfte des Glaubens. (Hadith, Muslim)', 'La propreté est la moitié de la foi. (Hadith, Muslim)', 'La limpieza es la mitad de la fe. (Hadiz, Muslim)'],
  ['Güzel söz sadakadır. (Hadis, Buhari)', 'A good word is charity. (Hadith, Bukhari)', 'الكلمة الطيبة صدقة (حديث، البخاري)', 'Ein gutes Wort ist Almosen. (Hadith, Bukhari)', 'Une bonne parole est une aumône. (Hadith, Boukhari)', 'Una buena palabra es caridad. (Hadiz, Bujari)'],
  ['Tebessüm sadakadır. (Hadis, Tirmizi)', 'Your smile is charity. (Hadith, Tirmidhi)', 'تبسمك في وجه أخيك صدقة (حديث، الترمذي)', 'Dein Lächeln ist Almosen. (Hadith, Tirmidhi)', 'Ton sourire est une aumône. (Hadith, Tirmidhi)', 'Tu sonrisa es caridad. (Hadiz, Tirmidhi)'],
  ['Kolaylaştırın, zorlaştırmayın. (Hadis, Buhari)', 'Make things easy, do not make them hard. (Hadith, Bukhari)', 'يسروا ولا تعسروا (حديث، البخاري)', 'Erleichtert, erschwert nicht. (Hadith, Bukhari)', 'Facilitez, ne compliquez pas. (Hadith, Boukhari)', 'Faciliten las cosas, no las dificulten. (Hadiz, Bujari)'],
  ['Namaz, hayasızlıktan ve kötülükten alıkoyar. (Ankebut 45)', 'Prayer keeps one away from indecency and wrongdoing. (Al-Ankabut 45)', 'إن الصلاة تنهى عن الفحشاء والمنكر (العنكبوت 45)', 'Das Gebet hält von Schändlichem und Verwerflichem ab. (Al-Ankabut 45)', 'La prière préserve de la turpitude et du blâmable. (Al-Ankabout 45)', 'La oración aparta de la indecencia y de lo reprobable. (Al-Ankabut 45)'],
  ['Rabbimiz, unutursak ya da yanılırsak bizi sorumlu tutma. (Bakara 286)', 'Our Lord, do not hold us accountable if we forget or err. (Al-Baqarah 286)', 'ربنا لا تؤاخذنا إن نسينا أو أخطأنا (البقرة 286)', 'Unser Herr, zieh uns nicht zur Rechenschaft, wenn wir vergessen oder irren. (Al-Baqara 286)', 'Notre Seigneur, ne nous châtie pas si nous oublions ou nous trompons. (Al-Baqara 286)', 'Señor nuestro, no nos reproches si olvidamos o nos equivocamos. (Al-Baqara 286)'],
  ['Rabbimiz, bizi bağışla ve bize acı. (A\'râf 23)', 'Our Lord, forgive us and have mercy on us. (Al-A\'raf 23)', 'ربنا ظلمنا أنفسنا وإن لم تغفر لنا وترحمنا لنكونن من الخاسرين (الأعراف 23)', 'Unser Herr, vergib uns und erbarme Dich unser. (Al-A\'raf 23)', 'Notre Seigneur, pardonne-nous et fais-nous miséricorde. (Al-A\'raf 23)', 'Señor nuestro, perdónanos y ten misericordia de nosotros. (Al-A\'raf 23)'],
];
