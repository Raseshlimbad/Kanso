package com.rasesh.kanso

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Shows a reminder when its alarm goes off and sets the next one. */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(KansoReminders.EXTRA_ID, -1)
        if (id >= 0) KansoReminders.fire(context, id)
    }
}

/** Sets the saved reminders again after a restart, update or clock change. */
class ReminderRestoreReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        KansoReminders.rescheduleAll(context)
    }
}
