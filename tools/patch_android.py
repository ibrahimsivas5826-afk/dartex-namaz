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
    s += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
    kts.write_text(s)
else:
    s = groovy.read_text()
    s = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 26", s)
    if "coreLibraryDesugaringEnabled" not in s:
        s = s.replace("compileOptions {", "compileOptions {\n        coreLibraryDesugaringEnabled true", 1)
    s += "\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'\n}\n"
    groovy.write_text(s)

# ---- manifest
mf = app / "src/main/AndroidManifest.xml"
m = mf.read_text()
m = re.sub(r'android:label="[^"]*"', 'android:label="Dartex Namaz Vakti"', m, count=1)
perms = """    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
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
        <service android:name=".ImsakiyeService" android:exported="false" android:permission="android.permission.BIND_REMOTEVIEWS"/>
"""
m = m.replace("</application>", receivers + "    </application>", 1)
mf.write_text(m)

# ---- native code, widget resources, sounds, icons
kdir = next(app.glob("src/main/kotlin/**/MainActivity.kt")).parent
for f in (extra / "kotlin").glob("*.kt"):
    shutil.copy(f, kdir / f.name)
res = app / "src/main/res"
for sub in ("layout", "xml", "drawable", "drawable-nodpi", "values", "raw"):
    (res / sub).mkdir(parents=True, exist_ok=True)
    for f in (extra / "res" / sub).glob("*"):
        shutil.copy(f, res / sub / f.name)
for d in ("mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"):
    shutil.copy(f"assets/icon/mipmap-{d}/ic_launcher.png", res / f"mipmap-{d}/ic_launcher.png")
print("android patched; Kotlin folder:", kdir)
