# Dartex Namaz Vakti

Namaz vakitleri, geri sayım, Ramazan imsakiyesi, alarm (vaktinde ya da X dakika önce), kendi ezan/davul sesini ekleme ve ana ekran widget'ı olan Android uygulaması (Flutter).

## APK indir

https://github.com/ibrahimsivas5826-afk/dartex-namaz/releases/latest/download/dartex-namaz.apk

Uygulamanın iç paket adı (com.dartex.namazvakti) güncellemelerin üstüne kurulabilmesi için bilerek değiştirilmeyecek.

## Derleme

1. Depoda Settings > Secrets and variables > Actions > New repository secret: adı `ANDROID_KEYSTORE_B64`, değeri verilen imza anahtarı yazısı.
2. Actions sekmesi > "APK derle" > Run workflow.
3. İş bitince Releases sayfasında "son-surum" altındaki `dartex-namaz.apk` dosyasını kur.

Vakitler: Aladhan (Diyanet yöntemi). Şehir arama: Open-Meteo.
