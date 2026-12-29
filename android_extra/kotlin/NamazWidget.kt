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
import android.os.Bundle
import android.os.SystemClock
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import java.time.Instant
import java.time.LocalDate
import java.time.format.DateTimeFormatter

class NamazWidget : AppWidgetProvider() {

    companion object {
        const val TICK = "com.dartex.namazvakti.TICK"
        private val NAMES = arrayOf("İmsak", "Güneş", "Öğle", "İkindi", "Akşam", "Yatsı")
        private val NAME_IDS = intArrayOf(R.id.n0, R.id.n1, R.id.n2, R.id.n3, R.id.n4, R.id.n5)
        private val TIME_IDS = intArrayOf(R.id.v0, R.id.v1, R.id.v2, R.id.v3, R.id.v4, R.id.v5)
        private val INK = Color.parseColor("#FFFFFF")
        private val SOFT = Color.parseColor("#9FC4B3")
        private val GOLD = Color.parseColor("#F4CD74")

        fun refreshAll(ctx: Context) {
            val mgr = AppWidgetManager.getInstance(ctx)
            val ids = mgr.getAppWidgetIds(ComponentName(ctx, NamazWidget::class.java))
            if (ids.isNotEmpty()) draw(ctx, mgr, ids)
        }

        private fun draw(ctx: Context, mgr: AppWidgetManager, ids: IntArray) {
            var nextAt = 0L
            val open = PendingIntent.getActivity(
                ctx, 0, ctx.packageManager.getLaunchIntentForPackage(ctx.packageName),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            for (id in ids) {
                val views = RemoteViews(ctx.packageName, R.layout.namaz_widget)
                views.setOnClickPendingIntent(R.id.root, open)
                val h = WidgetData.heightDp(mgr, id)
                val showBox = h >= 210
                val showWord = h >= 130
                val big = h >= 340
                views.setViewVisibility(R.id.box, if (showBox) View.VISIBLE else View.GONE)
                views.setViewVisibility(R.id.tvWord, if (showWord) View.VISIBLE else View.GONE)
                views.setTextViewTextSize(R.id.tvTime, TypedValue.COMPLEX_UNIT_SP, if (big) 44f else 36f)
                views.setTextViewTextSize(R.id.tvName, TypedValue.COMPLEX_UNIT_SP, if (big) 26f else 22f)
                views.setTextViewTextSize(R.id.tvWord, TypedValue.COMPLEX_UNIT_SP, if (big) 15f else 13f)
                for (i in 0 until 6) {
                    views.setTextViewTextSize(NAME_IDS[i], TypedValue.COMPLEX_UNIT_SP, if (big) 18f else 15f)
                    views.setTextViewTextSize(TIME_IDS[i], TypedValue.COMPLEX_UNIT_SP, if (big) 18f else 15f)
                }
                try {
                    val j = WidgetData.load(ctx) ?: throw Exception("no data")
                    val zone = WidgetData.zone(j)
                    val daysJson = j.getJSONObject("days")
                    val now = System.currentTimeMillis()
                    val next = WidgetData.nextTime(j, now, intArrayOf(0, 1, 2, 3, 4, 5)) ?: throw Exception("no next")
                    val nextDay = next.first
                    val nextIdx = next.second
                    nextAt = next.third

                    val today = LocalDate.now(zone)
                    val ramStart = j.optString("ramStart", "")
                    val ramEnd = j.optString("ramEnd", "")
                    var inRam = false
                    if (ramStart.isNotEmpty() && ramEnd.isNotEmpty()) {
                        val s = LocalDate.parse(ramStart)
                        val e = LocalDate.parse(ramEnd)
                        inRam = !today.isBefore(s) && !today.isAfter(e)
                    }
                    val pn = WidgetData.arr(j, "pnames", NAMES)
                    val nm = { i: Int -> if (inRam && i == 4) WidgetData.s(j, "iftar", "İftar") else pn[i] }
                    val fmt = DateTimeFormatter.ofPattern("HH:mm")
                    val hm = { ms: Long -> Instant.ofEpochMilli(ms).atZone(zone).format(fmt) }

                    views.setTextViewText(R.id.tvDate, WidgetData.dateLine(j, today))
                    views.setTextViewText(R.id.tvCity, j.optString("city", ""))
                    views.setTextViewText(R.id.tvName, nm(nextIdx))
                    views.setTextViewText(R.id.tvTime, hm(nextAt))
                    val base = SystemClock.elapsedRealtime() + (nextAt - now)
                    views.setChronometerCountDown(R.id.chrono, true)
                    views.setChronometer(R.id.chrono, base, null, true)
                    views.setViewVisibility(R.id.chrono, View.VISIBLE)
                    views.setTextViewText(R.id.tvLeft, " " + WidgetData.s(j, "left", "kaldı"))
                    views.setTextViewText(R.id.tvWord, WidgetData.word(j, today))
                    val prev = WidgetData.prevTime(j, now)
                    val p = if (prev > 0 && nextAt > prev) ((now - prev) * 1000L / (nextAt - prev)).toInt().coerceIn(0, 1000) else 0
                    views.setProgressBar(R.id.prog, 1000, p, false)
                    val arr = daysJson.getJSONArray(nextDay)
                    for (i in 0 until 6) {
                        views.setTextViewText(NAME_IDS[i], nm(i))
                        views.setTextViewText(TIME_IDS[i], hm(arr.getLong(i)))
                        val c = if (i == nextIdx) GOLD else if (arr.getLong(i) <= now) SOFT else INK
                        views.setTextColor(NAME_IDS[i], c)
                        views.setTextColor(TIME_IDS[i], c)
                    }
                } catch (e: Exception) {
                    val j0 = try { WidgetData.load(ctx) } catch (x: Exception) { null }
                    val pn0 = WidgetData.arr(j0, "pnames", NAMES)
                    nextAt = 0L
                    views.setTextViewText(R.id.tvDate, "")
                    views.setTextViewText(R.id.tvCity, "")
                    views.setTextViewText(R.id.tvName, WidgetData.s(j0, "namaz", "Namaz vakti"))
                    views.setTextViewText(R.id.tvTime, "--:--")
                    views.setChronometer(R.id.chrono, SystemClock.elapsedRealtime(), null, false)
                    views.setViewVisibility(R.id.chrono, View.GONE)
                    views.setTextViewText(R.id.tvLeft, WidgetData.s(j0, "open_app", "Uygulamayı bir kez aç"))
                    views.setTextViewText(R.id.tvWord, "")
                    views.setProgressBar(R.id.prog, 1000, 0, false)
                    for (i in 0 until 6) {
                        views.setTextViewText(NAME_IDS[i], pn0[i])
                        views.setTextViewText(TIME_IDS[i], "")
                    }
                }
                Weather.apply(ctx, mgr, id, views)
                mgr.updateAppWidget(id, views)
            }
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

    override fun onAppWidgetOptionsChanged(context: Context, mgr: AppWidgetManager, appWidgetId: Int, newOptions: Bundle) {
        draw(context, mgr, intArrayOf(appWidgetId))
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == TICK) refreshAll(context)
        Weather.maybeRefresh(context, goAsync())
    }
}
