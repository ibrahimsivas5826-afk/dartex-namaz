package com.dartex.namazvakti

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.os.SystemClock
import android.widget.RemoteViews
import org.json.JSONObject
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.time.temporal.ChronoUnit

class NamazWidget : AppWidgetProvider() {

    companion object {
        const val TICK = "com.dartex.namazvakti.TICK"
        private val NAMES = arrayOf("İmsak", "Güneş", "Öğle", "İkindi", "Akşam", "Yatsı")
        private val NAME_IDS = intArrayOf(R.id.n0, R.id.n1, R.id.n2, R.id.n3, R.id.n4, R.id.n5)
        private val TIME_IDS = intArrayOf(R.id.v0, R.id.v1, R.id.v2, R.id.v3, R.id.v4, R.id.v5)
        private val INK = Color.parseColor("#FFFFFF")
        private val SOFT = Color.parseColor("#C8DBE3")
        private val ACCENT = Color.parseColor("#FED48C")

        fun refreshAll(ctx: Context) {
            val mgr = AppWidgetManager.getInstance(ctx)
            val ids = mgr.getAppWidgetIds(ComponentName(ctx, NamazWidget::class.java))
            if (ids.isNotEmpty()) draw(ctx, mgr, ids)
        }

        private fun draw(ctx: Context, mgr: AppWidgetManager, ids: IntArray) {
            val views = RemoteViews(ctx.packageName, R.layout.namaz_widget)
            val open = PendingIntent.getActivity(
                ctx, 0, ctx.packageManager.getLaunchIntentForPackage(ctx.packageName),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.root, open)

            val raw = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                .getString("flutter.widget_json", null)
            var nextAt = 0L
            try {
                if (raw == null) throw Exception("no data")
                val j = JSONObject(raw)
                val zone = ZoneId.of(j.optString("zone", "Europe/Istanbul"))
                val daysJson = j.getJSONObject("days")
                val keys = ArrayList<String>()
                val it = daysJson.keys()
                while (it.hasNext()) keys.add(it.next())
                keys.sort()
                val now = System.currentTimeMillis()
                var nextDay = ""
                var nextIdx = -1
                loop@ for (k in keys) {
                    val arr = daysJson.getJSONArray(k)
                    for (i in 0 until 6) {
                        if (arr.getLong(i) > now) { nextDay = k; nextIdx = i; nextAt = arr.getLong(i); break@loop }
                    }
                }
                if (nextIdx < 0) throw Exception("no next")

                val today = LocalDate.now(zone)
                val ramStart = j.optString("ramStart", "")
                val ramEnd = j.optString("ramEnd", "")
                var inRam = false
                var ramText = ""
                if (ramStart.isNotEmpty() && ramEnd.isNotEmpty()) {
                    val s = LocalDate.parse(ramStart)
                    val e = LocalDate.parse(ramEnd)
                    if (today.isBefore(s)) ramText = "Ramazan'a " + ChronoUnit.DAYS.between(today, s) + " gün"
                    else if (!today.isAfter(e)) { inRam = true; ramText = "Ramazan " + (ChronoUnit.DAYS.between(s, today) + 1) + ". gün" }
                }
                val nm = { i: Int -> if (inRam && i == 4) "İftar" else NAMES[i] }
                val fmt = DateTimeFormatter.ofPattern("HH:mm")
                val hm = { ms: Long -> Instant.ofEpochMilli(ms).atZone(zone).format(fmt) }

                views.setTextViewText(R.id.tvCity, j.optString("city", ""))
                views.setTextViewText(R.id.tvRam, ramText)
                views.setTextViewText(R.id.tvName, nm(nextIdx))
                views.setTextViewText(R.id.tvTime, hm(nextAt))
                val base = SystemClock.elapsedRealtime() + (nextAt - now)
                views.setChronometerCountDown(R.id.chrono, true)
                views.setChronometer(R.id.chrono, base, null, true)
                views.setTextViewText(R.id.tvLeft, " kaldı")
                val arr = daysJson.getJSONArray(nextDay)
                for (i in 0 until 6) {
                    views.setTextViewText(NAME_IDS[i], nm(i))
                    views.setTextViewText(TIME_IDS[i], hm(arr.getLong(i)))
                    val c = if (i == nextIdx) ACCENT else if (arr.getLong(i) <= now) SOFT else INK
                    views.setTextColor(NAME_IDS[i], c)
                    views.setTextColor(TIME_IDS[i], c)
                }
            } catch (e: Exception) {
                nextAt = 0L
                views.setTextViewText(R.id.tvCity, "")
                views.setTextViewText(R.id.tvRam, "")
                views.setTextViewText(R.id.tvName, "Namaz vakti")
                views.setTextViewText(R.id.tvTime, "--:--")
                views.setChronometer(R.id.chrono, SystemClock.elapsedRealtime(), null, false)
                views.setTextViewText(R.id.tvLeft, "Uygulamayı bir kez aç")
                for (i in 0 until 6) {
                    views.setTextViewText(NAME_IDS[i], NAMES[i])
                    views.setTextViewText(TIME_IDS[i], "")
                }
            }
            for (id in ids) mgr.updateAppWidget(id, views)
            if (nextAt > 0) scheduleTick(ctx, nextAt + 1000)
        }

        private fun scheduleTick(ctx: Context, at: Long) {
            val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pi = PendingIntent.getBroadcast(
                ctx, 7, Intent(ctx, NamazWidget::class.java).setAction(TICK),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            if (Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()) {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            } else {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            }
        }
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        draw(context, appWidgetManager, appWidgetIds)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == TICK) refreshAll(context)
    }
}
