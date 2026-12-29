package com.dartex.namazvakti

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.text.SpannableString
import android.text.style.StrikethroughSpan
import android.text.style.StyleSpan
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import java.time.Instant
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.time.temporal.ChronoUnit

class ImsakiyeWidget : AppWidgetProvider() {

    companion object {
        const val TICK = "com.dartex.namazvakti.IMSAK_TICK"

        fun refreshAll(ctx: Context) {
            val mgr = AppWidgetManager.getInstance(ctx)
            val ids = mgr.getAppWidgetIds(ComponentName(ctx, ImsakiyeWidget::class.java))
            if (ids.isNotEmpty()) draw(ctx, mgr, ids)
        }

        private fun draw(ctx: Context, mgr: AppWidgetManager, ids: IntArray) {
            var nextAt = 0L
            for (id in ids) {
                val views = RemoteViews(ctx.packageName, R.layout.imsak_widget)
                val open = PendingIntent.getActivity(
                    ctx, 0, ctx.packageManager.getLaunchIntentForPackage(ctx.packageName),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.head, open)
                val h = WidgetData.heightDp(mgr, id)
                views.setViewVisibility(R.id.box, if (h >= 190) View.VISIBLE else View.GONE)
                views.setViewVisibility(R.id.tvWord, if (h >= 130) View.VISIBLE else View.GONE)
                val big = h >= 340
                views.setTextViewTextSize(R.id.tvTime, TypedValue.COMPLEX_UNIT_SP, if (big) 44f else 36f)
                views.setTextViewTextSize(R.id.tvName, TypedValue.COMPLEX_UNIT_SP, if (big) 26f else 22f)
                val svc = Intent(ctx, ImsakiyeService::class.java)
                svc.putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
                svc.data = Uri.parse(svc.toUri(Intent.URI_INTENT_SCHEME))
                views.setRemoteAdapter(R.id.list, svc)
                val jh = try { WidgetData.load(ctx) } catch (x: Exception) { null }
                views.setTextViewText(R.id.hTitle, WidgetData.s(jh, "imsakiye", "İmsakiye"))
                views.setTextViewText(R.id.hImsak, WidgetData.arr(jh, "pnames", WidgetData.PNAMES)[0])
                views.setTextViewText(R.id.hIftar, WidgetData.s(jh, "iftar", "İftar"))

                try {
                    val j = WidgetData.load(ctx) ?: throw Exception("no data")
                    val zone = WidgetData.zone(j)
                    val now = System.currentTimeMillis()
                    val today = LocalDate.now(zone)
                    views.setTextViewText(R.id.tvDate, WidgetData.dateLine(j, today))
                    views.setTextViewText(R.id.tvCity, j.optString("city", ""))
                    views.setTextViewText(R.id.tvWord, WidgetData.word(j, today))
                    val ramStart = j.optString("ramStart", "")
                    val ramEnd = j.optString("ramEnd", "")
                    if (ramStart.isEmpty() || ramEnd.isEmpty()) throw Exception("no ramazan")
                    val s = LocalDate.parse(ramStart)
                    val e = LocalDate.parse(ramEnd)
                    var todayPos = 0
                    if (today.isBefore(s)) {
                        val n = ChronoUnit.DAYS.between(today, s)
                        views.setTextViewText(R.id.tvName, WidgetData.s(j, "to_ram", "Ramazan'a"))
                        views.setTextViewText(R.id.tvTime, WidgetData.fmt(WidgetData.s(j, "n_days", "{n} gün"), "n" to n))
                        views.setViewVisibility(R.id.chrono, View.GONE)
                        val dow = WidgetData.arr(j, "dow", WidgetData.DOW)[s.dayOfWeek.value - 1]
                        views.setTextViewText(R.id.tvLeft, WidgetData.fmt(WidgetData.s(j, "first_fast", "{d} {w} ilk oruç"), "d" to WidgetData.shortDate(j, s), "w" to dow))
                    } else {
                        val cur = WidgetData.ramIndex(j, now)
                        todayPos = (cur - 1).coerceAtLeast(0)
                        val total = (ChronoUnit.DAYS.between(s, e) + 1).toInt()
                        if (cur < total) views.setTextViewText(R.id.tvCity, WidgetData.fmt(WidgetData.s(j, "fast_n", "{n}. oruç · {c}"), "n" to (cur + 1), "c" to j.optString("city", "")))
                        val next = WidgetData.nextTime(j, now, intArrayOf(0, 4))
                        if (next == null || today.isAfter(e)) {
                            views.setTextViewText(R.id.tvName, WidgetData.s(j, "imsakiye", "İmsakiye"))
                            views.setTextViewText(R.id.tvTime, "--:--")
                            views.setViewVisibility(R.id.chrono, View.GONE)
                            views.setTextViewText(R.id.tvLeft, WidgetData.s(j, "ram_over", "Ramazan bitti"))
                        } else {
                            val fmt = DateTimeFormatter.ofPattern("HH:mm")
                            nextAt = next.third
                            views.setTextViewText(R.id.tvName, if (next.second == 4) WidgetData.s(j, "iftar", "İftar") else WidgetData.arr(j, "pnames", WidgetData.PNAMES)[0])
                            views.setTextViewText(R.id.tvTime, Instant.ofEpochMilli(nextAt).atZone(zone).format(fmt))
                            val base = SystemClock.elapsedRealtime() + (nextAt - now)
                            views.setChronometerCountDown(R.id.chrono, true)
                            views.setChronometer(R.id.chrono, base, null, true)
                            views.setViewVisibility(R.id.chrono, View.VISIBLE)
                            views.setTextViewText(R.id.tvLeft, " " + WidgetData.s(j, "left", "kaldı"))
                        }
                    }
                    views.setScrollPosition(R.id.list, todayPos)
                } catch (e: Exception) {
                    views.setTextViewText(R.id.tvDate, "")
                    views.setTextViewText(R.id.tvCity, "")
                    views.setTextViewText(R.id.tvName, WidgetData.s(jh, "imsakiye", "İmsakiye"))
                    views.setTextViewText(R.id.tvTime, "--:--")
                    views.setViewVisibility(R.id.chrono, View.GONE)
                    views.setTextViewText(R.id.tvLeft, WidgetData.s(jh, "open_app", "Uygulamayı bir kez aç"))
                    views.setTextViewText(R.id.tvWord, "")
                }
                Weather.apply(ctx, mgr, id, views)
                mgr.updateAppWidget(id, views)
            }
            mgr.notifyAppWidgetViewDataChanged(ids, R.id.list)
            if (nextAt > 0) scheduleTick(ctx, nextAt + 1000)
        }

        private fun scheduleTick(ctx: Context, at: Long) {
            val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pi = PendingIntent.getBroadcast(
                ctx, 8, Intent(ctx, ImsakiyeWidget::class.java).setAction(TICK),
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

/** Gives the scrolling list of all Ramazan days: "N - 8 Şub  imsak  iftar". */
class ImsakiyeService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory = Factory(applicationContext)

    private class Row(val label: String, val imsak: String, val iftar: String, val cur: Boolean, val done: Boolean)

    private class Factory(val ctx: Context) : RemoteViewsFactory {
        private var rows: List<Row> = emptyList()

        override fun onCreate() {}

        override fun onDataSetChanged() {
            val out = ArrayList<Row>()
            try {
                val j = WidgetData.load(ctx)
                if (j != null) {
                    val zone = WidgetData.zone(j)
                    val s = LocalDate.parse(j.optString("ramStart", ""))
                    val e = LocalDate.parse(j.optString("ramEnd", ""))
                    val days = j.getJSONObject("days")
                    val now = System.currentTimeMillis()
                    val curIdx = WidgetData.ramIndex(j, now)
                    val fmt = DateTimeFormatter.ofPattern("HH:mm")
                    var d = s
                    var n = 0
                    while (!d.isAfter(e)) {
                        val arr = days.optJSONArray(d.toString())
                        val im = if (arr != null) Instant.ofEpochMilli(arr.getLong(0)).atZone(zone).format(fmt) else "--:--"
                        val ift = if (arr != null) Instant.ofEpochMilli(arr.getLong(4)).atZone(zone).format(fmt) else "--:--"
                        val started = !LocalDate.now(zone).isBefore(s)
                        out.add(Row("${n + 1} - ${WidgetData.shortDate(j, d)}", im, ift, started && n == curIdx, n < curIdx))
                        d = d.plusDays(1)
                        n++
                    }
                }
            } catch (e: Exception) {
            }
            rows = out
        }

        override fun onDestroy() {}
        override fun getCount(): Int = rows.size

        private fun styled(text: String, strike: Boolean, bold: Boolean): CharSequence {
            val sp = SpannableString(text)
            if (strike) sp.setSpan(StrikethroughSpan(), 0, text.length, 0)
            if (bold) sp.setSpan(StyleSpan(android.graphics.Typeface.BOLD), 0, text.length, 0)
            return sp
        }

        override fun getViewAt(position: Int): RemoteViews {
            val v = RemoteViews(ctx.packageName, R.layout.imsak_row)
            val r = rows[position]
            v.setTextViewText(R.id.rNo, styled(r.label, r.done, r.cur))
            v.setTextViewText(R.id.rImsak, styled(r.imsak, r.done, r.cur))
            v.setTextViewText(R.id.rIftar, styled(r.iftar, r.done, r.cur))
            val c = if (r.cur) android.graphics.Color.parseColor("#F4CD74")
            else if (r.done) android.graphics.Color.parseColor("#8FA3C0")
            else android.graphics.Color.WHITE
            for (id in intArrayOf(R.id.rNo, R.id.rImsak, R.id.rIftar)) v.setTextColor(id, c)
            v.setInt(R.id.rowRoot, "setBackgroundResource", if (r.cur) R.drawable.row_today else 0)
            return v
        }

        override fun getLoadingView(): RemoteViews? = null
        override fun getViewTypeCount(): Int = 1
        override fun getItemId(position: Int): Long = position.toLong()
        override fun hasStableIds(): Boolean = true
    }
}
