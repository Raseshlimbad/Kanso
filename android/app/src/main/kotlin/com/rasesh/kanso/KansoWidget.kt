package com.rasesh.kanso

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.widget.RemoteViews

/**
 * Home-screen widget: today's rituals stamped, the seed of the day, and a
 * "Dump an idea" button. Flutter sends the numbers through the
 * `com.rasesh.kanso/widget` channel; they are kept in SharedPreferences so
 * the widget can redraw without the app running.
 */
class KansoWidget : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            manager.updateAppWidget(id, views(context))
        }
    }

    companion object {
        const val CHANNEL = "com.rasesh.kanso/widget"
        private const val PREFS = "kanso_widget"

        /** Saves the latest numbers and redraws every placed widget. */
        fun update(context: Context, stamped: Int, due: Int, seed: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putInt("stamped", stamped)
                .putInt("due", due)
                .putString("seed", seed)
                .apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, KansoWidget::class.java))
            if (ids.isEmpty()) return
            val views = views(context)
            for (id in ids) {
                manager.updateAppWidget(id, views)
            }
        }

        /** "4 / 6 rituals stamped", or a gentle line when none are due. */
        fun ritualsLine(stamped: Int, due: Int): String = when {
            due <= 0 -> "No rituals due today"
            stamped >= due -> "All $due rituals stamped"
            else -> "$stamped / $due rituals stamped"
        }

        fun seedLine(seed: String): String =
            if (seed.isBlank()) "Dump an idea anytime." else "Seed of the day: $seed"

        private fun views(context: Context): RemoteViews {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val stamped = prefs.getInt("stamped", 0)
            val due = prefs.getInt("due", 0)
            val seed = prefs.getString("seed", "") ?: ""
            val views = RemoteViews(context.packageName, R.layout.kanso_widget)
            views.setTextViewText(R.id.widget_rituals, ritualsLine(stamped, due))
            views.setTextViewText(R.id.widget_seed, seedLine(seed))
            views.setOnClickPendingIntent(
                R.id.widget_root,
                pending(context, 7301, KansoShortcuts.TODAY_ROUTE),
            )
            views.setOnClickPendingIntent(
                R.id.widget_dump,
                pending(context, 7302, KansoShortcuts.CAPTURE_IDEA_ROUTE),
            )
            return views
        }

        private fun pending(context: Context, code: Int, route: String): PendingIntent =
            PendingIntent.getActivity(
                context,
                code,
                KansoShortcuts.routeIntent(context, route),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
    }
}
