package com.dartex.namazvakti

import android.content.Context
import org.json.JSONObject
import java.time.LocalDate
import java.time.ZoneId

/** Reads the JSON that the Flutter side writes (flutter.widget_json) and builds the texts both widgets show. */
object WidgetData {
    val MONTHS = arrayOf("Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık")
    val MONTHS_SHORT = arrayOf("Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara")
    val HIJRI = arrayOf(
        "Muharrem", "Safer", "Rebiülevvel", "Rebiülahir", "Cemaziyelevvel", "Cemaziyelahir",
        "Recep", "Şaban", "Ramazan", "Şevval", "Zilkade", "Zilhicce"
    )
    val DOW = arrayOf("Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz")

    val PNAMES = arrayOf("İmsak", "Güneş", "Öğle", "İkindi", "Akşam", "Yatsı")

    /** Text from the language block "L" that the Flutter side writes into the json; fallback is Turkish. */
    fun s(j: JSONObject?, key: String, fb: String): String {
        val v = try { j?.optJSONObject("L")?.optString(key, "") ?: "" } catch (e: Exception) { "" }
        return if (v.isEmpty()) fb else v
    }

    fun arr(j: JSONObject?, key: String, fb: Array<String>): Array<String> {
        return try {
            val a = j?.optJSONObject("L")?.optJSONArray(key) ?: return fb
            if (a.length() < fb.size) fb else Array(fb.size) { a.optString(it, fb[it]) }
        } catch (e: Exception) {
            fb
        }
    }

    fun fmt(t: String, vararg kv: Pair<String, Any>): String {
        var r = t
        for ((k, v) in kv) r = r.replace("{" + k + "}", v.toString())
        return r
    }

    fun load(ctx: Context): JSONObject? {
        return try {
            val raw = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                .getString("flutter.widget_json", null) ?: return null
            JSONObject(raw)
        } catch (e: Exception) {
            null
        }
    }

    fun zone(j: JSONObject): ZoneId = try {
        ZoneId.of(j.optString("zone", "Europe/Istanbul"))
    } catch (e: Exception) {
        ZoneId.of("Europe/Istanbul")
    }

    fun shortDate(j: JSONObject?, d: LocalDate): String = "${d.dayOfMonth} ${arr(j, "mshort", MONTHS_SHORT)[d.monthValue - 1]}"

    /** "21 Aralık · 12 Recep 1448" */
    fun dateLine(j: JSONObject, today: LocalDate): String {
        var s = "${today.dayOfMonth} ${arr(j, "months", MONTHS)[today.monthValue - 1]}"
        try {
            val h = j.optJSONObject("hij")?.optJSONArray(today.toString())
            if (h != null) s += " · ${h.getInt(0)} ${arr(j, "hijri", HIJRI)[h.getInt(1) - 1]} ${h.getInt(2)}"
        } catch (e: Exception) {
        }
        return s
    }

    /** Short ayet or hadis, a new one each day. */
    fun word(j: JSONObject, today: LocalDate): String {
        val w = j.optJSONArray("words") ?: return ""
        if (w.length() == 0) return ""
        val i = (today.toEpochDay() % w.length()).toInt()
        return w.optString(i, "")
    }

    /** First time later than now among the given prayer indexes: Triple(day key, index, epoch ms). */
    fun nextTime(j: JSONObject, now: Long, idxs: IntArray): Triple<String, Int, Long>? {
        val days = j.optJSONObject("days") ?: return null
        val keys = ArrayList<String>()
        val it = days.keys()
        while (it.hasNext()) keys.add(it.next())
        keys.sort()
        for (k in keys) {
            val arr = days.getJSONArray(k)
            for (i in idxs) {
                if (arr.getLong(i) > now) return Triple(k, i, arr.getLong(i))
            }
        }
        return null
    }

    /** Last prayer time that is already past: epoch ms, or 0. */
    fun prevTime(j: JSONObject, now: Long): Long {
        val days = j.optJSONObject("days") ?: return 0L
        var best = 0L
        val it = days.keys()
        while (it.hasNext()) {
            val arr = days.getJSONArray(it.next())
            for (i in 0 until 6) {
                val t = arr.getLong(i)
                if (t <= now && t > best) best = t
            }
        }
        return best
    }

    /** Height of the widget in dp (what the launcher gave it). */
    fun heightDp(mgr: android.appwidget.AppWidgetManager, id: Int): Int {
        val o = mgr.getAppWidgetOptions(id)
        val h = o.getInt(android.appwidget.AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0)
        return if (h <= 0) 220 else h
    }

    /** Number of the fast that is going on now (first one whose iftar is still ahead), 0-based; total if all done. */
    fun ramIndex(j: JSONObject, now: Long): Int {
        return try {
            val s = LocalDate.parse(j.optString("ramStart", ""))
            val e = LocalDate.parse(j.optString("ramEnd", ""))
            val days = j.getJSONObject("days")
            var d = s
            var n = 0
            while (!d.isAfter(e)) {
                val arr = days.optJSONArray(d.toString())
                if (arr != null && arr.getLong(4) > now) return n
                d = d.plusDays(1)
                n++
            }
            n
        } catch (ex: Exception) {
            0
        }
    }
}
