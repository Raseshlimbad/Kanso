package com.rasesh.kanso

import android.Manifest
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var feel: KansoFeel? = null
    private var pendingPermission: MethodChannel.Result? = null
    private var launchRoute: String? = null

    companion object {
        private const val NOTIFY_REQUEST = 4207
        private const val ICON_CHANNEL = "com.rasesh.kanso/app_icon"
        private val ICON_ALIASES = mapOf(
            "default" to "com.rasesh.kanso.IconDefault",
            "obsidian_ink" to "com.rasesh.kanso.IconObsidianInk",
            "alabaster_paper" to "com.rasesh.kanso.IconAlabasterPaper",
            "matcha" to "com.rasesh.kanso.IconMatcha",
            "sky" to "com.rasesh.kanso.IconSky",
            "lavender" to "com.rasesh.kanso.IconLavender",
            "peach" to "com.rasesh.kanso.IconPeach",
            "rose" to "com.rasesh.kanso.IconRose",
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        takeRouteFrom(intent)
        val kansoFeel = KansoFeel(applicationContext)
        feel = kansoFeel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KansoFeel.CHANNEL)
            .setMethodCallHandler(kansoFeel)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KansoReminders.CHANNEL)
            .setMethodCallHandler { call, result -> onReminderCall(call.method, call.arguments, result) }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KansoWidget.CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "update") {
                    KansoWidget.update(
                        applicationContext,
                        call.argument<Int>("stamped") ?: 0,
                        call.argument<Int>("due") ?: 0,
                        call.argument<String>("seed") ?: "",
                    )
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        KansoShortcuts.publish(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ICON_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "setIcon") {
                    val iconKey = call.argument<String>("iconKey") ?: "default"
                    val targetClass = ICON_ALIASES[iconKey]
                    if (targetClass == null) {
                        result.error("INVALID_ICON", "Unknown icon key: $iconKey", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val pm = applicationContext.packageManager
                        // Enable target alias first so launcher never sees zero aliases
                        pm.setComponentEnabledSetting(
                            ComponentName(packageName, targetClass),
                            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                            PackageManager.DONT_KILL_APP,
                        )
                        for ((key, className) in ICON_ALIASES) {
                            if (key != iconKey) {
                                pm.setComponentEnabledSetting(
                                    ComponentName(packageName, className),
                                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                                    PackageManager.DONT_KILL_APP,
                                )
                            }
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("ICON_ERROR", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun onReminderCall(method: String, arguments: Any?, result: MethodChannel.Result) {
        when (method) {
            "sync" -> {
                val list = ((arguments as? Map<*, *>)?.get("reminders") as? List<*>).orEmpty()
                try {
                    val specs = list.mapNotNull { it as? Map<*, *> }
                        .map { KansoReminders.Spec.fromChannel(it) }
                    KansoReminders.sync(applicationContext, specs)
                    result.success(null)
                } catch (e: Exception) {
                    result.error("REMINDER_ERROR", e.message, null)
                }
            }
            "takeLaunchRoute" -> {
                result.success(launchRoute)
                launchRoute = null
            }
            "canNotify" -> result.success(KansoReminders.canNotify(applicationContext))
            "requestPermission" -> requestNotificationPermission(result)
            "openSettings" -> {
                openNotificationSettings()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        takeRouteFrom(intent)
    }

    /**
     * Remembers, once, the screen a tapped notification, shortcut or widget
     * asked for, or text shared from another app (opens Dump it here).
     */
    private fun takeRouteFrom(intent: Intent?) {
        if (intent == null) return
        if (intent.action == Intent.ACTION_SEND && intent.type == "text/plain") {
            val text = listOfNotNull(
                intent.getStringExtra(Intent.EXTRA_SUBJECT),
                intent.getStringExtra(Intent.EXTRA_TEXT),
            ).map { it.trim() }.filter { it.isNotEmpty() }.distinct().joinToString("\n")
            launchRoute = Uri.Builder()
                .path(KansoShortcuts.CAPTURE_IDEA_ROUTE)
                .appendQueryParameter("text", text.take(4000))
                .build()
                .toString()
            intent.action = Intent.ACTION_MAIN
            return
        }
        val route = intent.getStringExtra(KansoReminders.EXTRA_ROUTE) ?: return
        launchRoute = route
        intent.removeExtra(KansoReminders.EXTRA_ROUTE)
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(KansoReminders.canNotify(applicationContext))
            return
        }
        pendingPermission?.success(false)
        pendingPermission = result
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), NOTIFY_REQUEST)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIFY_REQUEST) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermission?.success(granted)
            pendingPermission = null
        }
    }

    private fun openNotificationSettings() {
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.parse("package:$packageName"))
        }
        startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }

    override fun onDestroy() {
        pendingPermission?.success(false)
        pendingPermission = null
        feel?.release()
        feel = null
        super.onDestroy()
    }
}
