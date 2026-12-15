package com.rasesh.kanso

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale

/**
 * Kanso's offline reminders: one repeating alarm per reminder, scheduled
 * with AlarmManager's inexact "allow while idle" alarms (no exact-alarm
 * permission needed, so a reminder may arrive a few minutes late).
 *
 * Flutter sends the full list with [sync]; it is saved so the alarms can
 * be set again after a restart or an app update ([rescheduleAll]).
 */
object KansoReminders {
    const val CHANNEL = "com.rasesh.kanso/reminders"
    const val EXTRA_ID = "reminder_id"
    const val EXTRA_ROUTE = "kanso_route"
    private const val ACTION_FIRE = "com.rasesh.kanso.REMINDER"
    private const val NOTIFICATION_CHANNEL = "kanso_reminders"
    private const val PREFS = "kanso_reminders"
    private const val KEY_SPECS = "specs"

    data class Spec(
        val id: Int,
        val title: String,
        val body: String,
        val minute: Int,
        val weekdays: Set<Int>,
        val skipDate: String?,
        val route: String? = null,
    ) {
        fun toJson(): JSONObject = JSONObject()
            .put("id", id)
            .put("title", title)
            .put("body", body)
            .put("minute", minute)
            .put("weekdays", JSONArray(weekdays.toList()))
            .put("skipDate", skipDate ?: JSONObject.NULL)
            .put("route", route ?: JSONObject.NULL)

        companion object {
            fun fromJson(o: JSONObject): Spec {
                val days = o.optJSONArray("weekdays") ?: JSONArray()
                val set = mutableSetOf<Int>()
                for (i in 0 until days.length()) set.add(days.getInt(i))
                return Spec(
                    id = o.getInt("id"),
                    title = o.optString("title", "Kanso"),
                    body = o.optString("body", ""),
                    minute = o.getInt("minute"),
                    weekdays = set,
                    skipDate = if (o.isNull("skipDate")) null else o.optString("skipDate"),
                    route = if (o.isNull("route")) null else o.optString("route"),
                )
            }

            /** Reads one reminder sent over the method channel. */
            fun fromChannel(map: Map<*, *>): Spec {
                val days = (map["weekdays"] as? List<*>).orEmpty()
                    .mapNotNull { (it as? Number)?.toInt() }
                    .toSet()
                return Spec(
                    id = (map["id"] as Number).toInt(),
                    title = map["title"] as? String ?: "Kanso",
                    body = map["body"] as? String ?: "",
                    minute = (map["minute"] as Number).toInt(),
                    weekdays = days,
                    skipDate = map["skipDate"] as? String,
                    route = map["route"] as? String,
                )
            }
        }
    }

    /** Replaces every scheduled reminder with [specs]. */
    fun sync(context: Context, specs: List<Spec>) {
        val newIds = specs.map { it.id }.toSet()
        for (old in load(context)) {
            if (old.id !in newIds) cancel(context, old.id)
        }
        save(context, specs)
        val now = System.currentTimeMillis()
        for (spec in specs) schedule(context, spec, now)
    }

    /** Sets every saved alarm again (after a restart or an update). */
    fun rescheduleAll(context: Context) {
        val now = System.currentTimeMillis()
        for (spec in load(context)) schedule(context, spec, now)
    }

    /** Called when an alarm goes off: shows it and sets the next one. */
    fun fire(context: Context, id: Int) {
        val spec = load(context).firstOrNull { it.id == id } ?: return
        if (spec.skipDate != dateKey(Calendar.getInstance())) {
            show(context, spec)
        }
        // Start a minute later so the same alarm never repeats today.
        schedule(context, spec, System.currentTimeMillis() + 60_000L)
    }

    fun canNotify(context: Context): Boolean =
        notificationManager(context).areNotificationsEnabled()

    /** The next time [spec] should ring after [nowMillis], or null. */
    fun nextTrigger(spec: Spec, nowMillis: Long): Long? {
        if (spec.weekdays.isEmpty()) return null
        for (offset in 0..8) {
            val cal = Calendar.getInstance()
            cal.timeInMillis = nowMillis
            cal.add(Calendar.DAY_OF_YEAR, offset)
            cal.set(Calendar.HOUR_OF_DAY, spec.minute / 60)
            cal.set(Calendar.MINUTE, spec.minute % 60)
            cal.set(Calendar.SECOND, 0)
            cal.set(Calendar.MILLISECOND, 0)
            if (cal.timeInMillis <= nowMillis) continue
            if (isoWeekday(cal) !in spec.weekdays) continue
            if (spec.skipDate == dateKey(cal)) continue
            return cal.timeInMillis
        }
        return null
    }

    private fun schedule(context: Context, spec: Spec, fromMillis: Long) {
        val at = nextTrigger(spec, fromMillis)
        if (at == null) {
            cancel(context, spec.id)
            return
        }
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarmIntent(context, spec.id))
    }

    private fun cancel(context: Context, id: Int) {
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarms.cancel(alarmIntent(context, id))
        notificationManager(context).cancel(id)
    }

    private fun alarmIntent(context: Context, id: Int): PendingIntent {
        val intent = Intent(context, ReminderReceiver::class.java)
            .setAction(ACTION_FIRE)
            .setData(Uri.parse("kanso://reminder/$id"))
            .putExtra(EXTRA_ID, id)
        return PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun show(context: Context, spec: Spec) {
        val manager = notificationManager(context)
        if (!manager.areNotificationsEnabled()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    NOTIFICATION_CHANNEL,
                    "Reminders",
                    NotificationManager.IMPORTANCE_DEFAULT,
                ).apply { description = "Habit and Thinking time reminders" },
            )
        }
        val open = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        if (spec.route != null) open.putExtra(EXTRA_ROUTE, spec.route)
        val tap = PendingIntent.getActivity(
            context,
            spec.id,
            open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, NOTIFICATION_CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val notification = builder
            .setSmallIcon(R.drawable.ic_stat_kanso)
            .setColor(0xFFC23B22.toInt())
            .setContentTitle(spec.title)
            .setContentText(spec.body)
            .setStyle(Notification.BigTextStyle().bigText(spec.body))
            .setContentIntent(tap)
            .setAutoCancel(true)
            .setCategory(Notification.CATEGORY_REMINDER)
            .build()
        try {
            manager.notify(spec.id, notification)
        } catch (_: SecurityException) {
            // Notification permission was taken away.
        }
    }

    private fun save(context: Context, specs: List<Spec>) {
        val array = JSONArray()
        for (spec in specs) array.put(spec.toJson())
        prefs(context).edit().putString(KEY_SPECS, array.toString()).apply()
    }

    private fun load(context: Context): List<Spec> {
        val raw = prefs(context).getString(KEY_SPECS, null) ?: return emptyList()
        return try {
            val array = JSONArray(raw)
            (0 until array.length()).map { Spec.fromJson(array.getJSONObject(it)) }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun notificationManager(context: Context) =
        context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    /** 1 = Monday … 7 = Sunday, like Dart's DateTime.weekday. */
    private fun isoWeekday(cal: Calendar): Int =
        ((cal.get(Calendar.DAY_OF_WEEK) + 5) % 7) + 1

    private fun dateKey(cal: Calendar): String = String.format(
        Locale.US,
        "%04d-%02d-%02d",
        cal.get(Calendar.YEAR),
        cal.get(Calendar.MONTH) + 1,
        cal.get(Calendar.DAY_OF_MONTH),
    )
}
