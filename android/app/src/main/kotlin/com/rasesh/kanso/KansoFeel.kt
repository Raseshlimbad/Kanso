package com.rasesh.kanso

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.FlutterInjector
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Kanso's sounds and vibrations, offline: short bundled .ogg files played
 * through a SoundPool (low delay) and Android's built-in haptic effects.
 */
class KansoFeel(private val context: Context) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL = "com.rasesh.kanso/feel"
        private const val VOLUME = 0.35f
    }

    private val soundPool: SoundPool = SoundPool.Builder()
        .setMaxStreams(3)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
        )
        .build()

    private val soundIds = mutableMapOf<String, Int>()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "load" -> {
                    val sounds = call.argument<Map<String, String>>("sounds") ?: emptyMap()
                    for ((name, asset) in sounds) {
                        if (!soundIds.containsKey(name)) {
                            soundIds[name] = soundPool.load(copyAsset(asset).path, 1)
                        }
                    }
                    result.success(null)
                }
                "play" -> {
                    val id = soundIds[call.argument<String>("name")]
                    if (id != null) soundPool.play(id, VOLUME, VOLUME, 1, 0, 1f)
                    result.success(null)
                }
                "vibrate" -> {
                    vibrate(call.argument<String>("kind") ?: "tick")
                    result.success(null)
                }
                "ringerMode" -> {
                    val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
                    result.success(
                        when (audio.ringerMode) {
                            AudioManager.RINGER_MODE_SILENT -> "silent"
                            AudioManager.RINGER_MODE_VIBRATE -> "vibrate"
                            else -> "normal"
                        }
                    )
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("FEEL_ERROR", e.message, null)
        }
    }

    /** Copies a Flutter asset to the cache once, so SoundPool can open it by path. */
    private fun copyAsset(asset: String): File {
        val out = File(context.cacheDir, "kanso_sound_" + asset.substringAfterLast('/'))
        if (!out.exists()) {
            val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
            context.assets.open(key).use { input ->
                out.outputStream().use { output -> input.copyTo(output) }
            }
        }
        return out
    }

    private fun vibrate(kind: String) {
        val vibrator: Vibrator =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                (context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager)
                    .defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                context.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }
        if (!vibrator.hasVibrator()) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val effect = when (kind) {
                "heavy" -> VibrationEffect.EFFECT_HEAVY_CLICK
                "click" -> VibrationEffect.EFFECT_CLICK
                else -> VibrationEffect.EFFECT_TICK
            }
            vibrator.vibrate(VibrationEffect.createPredefined(effect))
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val ms = if (kind == "heavy") 30L else 12L
            vibrator.vibrate(VibrationEffect.createOneShot(ms, VibrationEffect.DEFAULT_AMPLITUDE))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(if (kind == "heavy") 30L else 12L)
        }
    }

    fun release() = soundPool.release()
}
