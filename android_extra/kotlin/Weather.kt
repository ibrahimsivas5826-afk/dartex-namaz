package com.dartex.namazvakti

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.util.Locale
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.roundToInt
import kotlin.math.sin

/** Weather from Open-Meteo (free for apps without ads or subscriptions) and the moving sky behind the widgets. */
object Weather {
    private const val FRAMES = 8
    private val IDS = intArrayOf(R.id.f0, R.id.f1, R.id.f2, R.id.f3, R.id.f4, R.id.f5, R.id.f6, R.id.f7)
    private val busy = AtomicBoolean(false)

    private const val CLEAR = 0
    private const val CLOUD = 1
    private const val FOG = 2
    private const val RAIN = 3
    private const val SNOW = 4
    private const val STORM = 5

    private fun store(ctx: Context) = ctx.getSharedPreferences("dartex_weather", Context.MODE_PRIVATE)

    private fun coords(ctx: Context): Pair<String, String>? {
        val j = WidgetData.load(ctx) ?: return null
        val a = j.optDouble("lat", Double.NaN)
        val o = j.optDouble("lon", Double.NaN)
        if (a.isNaN() || o.isNaN()) return null
        return Pair(String.format(Locale.US, "%.2f", a), String.format(Locale.US, "%.2f", o))
    }

    /** Last answer for the current place, if it is not older than three hours. */
    private fun cached(ctx: Context): JSONObject? {
        val c = coords(ctx) ?: return null
        return try {
            val w = JSONObject(store(ctx).getString("w", null) ?: return null)
            val age = System.currentTimeMillis() - w.getLong("at")
            if (w.getString("key") == c.first + "," + c.second && age < 3 * 3600_000L) w else null
        } catch (e: Exception) {
            null
        }
    }

    /** Fetches in the background when the stored weather is older than half an hour, then redraws. */
    fun maybeRefresh(ctx: Context, pending: BroadcastReceiver.PendingResult?) {
        val app = ctx.applicationContext
        val c = coords(app)
        val now = System.currentTimeMillis()
        val w = cached(app)
        val fresh = w != null && now - w.optLong("at") < 30 * 60_000L
        val key = if (c == null) "" else c.first + "," + c.second
        val justTried = store(app).getString("tryKey", "") == key && now - store(app).getLong("try", 0L) < 5 * 60_000L
        if (c == null || fresh || justTried || !hasWidgets(app) || !busy.compareAndSet(false, true)) {
            pending?.finish()
            return
        }
        store(app).edit().putLong("try", now).putString("tryKey", key).apply()
        Thread {
            var h: HttpURLConnection? = null
            try {
                val u = "https://api.open-meteo.com/v1/forecast?latitude=" + c.first + "&longitude=" + c.second +
                    "&current=temperature_2m,weather_code,is_day"
                h = URL(u).openConnection() as HttpURLConnection
                h.connectTimeout = 4000
                h.readTimeout = 4000
                if (h.responseCode == 200) {
                    val cur = JSONObject(h.inputStream.bufferedReader().readText()).getJSONObject("current")
                    val out = JSONObject()
                        .put("key", key)
                        .put("at", System.currentTimeMillis())
                        .put("temp", cur.getDouble("temperature_2m"))
                        .put("code", cur.getInt("weather_code"))
                        .put("day", cur.getInt("is_day"))
                    store(app).edit().putString("w", out.toString()).apply()
                    NamazWidget.refreshAll(app)
                    ImsakiyeWidget.refreshAll(app)
                }
            } catch (e: Exception) {
            } finally {
                h?.disconnect()
                busy.set(false)
                pending?.finish()
            }
        }.start()
    }

    private fun hasWidgets(ctx: Context): Boolean {
        val mgr = AppWidgetManager.getInstance(ctx)
        return mgr.getAppWidgetIds(android.content.ComponentName(ctx, NamazWidget::class.java)).isNotEmpty() ||
            mgr.getAppWidgetIds(android.content.ComponentName(ctx, ImsakiyeWidget::class.java)).isNotEmpty()
    }

    private fun kind(code: Int): Int = when (code) {
        0, 1 -> CLEAR
        45, 48 -> FOG
        in 51..67, in 80..82 -> RAIN
        in 71..77, 85, 86 -> SNOW
        in 95..99 -> STORM
        else -> CLOUD
    }

