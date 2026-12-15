package com.rasesh.kanso

import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.os.Build

/**
 * Long-press shortcuts on Kanso's launcher icon: Dump an idea, Write
 * today's journal and Stamp book. Each opens a Kanso route through the
 * same launch-route path that reminders use.
 */
object KansoShortcuts {
    const val CAPTURE_IDEA_ROUTE = "/capture/idea"
    const val TODAY_ROUTE = "/habits"
    private const val JOURNAL_ROUTE = "/journal"
    private const val STAMPS_ROUTE = "/journal/stamps"

    /** Intent that opens [route] in Kanso. */
    fun routeIntent(context: Context, route: String): Intent =
        Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_VIEW)
            .putExtra(KansoReminders.EXTRA_ROUTE, route)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)

    fun publish(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N_MR1) return
        val manager = context.getSystemService(ShortcutManager::class.java) ?: return
        val shortcuts = listOf(
            shortcut(context, "dump_idea", "Dump an idea", "Dump an idea",
                R.drawable.ic_shortcut_idea, CAPTURE_IDEA_ROUTE, 0),
            shortcut(context, "journal", "Journal", "Write today's journal",
                R.drawable.ic_shortcut_journal, JOURNAL_ROUTE, 1),
            shortcut(context, "stamp_book", "Stamp book", "Open the stamp book",
                R.drawable.ic_shortcut_stamps, STAMPS_ROUTE, 2),
        )
        try {
            manager.dynamicShortcuts = shortcuts
        } catch (_: Exception) {
            // Rate-limited or unsupported launcher: shortcuts are optional.
        }
    }

    private fun shortcut(
        context: Context,
        id: String,
        short: String,
        long: String,
        icon: Int,
        route: String,
        rank: Int,
    ): ShortcutInfo =
        ShortcutInfo.Builder(context, id)
            .setShortLabel(short)
            .setLongLabel(long)
            .setIcon(Icon.createWithResource(context, icon))
            .setIntent(routeIntent(context, route))
            .setRank(rank)
            .build()
}
