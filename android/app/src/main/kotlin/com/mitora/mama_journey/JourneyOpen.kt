package com.mitora.mama_journey

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri

/** Local navigation only. No journal data, record IDs or health details. */
internal object JourneyOpen {
    const val ACTION = "com.mitora.mama_journey.OPEN_JOURNEY"
    private const val EXTRA = "journey_destination"
    private val allowed = setOf("checkIn", "week", "article", "album", "journal",
        "appointments", "questions", "preparation", "routines", "feeding", "sleep", "diaper", "kicks")
    fun valid(value: String?) = value?.takeIf { it in allowed }

    fun pending(c: Context, destination: String?, identity: String): PendingIntent {
        val target = valid(destination)
        val intent = Intent(c, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            action = ACTION
            // Distinct PendingIntents prevent a later notification replacing
            // the destination of an earlier one. No user data is in this URI.
            data = Uri.parse("mama://open/" + Uri.encode(identity))
            if (target != null) putExtra(EXTRA, target)
        }
        return PendingIntent.getActivity(c, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    fun consume(intent: Intent?): String? {
        if (intent?.action != ACTION) return null
        val value = valid(intent.getStringExtra(EXTRA))
        intent.removeExtra(EXTRA)
        intent.action = null
        intent.data = null
        return value
    }
}
