package com.mitora.mama_journey

import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.GregorianCalendar
import java.util.Locale
import java.util.TimeZone

/**
 * Pure, deterministic policy for the optional daily engagement alert.
 * The device's civil day is authoritative (no server or personal data).
 * A separate appointment or user-created routine is not subject to this cap.
 */
internal object DailyJourneyPolicy {
    private const val DAY_MS = 86_400_000L
    private const val MAX_DELAY = 60 * 60 * 1000L

    fun day(time: Long, zone: TimeZone = TimeZone.getDefault()): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).apply {
            timeZone = zone
        }.format(java.util.Date(time))

    fun rotationIndex(time: Long, count: Int, zone: TimeZone = TimeZone.getDefault()): Int {
        require(count > 0)
        val local = Calendar.getInstance(zone).apply { timeInMillis = time }
        val utc = GregorianCalendar(TimeZone.getTimeZone("UTC")).apply {
            clear()
            set(local.get(Calendar.YEAR), local.get(Calendar.MONTH), local.get(Calendar.DAY_OF_MONTH))
        }
        val ordinal = utc.timeInMillis / DAY_MS
        return (((ordinal % count) + count) % count).toInt()
    }

    fun shouldSend(
        due: Long, now: Long, foreground: Boolean,
        lastOpenedDay: String, lastDeliveredDay: String,
        zone: TimeZone = TimeZone.getDefault()
    ): Boolean {
        if (foreground || now < due || now - due > MAX_DELAY) return false
        val today = day(now, zone)
        return day(due, zone) == today && lastOpenedDay != today && lastDeliveredDay != today
    }
}
