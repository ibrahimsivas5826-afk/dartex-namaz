package com.dartex.namazvakti

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.media.AudioAttributes
import android.os.Bundle
import android.os.VibrationEffect
import android.os.Vibrator
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.time.LocalDate

/** Dhikr counter. State is flutter.zikir_json, shared with lib/zikir.dart; the counting rules must stay the same in both. */
class ZikirWidget : AppWidgetProvider() {

    companion object {
        private const val TAP = "com.dartex.namazvakti.ZIKIR_TAP"
        private const val NEXT = "com.dartex.namazvakti.ZIKIR_NEXT"
        private const val RESET = "com.dartex.namazvakti.ZIKIR_RESET"
        private const val KEY = "flutter.zikir_json"

        private fun sp(ctx: Context) = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

        private fun load(ctx: Context): JSONObject? = try {
            sp(ctx).getString(KEY, null)?.let { JSONObject(it) }
        } catch (e: Exception) { null }

        private fun current(j: JSONObject?): JSONObject? {
            val a = j?.optJSONArray("items") ?: return null
            if (a.length() == 0) return null
            return a.optJSONObject(j.optInt("cur", 0).coerceIn(0, a.length() - 1))
        }

        fun refreshAll(ctx: Context) {
            val mgr = AppWidgetManager.getInstance(ctx)
            val ids = mgr.getAppWidgetIds(ComponentName(ctx, ZikirWidget::class.java))
            if (ids.isNotEmpty()) draw(ctx, mgr, ids)
        }

        @Suppress("DEPRECATION")
        fun buzz(ctx: Context, strong: Boolean) {
            try {
                val v = ctx.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator ?: return
                val e = if (strong) VibrationEffect.createWaveform(longArrayOf(0, 160, 90, 240), -1)
                else VibrationEffect.createOneShot(28, VibrationEffect.DEFAULT_AMPLITUDE)
                // a widget tap counts as background, where only this kind of usage may vibrate
                val a = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build()
                v.vibrate(e, a)
            } catch (e: Exception) {
            }
        }

        private fun ring(count: Int, goal: Int, small: String): Bitmap {
            val s = 360
            val bmp = Bitmap.createBitmap(s, s, Bitmap.Config.ARGB_8888)
            val c = Canvas(bmp)
            val w = 26f
            val rect = RectF(w / 2 + 4, w / 2 + 4, s - w / 2 - 4, s - w / 2 - 4)
            val p = Paint(Paint.ANTI_ALIAS_FLAG)
            p.color = Color.parseColor("#14FFFFFF")
            c.drawCircle(s / 2f, s / 2f, s / 2f - w - 4, p)
            p.style = Paint.Style.STROKE
            p.strokeWidth = w
            p.strokeCap = Paint.Cap.ROUND
            p.color = Color.parseColor("#24FFFFFF")
            c.drawArc(rect, 0f, 360f, false, p)
            val done = goal > 0 && count >= goal
            if (goal > 0 && count > 0) {
                p.color = Color.parseColor(if (done) "#FFC857" else "#34E0A1")
                c.drawArc(rect, -90f, 360f * minOf(1f, count.toFloat() / goal), false, p)
            }
            val t = Paint(Paint.ANTI_ALIAS_FLAG)
            t.textAlign = Paint.Align.CENTER
            t.typeface = Typeface.DEFAULT_BOLD
            t.color = Color.WHITE
            t.textSize = 140f
            val big = count.toString()
            val max = s - 2 * w - 60
            val tw = t.measureText(big)
            if (tw > max) t.textSize = 140f * max / tw
            c.drawText(big, s / 2f, s / 2f + 36f, t)
            t.typeface = Typeface.DEFAULT
            t.textSize = 38f
            t.color = Color.parseColor(if (done) "#FFC857" else "#A9C2CC")
            val m2 = s * 0.62f
            val w2 = t.measureText(small)
            if (w2 > m2) t.textSize = 38f * m2 / w2
            c.drawText(small, s / 2f, s / 2f + 92f, t)
            return bmp
        }

        private fun act(ctx: Context, action: String, code: Int): PendingIntent {
            val i = Intent(ctx, ZikirWidget::class.java).setAction(action).addFlags(Intent.FLAG_RECEIVER_FOREGROUND)
            return PendingIntent.getBroadcast(ctx, code, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        }

        private fun draw(ctx: Context, mgr: AppWidgetManager, ids: IntArray) {
            val open = PendingIntent.getActivity(
                ctx, 0, ctx.packageManager.getLaunchIntentForPackage(ctx.packageName),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val j = load(ctx)
            val it = current(j)
            for (id in ids) {
                val v = RemoteViews(ctx.packageName, R.layout.zikir_widget)
                v.setOnClickPendingIntent(R.id.tvTitle, open)
                v.setViewVisibility(R.id.zkBar, if (it != null && WidgetData.heightDp(mgr, id) >= 120) View.VISIBLE else View.GONE)
                if (it == null) {
                    v.setTextViewText(R.id.tvTitle, "Zikirmatik")
                    v.setImageViewBitmap(R.id.zkRing, ring(0, 0, "Uygulamayı aç"))
                    v.setOnClickPendingIntent(R.id.zkRing, open)
                } else {
                    val n = it.optInt("c", 0)
                    val goal = it.optInt("goal", 0)
                    val name = it.optString("name", "")
                    val small = when {
                        goal > 0 && n >= goal -> "✓ " + WidgetData.s(j, "zk_done", "Tamam")
                        goal > 0 -> "/ $goal"
                        else -> ""
                    }
                    val today = if (j!!.optString("day", "") == LocalDate.now().toString()) j.optInt("dayn", 0) else 0
                    v.setTextViewText(R.id.tvTitle, name)
                    v.setImageViewBitmap(R.id.zkRing, ring(n, goal, small))
                    v.setContentDescription(R.id.zkRing, "$name: $n $small. " + WidgetData.s(j, "zk_tap", "Saymak için dokun"))
                    v.setContentDescription(R.id.zkReset, WidgetData.s(j, "zk_reset", "Sıfırla"))
                    v.setContentDescription(R.id.zkNext, WidgetData.s(j, "zk_next", "Sonraki zikir"))
                    v.setTextViewText(R.id.zkToday, WidgetData.fmt(WidgetData.s(j, "zk_today", "Bugün: {n}"), "n" to today))
                    v.setOnClickPendingIntent(R.id.zkRing, act(ctx, TAP, 101))
                    v.setOnClickPendingIntent(R.id.zkNext, act(ctx, NEXT, 102))
                    v.setOnClickPendingIntent(R.id.zkReset, act(ctx, RESET, 103))
                }
                mgr.updateAppWidget(id, v)
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val a = intent.action
        if (a != TAP && a != NEXT && a != RESET) {
            super.onReceive(context, intent)
            return
        }
        val j = load(context)
        val it = current(j)
        if (j != null && it != null) {
            var strong = false
            when (a) {
                TAP -> {
                    val goal = it.optInt("goal", 0)
                    var n = it.optInt("c", 0)
                    if (goal > 0 && n >= goal) n = 0
                    n++
                    if (goal > 0 && n == goal) {
                        strong = true
                        it.put("r", it.optInt("r", 0) + 1)
                    }
                    it.put("c", n)
                    it.put("t", it.optInt("t", 0) + 1)
                    val today = LocalDate.now().toString()
                    j.put("dayn", if (j.optString("day", "") == today) j.optInt("dayn", 0) + 1 else 1)
                    j.put("day", today)
                }
                NEXT -> j.put("cur", (j.optInt("cur", 0) + 1) % j.getJSONArray("items").length())
                RESET -> {
                    it.put("c", 0)
                    it.put("r", 0)
                }
            }
            sp(context).edit().putString(KEY, j.toString()).apply()
            if (j.optBoolean("vib", true)) buzz(context, strong)
        }
        refreshAll(context)
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        draw(context, appWidgetManager, appWidgetIds)
    }

    override fun onAppWidgetOptionsChanged(context: Context, mgr: AppWidgetManager, appWidgetId: Int, newOptions: Bundle) {
        draw(context, mgr, intArrayOf(appWidgetId))
    }
}
