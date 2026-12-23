package com.mitora.mama_journey

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews

/** User-added launcher shortcut. Deliberately does not read pregnancy dates,
 * names, photos, tracking mode or any other private data on the home screen. */
class JourneyWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) {
            val view = RemoteViews(context.packageName, R.layout.journey_widget)
            view.setOnClickPendingIntent(R.id.journey_widget_checkin,
                JourneyOpen.pending(context, "checkIn", "widget-$id-checkin"))
            view.setOnClickPendingIntent(R.id.journey_widget_journey,
                JourneyOpen.pending(context, "week", "widget-$id-journey"))
            view.setOnClickPendingIntent(R.id.journey_widget_brand,
                JourneyOpen.pending(context, null, "widget-$id-home"))
            manager.updateAppWidget(id, view)
        }
    }
}
