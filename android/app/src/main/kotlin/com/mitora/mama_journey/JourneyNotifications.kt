package com.mitora.mama_journey

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/**
 * Local recurring notifications; no network, exact-alarm permission or personal
 * medical content. Rules carry generic localized messages, IDs and calendar times.
 */
object JourneyNotifications {
    private const val PREFS = "mama_recurring_notifications"
    private const val RULES = "rules"
    private const val ACTION = "com.mitora.mama_journey.RECURRING"
    private const val DAILY_CHANNEL = "journey_daily"
    private const val ROUTINE_CHANNEL = "journey_routine"
    private const val WEEKLY_CHANNEL = "journey_weekly"
    private const val WATER_CHANNEL = "journey_water"
    private val KINDS = setOf("daily","routine","weekly","kick","water")
    private const val LAST_OPEN = "daily_last_open"
    private const val LAST_DELIVERY = "daily_last_delivery"
    @Volatile private var foreground = false

    /** Record only a local calendar day; do not send usage or health data anywhere. */
    @Synchronized fun appForeground(c: Context, active: Boolean) {
        if (active || foreground) {
            prefs(c).edit().putString(LAST_OPEN, DailyJourneyPolicy.day(System.currentTimeMillis())).apply()
        }
        foreground = active
        if (active) manager(c).cancel("journey:daily-journey", 2)
    }
    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    private fun manager(c: Context) = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    private fun alarm(c: Context) = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    fun allowed(c: Context): Boolean {
        if (Build.VERSION.SDK_INT >= 33 &&
            c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return false
        return Build.VERSION.SDK_INT < 24 || manager(c).areNotificationsEnabled()
    }
    private data class Rule(
        val id: String, val kind: String, val startDay: String,
        val minute: Int, val weekdays: Set<Int>, val skipDays: Set<String>, val message: String,
        val messages: List<String>, val destinations: List<String>,
        val destination: String? = null
    )
    private fun Rule.json() = JSONObject().apply {
        put("id",id); put("kind",kind); put("startDay",startDay)
        put("minute",minute); put("weekdays",JSONArray(weekdays.toList()))
        put("skipDays",JSONArray(skipDays.toList())); put("message",message)
        if (messages.isNotEmpty()) put("messages", JSONArray(messages))
        if (destinations.isNotEmpty()) put("destinations", JSONArray(destinations))
        if (destination != null) put("destination", destination)
    }
    private fun dateFormat() = SimpleDateFormat("yyyy-MM-dd", Locale.US).apply { isLenient = false }
    private fun validDay(value: String): Boolean {
        if (!Regex("\\d{4}-\\d{2}-\\d{2}").matches(value)) return false
        return try { dateFormat().parse(value) != null } catch (_:Exception) { false }
    }
    private fun parse(obj: JSONObject): Rule? {
        val id = obj.optString("id")
        val kind = obj.optString("kind")
        val start = obj.optString("startDay")
        val minute = obj.optInt("minute",-1)
        val message = obj.optString("message").take(300)
        val variants = obj.optJSONArray("messages")
        val messages = if (kind == "daily" && variants != null)
            (0 until minOf(variants.length(), 28)).map { variants.optString(it).take(300) }
                .takeIf { it.all { msg -> msg.isNotBlank() } } ?: emptyList()
            else emptyList()
        val routes = obj.optJSONArray("destinations")
        val destinations = if (routes != null && messages.isNotEmpty() &&
            routes.length() == messages.size) {
            val parsed = (0 until routes.length()).map { JourneyOpen.valid(routes.optString(it)) }
            if (parsed.all { it != null }) parsed.filterNotNull() else emptyList()
        } else emptyList()
        val days = obj.optJSONArray("weekdays") ?: return null
        val weekdays = (0 until days.length()).map { days.optInt(it) }.filter { it in 1..7 }.toSet()
        val skip = obj.optJSONArray("skipDays") ?: JSONArray()
        val skipDays = (0 until skip.length()).map { skip.optString(it) }.filter { validDay(it) }.toSet()
        if (id.isBlank() || id.length > 100 || kind !in KINDS ||
            !validDay(start) || minute !in 0..1439 || weekdays.isEmpty() || message.isBlank()) return null
        val single = if (kind == "daily" || kind == "routine") null
            else JourneyOpen.valid(obj.optString("destination"))
        return Rule(id,kind,start,minute,weekdays,skipDays,message,messages,destinations,single)
    }
    private fun load(c: Context): List<Rule> = try {
        val array = JSONArray(prefs(c).getString(RULES,"[]") ?: "[]")
        (0 until array.length()).mapNotNull { array.optJSONObject(it)?.let(::parse) }
    } catch (_:Exception) { emptyList() }

    private fun pending(c: Context, id: String, due: Long): PendingIntent {
        val intent = Intent(c, JourneyNotificationReceiver::class.java).apply {
            action = ACTION
            data = Uri.parse("mama://recurring/" + Uri.encode(id))
            putExtra("id",id)
            putExtra("due",due)
        }
        return PendingIntent.getBroadcast(c, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    private fun cancel(c: Context, id: String, clearNotification: Boolean = false) {
        alarm(c).cancel(pending(c,id,0L))
        prefs(c).edit().remove("next:$id").apply()
        if (clearNotification) manager(c).cancel("journey:$id", 2)
    }

    private fun nextOccurrence(rule: Rule, now: Long): Long? {
        val format = dateFormat()
        val day = Calendar.getInstance().apply {
            timeInMillis = now
            set(Calendar.HOUR_OF_DAY,0); set(Calendar.MINUTE,0)
            set(Calendar.SECOND,0); set(Calendar.MILLISECOND,0)
        }
        val start = try { format.parse(rule.startDay)?.time ?: return null } catch (_:Exception) { return null }
        if (start > day.timeInMillis) day.timeInMillis = start
        // Search several weeks; only completed dates on/after today are skipped.
        repeat(64) {
            val date = format.format(day.time)
            val weekday = (day.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1
            if (weekday in rule.weekdays && date !in rule.skipDays) {
                val candidate = (day.clone() as Calendar).apply {
                    set(Calendar.HOUR_OF_DAY,rule.minute / 60)
                    set(Calendar.MINUTE,rule.minute % 60)
                    set(Calendar.SECOND,0); set(Calendar.MILLISECOND,0)
                }.timeInMillis
                if (candidate > now) return candidate
            }
            day.add(Calendar.DAY_OF_YEAR,1)
        }
        return null
    }

    private fun schedule(c: Context, rule: Rule): Boolean {
        if (!allowed(c)) return true // retained rules can be restored when permission is granted
        val whenAt = nextOccurrence(rule,System.currentTimeMillis()) ?: return true
        return try {
            // Re-arm the same PendingIntent: no duplicates, including after force-stop.
            val pi = pending(c,rule.id,whenAt)
            if (Build.VERSION.SDK_INT >= 23) alarm(c).setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP,whenAt,pi)
            else alarm(c).set(AlarmManager.RTC_WAKEUP,whenAt,pi)
            prefs(c).edit().putLong("next:${rule.id}",whenAt).apply()
            true
        } catch (_:Exception) { false }
    }

    @Synchronized fun replace(c: Context, raw: List<*>): Boolean {
        return try {
            // MethodChannel maps become JSON objects; reject malformed entries.
            val next = raw.mapNotNull {
                val map = it as? Map<*,*> ?: return@mapNotNull null
                parse(JSONObject(map))
            }.distinctBy { it.id }
            if (next.size != raw.size) return false
            val old = load(c)
            val byId = next.associateBy { it.id }
            for (rule in old) {
                val replacement = byId[rule.id]
                if (replacement != rule) cancel(c,rule.id,replacement == null)
            }
            prefs(c).edit().putString(RULES,JSONArray(next.map { it.json() }).toString()).apply()
            var ok = true
            for (rule in next) if (!schedule(c,rule)) ok = false
            ok
        } catch (_:Exception) { false }
    }

    @Synchronized fun restore(c: Context) {
        for (rule in load(c)) {
            // Boot and clock changes invalidate the old native alarm timing.
            cancel(c,rule.id)
            schedule(c,rule)
        }
    }

    @Synchronized fun receive(c: Context, intent: Intent) {
        if (intent.action != ACTION) return
        val id = intent.getStringExtra("id") ?: return
        val due = intent.getLongExtra("due",-1)
        if (due <= 0 || prefs(c).getLong("next:$id",-1) != due) return
        val rule = load(c).firstOrNull { it.id == id } ?: return
        prefs(c).edit().remove("next:$id").apply()
        val now = System.currentTimeMillis()
        // Engagement prompts are optional; no catch-up, no duplicate on a
        // civil day, and no nudge if the user already opened Mamá.
        if (allowed(c)) {
            if (rule.kind == "daily") {
                val p = prefs(c)
                if (DailyJourneyPolicy.shouldSend(due, now, foreground,
                        p.getString(LAST_OPEN, "") ?: "",
                        p.getString(LAST_DELIVERY, "") ?: "")) {
                    if (post(c, rule, due)) {
                        p.edit().putString(LAST_DELIVERY, DailyJourneyPolicy.day(now)).apply()
                    }
                }
            } else if (now >= due && now - due <= 2 * 60 * 60 * 1000L) {
                // Previous reminder behavior is deliberately unchanged.
                post(c,rule,due)
            }
        }
        schedule(c,rule)
    }

    private fun post(c: Context, rule: Rule, due: Long): Boolean {
        val nm = manager(c)
        val channel = channelFor(rule.kind)
        if (!ensureChannel(nm, channel)) return false
        val index = if (rule.kind == "daily" && rule.messages.isNotEmpty())
            DailyJourneyPolicy.rotationIndex(due, rule.messages.size) else -1
        val message = rule.messages.getOrNull(index) ?: rule.message
        val destination = when (rule.kind) {
            "routine" -> "routines"
            "daily" -> rule.destinations.getOrNull(index)
            else -> rule.destination
        }
        val open = JourneyOpen.pending(c, destination, if (rule.kind == "daily") "daily-$due" else "routine-$due")
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(c,channel) else Notification.Builder(c)
        NotificationBrand.apply(c, builder)
            .setContentTitle("Mamá Journey").setContentText(message)
            .setStyle(Notification.BigTextStyle().bigText(message))
            .setContentIntent(open).setAutoCancel(true).setVisibility(Notification.VISIBILITY_PRIVATE)
        return try { nm.notify("journey:${rule.id}",2,builder.build()); true } catch (_:SecurityException) { false }
    }

    private fun channelFor(kind: String) = when (kind) {
        "daily" -> DAILY_CHANNEL
        "weekly" -> WEEKLY_CHANNEL
        "water" -> WATER_CHANNEL
        else -> ROUTINE_CHANNEL
    }

    /** Creates the channel (names are fixed English system labels). */
    private fun ensureChannel(nm: NotificationManager, channel: String): Boolean {
        if (Build.VERSION.SDK_INT < 26) return true
        val (name, importance) = when (channel) {
            DAILY_CHANNEL -> "Daily journey" to NotificationManager.IMPORTANCE_LOW
            WEEKLY_CHANNEL -> "Weekly updates" to NotificationManager.IMPORTANCE_LOW
            WATER_CHANNEL -> "Water reminders" to NotificationManager.IMPORTANCE_LOW
            else -> "Care reminders" to NotificationManager.IMPORTANCE_DEFAULT
        }
        nm.createNotificationChannel(NotificationChannel(channel, name, importance))
        return nm.getNotificationChannel(channel)?.importance != NotificationManager.IMPORTANCE_NONE
    }

    /** A one-off preview so the user can check sound and banner style. */
    fun test(c: Context, message: String): Boolean {
        if (!allowed(c) || message.isBlank()) return false
        val nm = manager(c)
        if (!ensureChannel(nm, ROUTINE_CHANNEL)) return false
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(c, ROUTINE_CHANNEL) else Notification.Builder(c)
        NotificationBrand.apply(c, builder)
            .setContentTitle("Mamá Journey").setContentText(message.take(300))
            .setStyle(Notification.BigTextStyle().bigText(message.take(300)))
            .setContentIntent(JourneyOpen.pending(c, null, "test-${System.currentTimeMillis()}"))
            .setAutoCancel(true).setVisibility(Notification.VISIBILITY_PRIVATE)
        return try { nm.notify("journey:test", 2, builder.build()); true } catch (_: SecurityException) { false }
    }
}
class JourneyNotificationReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        JourneyNotifications.receive(context,intent)
    }
}
