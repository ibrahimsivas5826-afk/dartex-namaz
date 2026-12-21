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

    fun shortDate(d: LocalDate): String = "${d.dayOfMonth} ${MONTHS_SHORT[d.monthValue - 1]}"

    /** "21 Aralık · 12 Recep 1448" */
    fun dateLine(j: JSONObject, today: LocalDate): String {
        var s = "${today.dayOfMonth} ${MONTHS[today.monthValue - 1]}"
        try {
            val h = j.optJSONObject("hij")?.optJSONArray(today.toString())
            if (h != null) s += " · ${h.getInt(0)} ${HIJRI[h.getInt(1) - 1]} ${h.getInt(2)}"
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
}
