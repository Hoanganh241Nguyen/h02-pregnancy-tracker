package com.mitora.mama_journey

import android.app.Notification
import android.content.Context
import android.graphics.BitmapFactory
import android.graphics.Color

/** Shared icon treatment for every locally posted Mamá Journey notification. */
internal object NotificationBrand {
    fun apply(context: Context, builder: Notification.Builder): Notification.Builder {
        // The status bar uses the monochrome silhouette. The content icon
        // is the exact existing launcher artwork, not a generic system icon.
        builder.setSmallIcon(R.drawable.ic_stat_mama)
            .setColor(Color.rgb(121, 56, 187))
        BitmapFactory.decodeResource(context.resources, R.mipmap.ic_launcher)?.let {
            builder.setLargeIcon(it)
        }
        return builder
    }
}