    /** Puts the temperature line and the moving sky into a widget. */
    fun apply(ctx: Context, mgr: AppWidgetManager, id: Int, views: RemoteViews) {
        val w = cached(ctx)
        if (w == null) {
            views.setViewVisibility(R.id.tvWx, View.GONE)
            views.setViewVisibility(R.id.sky, View.GONE)
            return
        }
        val j = WidgetData.load(ctx)
        val day = w.optInt("day", 1) == 1
        val k = kind(w.optInt("code", 3))
        val icon = when (k) {
            CLEAR -> if (day) "\u2600\uFE0F" else "\uD83C\uDF19"
            CLOUD -> "\u2601\uFE0F"
            FOG -> "\uD83C\uDF2B\uFE0F"
            RAIN -> "\uD83C\uDF27\uFE0F"
            SNOW -> "\u2744\uFE0F"
            else -> "\u26C8\uFE0F"
        }
        val name = when (k) {
            CLEAR -> WidgetData.s(j, "wx_clear", "Açık")
            CLOUD -> WidgetData.s(j, "wx_cloud", "Bulutlu")
            FOG -> WidgetData.s(j, "wx_fog", "Sisli")
            RAIN -> WidgetData.s(j, "wx_rain", "Yağmurlu")
            SNOW -> WidgetData.s(j, "wx_snow", "Karlı")
            else -> WidgetData.s(j, "wx_storm", "Fırtınalı")
        }
        views.setTextViewText(R.id.tvWx, icon + " " + w.optDouble("temp", 0.0).roundToInt() + "° " + name)
        views.setViewVisibility(R.id.tvWx, View.VISIBLE)

        val o = mgr.getAppWidgetOptions(id)
        val wd = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0).let { if (it <= 0) 300 else it }
        val ht = WidgetData.heightDp(mgr, id)
        val bw = 220
        val bh = (bw * ht / wd).coerceIn(90, 360)
        for (f in 0 until FRAMES) views.setImageViewBitmap(IDS[f], frame(k, day, f, bw, bh, bw * 22f / wd))
        val speed = when (k) { RAIN, STORM -> 100; SNOW -> 260; CLEAR -> 220; else -> 420 }
        views.setInt(R.id.sky, "setFlipInterval", speed)
        views.setViewVisibility(R.id.sky, View.VISIBLE)
    }

    private fun frame(k: Int, day: Boolean, f: Int, w: Int, h: Int, corner: Float): Bitmap {
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        val clip = Path()
        clip.addRoundRect(RectF(0f, 0f, w.toFloat(), h.toFloat()), corner, corner, Path.Direction.CW)
        c.clipPath(clip)
        val p = Paint(Paint.ANTI_ALIAS_FLAG)
        val t = f / FRAMES.toFloat()
        val wave = sin(2 * PI * t).toFloat()
        when (k) {
            CLEAR -> if (day) sun(c, p, w, t) else night(c, p, w, h, t)
            CLOUD -> {
                cloud(c, p, w * 0.74f + wave * 7f, h * 0.20f, 22f, 60)
                cloud(c, p, w * 0.24f - wave * 6f, h * 0.55f, 17f, 40)
                cloud(c, p, w * 0.66f + wave * 5f, h * 0.84f, 19f, 34)
            }
            FOG -> {
                p.strokeCap = Paint.Cap.ROUND
                p.strokeWidth = 7f
                p.color = Color.argb(42, 255, 255, 255)
                var i = 0
                var y = 24f
                while (y < h) {
                    val dx = (if (i % 2 == 0) wave else -wave) * 14f
                    c.drawLine(20f + dx + (i % 3) * 10f, y, w - 30f + dx - (i % 2) * 24f, y, p)
                    y += 30f
                    i++
                }
            }
            RAIN -> rain(c, p, w, h, t)
            SNOW -> snow(c, p, w, h, t)
            else -> {
                cloud(c, p, w * 0.72f, h * 0.12f, 24f, 55)
                rain(c, p, w, h, t)
                if (f == 2 || f == 3) bolt(c, p, w * 0.70f, h * 0.16f, if (f == 2) 210 else 130)
            }
        }
        return bmp
    }

    private fun sun(c: Canvas, p: Paint, w: Int, t: Float) {
        val x = w * 0.60f
        val y = 30f
        p.color = Color.argb(34, 255, 205, 90)
        c.drawCircle(x, y, 30f + 3f * sin(2 * PI * t).toFloat(), p)
        p.color = Color.argb(105, 255, 205, 90)
        c.drawCircle(x, y, 14f, p)
        p.strokeWidth = 3f
        p.strokeCap = Paint.Cap.ROUND
        for (i in 0 until 8) {
            val a = 2 * PI * (i + t) / 8
            c.drawLine(x + 20f * cos(a).toFloat(), y + 20f * sin(a).toFloat(), x + 28f * cos(a).toFloat(), y + 28f * sin(a).toFloat(), p)
        }
    }

    private fun night(c: Canvas, p: Paint, w: Int, h: Int, t: Float) {
        val moon = Path()
        moon.addCircle(w * 0.60f, 28f, 14f, Path.Direction.CW)
        val cut = Path()
        cut.addCircle(w * 0.60f + 8f, 23f, 13f, Path.Direction.CW)
        moon.op(cut, Path.Op.DIFFERENCE)
        p.color = Color.argb(150, 255, 236, 180)
        c.drawPath(moon, p)
        for (i in 0 until 22) {
            val x = ((i * 73 + 11) % w).toFloat()
            val y = ((i * 47 + 7) % h).toFloat()
            val s = sin(2 * PI * (t + (i % 5) / 5.0)).toFloat()
            p.color = Color.argb((80 + 60 * s).toInt(), 255, 255, 255)
            c.drawCircle(x, y, 1.2f + 0.6f * s, p)
        }
    }

    private fun cloud(c: Canvas, p: Paint, x: Float, y: Float, r: Float, alpha: Int) {
        val path = Path()
        path.addCircle(x, y, r, Path.Direction.CW)
        val a = Path()
        a.addCircle(x - r, y + r * 0.35f, r * 0.7f, Path.Direction.CW)
        val b = Path()
        b.addCircle(x + r, y + r * 0.3f, r * 0.75f, Path.Direction.CW)
        val base = Path()
        base.addRect(x - r, y + r * 0.3f, x + r, y + r * 1.05f, Path.Direction.CW)
        for (part in arrayOf(a, b, base)) path.op(part, Path.Op.UNION)
        p.color = Color.argb(alpha, 255, 255, 255)
        c.drawPath(path, p)
    }

    /** Drops repeat every 80 px, so the eight frames join without a jump. */
    private fun rain(c: Canvas, p: Paint, w: Int, h: Int, t: Float) {
        p.strokeWidth = 1.8f
        p.strokeCap = Paint.Cap.ROUND
        p.color = Color.argb(115, 150, 205, 255)
        for (i in 0 until 18) {
            val x = ((i * 61 + 9) % w).toFloat()
            var y = (i * 37 % 80) + t * 80f - 80f
            while (y < h) {
                c.drawLine(x, y, x - 3f, y + 11f, p)
                y += 80f
            }
        }
    }

    private fun snow(c: Canvas, p: Paint, w: Int, h: Int, t: Float) {
        p.color = Color.argb(150, 255, 255, 255)
        for (i in 0 until 24) {
            val x = ((i * 53 + 13) % w) + 4f * sin(2 * PI * (t + i / 7.0)).toFloat()
            var y = (i * 29 % 64) + t * 64f - 64f
            while (y < h) {
                c.drawCircle(x, y, 1.4f + (i % 3) * 0.7f, p)
                y += 64f
            }
        }
    }

    private fun bolt(c: Canvas, p: Paint, x: Float, y: Float, alpha: Int) {
        val path = Path()
        path.moveTo(x, y)
        path.lineTo(x - 14f, y + 30f)
        path.lineTo(x - 3f, y + 30f)
        path.lineTo(x - 12f, y + 58f)
        path.lineTo(x + 12f, y + 20f)
        path.lineTo(x + 1f, y + 20f)
        path.lineTo(x + 9f, y)
        path.close()
        p.color = Color.argb(alpha, 255, 224, 110)
        c.drawPath(path, p)
    }
}
