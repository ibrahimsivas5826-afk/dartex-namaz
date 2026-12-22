package com.dartex.namazvakti

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.time.LocalDate

class OrucWidget : AppWidgetProvider() {

    companion object {
        fun refreshAll(ctx: Context) {
            val mgr = AppWidgetManager.getInstance(ctx)
            val ids = mgr.getAppWidgetIds(ComponentName(ctx, OrucWidget::class.java))
            if (ids.isNotEmpty()) draw(ctx, mgr, ids)
        }

        private fun load(ctx: Context): JSONObject? {
            val sp = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val s = sp.getString("flutter.fast_json", null) ?: return null
            return try { JSONObject(s) } catch (e: Exception) { null }
        }

        private fun ring(ratio: Float, big: String, small: String): Bitmap {
            val s = 240
            val bmp = Bitmap.createBitmap(s, s, Bitmap.Config.ARGB_8888)
            val c = Canvas(bmp)
            val w = 22f
            val rect = RectF(w / 2 + 4, w / 2 + 4, s - w / 2 - 4, s - w / 2 - 4)
            val p = Paint(Paint.ANTI_ALIAS_FLAG)
            p.style = Paint.Style.STROKE
            p.strokeWidth = w
            p.strokeCap = Paint.Cap.ROUND
            p.color = Color.parseColor("#24FFFFFF")
            c.drawArc(rect, 0f, 360f, false, p)
            if (ratio > 0f) {
                p.color = Color.parseColor("#34E0A1")
                c.drawArc(rect, -90f, 360f * ratio, false, p)
            }
            val t = Paint(Paint.ANTI_ALIAS_FLAG)
            t.textAlign = Paint.Align.CENTER
            t.typeface = Typeface.DEFAULT_BOLD
            t.color = Color.WHITE
            t.textSize = 78f
            c.drawText(big, s / 2f, s / 2f + 22f, t)
            t.textSize = 28f
            t.typeface = Typeface.DEFAULT
            t.color = Color.parseColor("#A9C2CC")
            c.drawText(small, s / 2f, s / 2f + 62f, t)
            return bmp
        }

        private fun typeName(j: JSONObject, t: String): String = when (t) {
            "kaza" -> WidgetData.s(j, "ft_kaza", "Kaza")
            "pazartesi" -> WidgetData.s(j, "t_pazartesi", "Pazartesi")
            "persembe" -> WidgetData.s(j, "t_persembe", "Perşembe")
            "ramazan" -> WidgetData.s(j, "t_ramazan", "Ramazan")
            else -> WidgetData.s(j, "t_nafile", "Nafile")
        }

        private fun dayLabel(j: JSONObject, d: String): String {
            return try {
                val ld = LocalDate.parse(d)
                val today = LocalDate.now()
                when (ld) {
                    today -> WidgetData.s(j, "today", "Bugün")
                    today.minusDays(1) -> WidgetData.s(j, "yesterday", "Dün")
                    else -> WidgetData.shortDate(j, ld)
                }
            } catch (e: Exception) { d }
        }

        private fun draw(ctx: Context, mgr: AppWidgetManager, ids: IntArray) {
            val open = PendingIntent.getActivity(
                ctx, 0, ctx.packageManager.getLaunchIntentForPackage(ctx.packageName),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val j = load(ctx) ?: JSONObject()
            val total = j.optInt("total", 0)
            val done = j.optInt("kaza", 0)
            val left = j.optInt("left", 0)
            val ratio = if (total <= 0) 0f else minOf(1f, done.toFloat() / total)
            for (id in ids) {
                val v = RemoteViews(ctx.packageName, R.layout.oruc_widget)
                v.setOnClickPendingIntent(R.id.root, open)
                val h = WidgetData.heightDp(mgr, id)
                v.setTextViewText(R.id.tvTitle, WidgetData.s(j, "kaza_title", "Kaza orucu"))
                v.setTextViewText(R.id.lPzt, WidgetData.s(j, "c_pzt", "Pzt"))
                v.setTextViewText(R.id.lPer, WidgetData.s(j, "c_per", "Per"))
                v.setTextViewText(R.id.lNaf, WidgetData.s(j, "c_naf", "Nafile"))
                v.setTextViewText(R.id.lRam, WidgetData.s(j, "c_ram", "Ramazan"))
                v.setViewVisibility(R.id.chips, if (h >= 112) View.VISIBLE else View.GONE)
                v.setViewVisibility(R.id.tvLast, if (h >= 150) View.VISIBLE else View.GONE)
                if (total <= 0) {
                    v.setImageViewBitmap(R.id.ring, ring(0f, "–", WidgetData.s(j, "ft_kaza", "Kaza").lowercase()))
                    v.setTextViewText(R.id.tvBig, WidgetData.s(j, "no_debt", "Borç girilmedi"))
                    v.setTextViewText(R.id.tvSub, WidgetData.s(j, "enter_app", "Uygulamadan gir"))
                } else {
                    v.setImageViewBitmap(R.id.ring, ring(ratio, left.toString(), WidgetData.s(j, "days_left", "gün kaldı")))
                    v.setTextViewText(R.id.tvBig, WidgetData.fmt(WidgetData.s(j, "done_short", "{d} / {t} tutuldu"), "d" to done, "t" to total))
                    v.setTextViewText(R.id.tvSub, WidgetData.fmt(WidgetData.s(j, "pct_done", "%{p} tamamlandı"), "p" to Math.round(ratio * 100)))
                }
                v.setTextViewText(R.id.cPzt, j.optInt("pzt", 0).toString())
                v.setTextViewText(R.id.cPer, j.optInt("per", 0).toString())
                v.setTextViewText(R.id.cNaf, j.optInt("naf", 0).toString())
                v.setTextViewText(R.id.cRam, j.optInt("ram", 0).toString())
                val last = j.optJSONArray("last")
                if (last != null && last.length() > 0) {
                    val e = last.getJSONObject(0)
                    v.setTextViewText(R.id.tvLast, WidgetData.fmt(WidgetData.s(j, "last_fast", "Son: {d} · {t}"), "d" to dayLabel(j, e.optString("d")), "t" to typeName(j, e.optString("t"))))
                } else {
                    v.setTextViewText(R.id.tvLast, WidgetData.s(j, "no_fast_rec", "Henüz oruç kaydı yok"))
                }
                mgr.updateAppWidget(id, v)
            }
        }
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        draw(context, appWidgetManager, appWidgetIds)
    }

    override fun onAppWidgetOptionsChanged(context: Context, mgr: AppWidgetManager, appWidgetId: Int, newOptions: Bundle) {
        draw(context, mgr, intArrayOf(appWidgetId))
    }
}
