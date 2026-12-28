#!/usr/bin/env python3
"""Patches the android/ folder that `flutter create` made: gradle, manifest, native widget, sounds, icon."""
import pathlib
import re
import shutil

root = pathlib.Path("android")
app = root / "app"
extra = pathlib.Path("android_extra")

# ---- gradle: minSdk 26 and desugaring (needed by flutter_local_notifications)
kts, groovy = app / "build.gradle.kts", app / "build.gradle"
if kts.exists():
    s = kts.read_text()
    s = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 26", s)
    if "isCoreLibraryDesugaringEnabled" not in s:
        s = s.replace("compileOptions {", "compileOptions {\n        isCoreLibraryDesugaringEnabled = true", 1)
    s += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n    implementation("androidx.core:core:1.13.1")\n}\n'
    kts.write_text(s)
else:
    s = groovy.read_text()
    s = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 26", s)
    if "coreLibraryDesugaringEnabled" not in s:
        s = s.replace("compileOptions {", "compileOptions {\n        coreLibraryDesugaringEnabled true", 1)
    s += "\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'\n    implementation 'androidx.core:core:1.13.1'\n}\n"
    groovy.write_text(s)

# ---- lint of library plugins crashes (Firebase); it is not needed for an APK
for name in ("build.gradle.kts", "build.gradle"):
    f = root / name
    if f.exists():
        t = f.read_text()
        if "lintVital" not in t:
            if name.endswith(".kts"):
                t += '\nsubprojects {\n    tasks.configureEach {\n        if (name.startsWith("lintVital") || name.startsWith("lintAnalyze")) { enabled = false }\n    }\n}\n'
            else:
                t += '\nsubprojects {\n    tasks.configureEach { task ->\n        if (task.name.startsWith("lintVital") || task.name.startsWith("lintAnalyze")) { task.enabled = false }\n    }\n}\n'
            f.write_text(t)

# ---- Firebase (only when google-services.json has been added to android_extra)
gs = extra / "google-services.json"
if gs.exists():
    shutil.copy(gs, app / "google-services.json")
    st = root / "settings.gradle.kts"
    if st.exists():
        t = st.read_text()
        if "com.google.gms.google-services" not in t:
            t = re.sub(r'(id\("dev\.flutter\.flutter-plugin-loader"\) version "[^"]+"\n)', r'\1    id("com.google.gms.google-services") version "4.4.2" apply false\n', t, count=1)
            st.write_text(t)
    if kts.exists():
        t = kts.read_text()
        if 'id("com.google.gms.google-services")' not in t:
            t = t.replace('id("com.android.application")', 'id("com.android.application")\n    id("com.google.gms.google-services")', 1)
            kts.write_text(t)
    print("firebase configured")

# ---- manifest
mf = app / "src/main/AndroidManifest.xml"
m = mf.read_text()
m = re.sub(r'android:label="[^"]*"', 'android:label="Dartex Namaz Vakti"', m, count=1)
perms = """    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
    <uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES"/>
    <uses-permission android:name="android.permission.UPDATE_PACKAGES_WITHOUT_USER_ACTION"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <queries><intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent></queries>
"""
m = m.replace("<application", perms + "    <application", 1)
receivers = """        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
        <receiver android:name=".NamazWidget" android:exported="true" android:label="Dartex Namaz Vakti">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE"/>
            </intent-filter>
            <meta-data android:name="android.appwidget.provider" android:resource="@xml/namaz_widget_info"/>
        </receiver>
        <receiver android:name=".ImsakiyeWidget" android:exported="true" android:label="Dartex İmsakiye">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE"/>
            </intent-filter>
            <meta-data android:name="android.appwidget.provider" android:resource="@xml/imsak_widget_info"/>
        </receiver>
        <receiver android:name=".OrucWidget" android:exported="true" android:label="Dartex Oruç Sayar">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE"/>
            </intent-filter>
            <meta-data android:name="android.appwidget.provider" android:resource="@xml/oruc_widget_info"/>
        </receiver>
        <receiver android:name=".ZikirWidget" android:exported="true" android:label="Dartex Zikirmatik">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE"/>
            </intent-filter>
            <meta-data android:name="android.appwidget.provider" android:resource="@xml/zikir_widget_info"/>
        </receiver>
        <receiver android:name=".UpdateReceiver" android:exported="false"/>
        <provider android:name="androidx.core.content.FileProvider" android:authorities="com.dartex.namazvakti.updates" android:exported="false" android:grantUriPermissions="true">
            <meta-data android:name="android.support.FILE_PROVIDER_PATHS" android:resource="@xml/update_paths"/>
        </provider>
        <service android:name=".ImsakiyeService" android:exported="false" android:permission="android.permission.BIND_REMOTEVIEWS"/>
"""
m = m.replace("</application>", receivers + "    </application>", 1)
mf.write_text(m)

# ---- native code, widget resources, sounds, icons
kdir = next(app.glob("src/main/kotlin/**/MainActivity.kt")).parent
for f in (extra / "kotlin").glob("*.kt"):
    shutil.copy(f, kdir / f.name)
res = app / "src/main/res"
for sub in ("layout", "xml", "drawable", "drawable-nodpi", "values", "values-en", "values-ar", "values-de", "values-fr", "values-es", "raw"):
    (res / sub).mkdir(parents=True, exist_ok=True)
    for f in (extra / "res" / sub).glob("*"):
        shutil.copy(f, res / sub / f.name)
for d in ("mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"):
    shutil.copy(f"assets/icon/mipmap-{d}/ic_launcher.png", res / f"mipmap-{d}/ic_launcher.png")
print("android patched; Kotlin folder:", kdir)
