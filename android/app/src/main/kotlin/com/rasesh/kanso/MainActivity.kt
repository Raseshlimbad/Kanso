package com.rasesh.kanso

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var feel: KansoFeel? = null

    companion object {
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
        val kansoFeel = KansoFeel(applicationContext)
        feel = kansoFeel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KansoFeel.CHANNEL)
            .setMethodCallHandler(kansoFeel)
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

    override fun onDestroy() {
        feel?.release()
        feel = null
        super.onDestroy()
    }
}
