package com.example.thekr_app

import android.content.Context
import android.media.MediaPlayer
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Plays an athan recording from `res/raw` so the user can listen to a voice
 * before choosing it. It is the same file the notification uses, so it is not
 * stored twice.
 *
 * Dart sends `play` (with `raw`, the file name without extension) and `stop`.
 * When a recording ends by itself, `completed` is sent back with its name.
 */
object AthanPreviewChannel {
    private const val NAME = "thekr/athan_preview"

    private var player: MediaPlayer? = null

    fun attach(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        val channel = MethodChannel(messenger, NAME)

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> {
                    val raw = call.argument<String>("raw")
                    val id = if (raw == null) 0 else app.resources.getIdentifier(raw, "raw", app.packageName)
                    if (raw == null || id == 0) {
                        result.error("missing_sound", "No sound named $raw", null)
                        return@setMethodCallHandler
                    }
                    release()
                    val next = MediaPlayer.create(app, id)
                    if (next == null) {
                        result.error("cannot_play", "The sound could not be opened", null)
                        return@setMethodCallHandler
                    }
                    next.setOnCompletionListener {
                        release()
                        channel.invokeMethod("completed", raw)
                    }
                    player = next
                    next.start()
                    result.success(null)
                }
                "stop" -> {
                    release()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun release() {
        player?.let {
            try {
                if (it.isPlaying) it.stop()
            } catch (_: IllegalStateException) {
            }
            it.release()
        }
        player = null
    }
}
