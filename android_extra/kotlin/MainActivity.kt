package com.dartex.namazvakti

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.ContentValues
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dartex/native")
        Updater.channel = ch
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "updAllowed" -> result.success(Updater.allowed(this))
                "updAsk" -> {
                    Updater.askPermission(this)
                    result.success(true)
                }
                "updStart" -> {
                    Updater.start(this, call.argument<String>("url")!!, call.argument<Int>("version") ?: 0, call.argument<Boolean>("screen") == true)
                    result.success(true)
                }
                "updRelease" -> {
                    Updater.release()
                    result.success(true)
                }
                "updateWidget" -> {
                    NamazWidget.refreshAll(this)
                    ImsakiyeWidget.refreshAll(this)
                    OrucWidget.refreshAll(this)
                    ZikirWidget.refreshAll(this)
                    Weather.maybeRefresh(this, null)
                    result.success(true)
                }
                "updateZikir" -> {
                    ZikirWidget.refreshAll(this)
                    result.success(true)
                }
                "zikirBuzz" -> {
                    ZikirWidget.buzz(this, call.argument<Boolean>("strong") == true)
                    result.success(true)
                }
                "pinWidget" -> {
                    val mgr = AppWidgetManager.getInstance(this)
                    if (mgr.isRequestPinAppWidgetSupported) {
                        val cls = when (call.argument<String>("type")) {
                            "imsak" -> ImsakiyeWidget::class.java
                            "oruc" -> OrucWidget::class.java
                            "zikir" -> ZikirWidget::class.java
                            else -> NamazWidget::class.java
                        }
                        mgr.requestPinAppWidget(ComponentName(this, cls), null, null)
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }
                "addSound" -> {
                    try {
                        val path = call.argument<String>("path")!!
                        val name = call.argument<String>("name")!!
                        result.success(addSound(path, name))
                    } catch (e: Exception) {
                        result.error("sound", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    // Copies the chosen sound into the phone's Notifications folder so the system can play it from a notification channel.
    private fun addSound(path: String, name: String): String {
        val lower = name.lowercase()
        val mime = when {
            lower.endsWith(".mp3") -> "audio/mpeg"
            lower.endsWith(".wav") -> "audio/x-wav"
            lower.endsWith(".ogg") -> "audio/ogg"
            lower.endsWith(".m4a") -> "audio/mp4"
            lower.endsWith(".aac") -> "audio/aac"
            else -> "audio/mpeg"
        }
        val values = ContentValues().apply {
            put(MediaStore.Audio.Media.DISPLAY_NAME, name)
            put(MediaStore.Audio.Media.MIME_TYPE, mime)
            put(MediaStore.Audio.Media.RELATIVE_PATH, "Notifications/DartexNamaz")
            put(MediaStore.Audio.Media.IS_NOTIFICATION, 1)
            put(MediaStore.Audio.Media.IS_ALARM, 1)
        }
        val uri = contentResolver.insert(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, values)
            ?: throw Exception("Ses kaydedilemedi")
        contentResolver.openOutputStream(uri)!!.use { out ->
            File(path).inputStream().use { it.copyTo(out) }
        }
        return uri.toString()
    }
}
