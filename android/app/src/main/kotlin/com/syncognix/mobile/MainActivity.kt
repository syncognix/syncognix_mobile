package com.syncognix.mobile

import io.flutter.embedding.android.FlutterFragmentActivity

import android.app.Activity
import android.content.Intent
import android.media.MediaPlayer
import android.speech.RecognizerIntent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

// FlutterFragmentActivity is required by local_auth (biometric login).
class MainActivity : FlutterFragmentActivity() {
    private var recognition: MethodChannel.Result? = null
    private var player: MediaPlayer? = null
    private var clip: File? = null
    private var playback: MethodChannel.Result? = null
    private fun stopVoice(failed: Boolean = false) {
        player?.release()
        player = null
        clip?.delete()
        clip = null
        val result = playback
        playback = null
        if (failed) result?.error("playback", "Playback unavailable", null)
        else result?.success(null)
    }
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "syncognix/voice").setMethodCallHandler { call, result ->
            stopVoice()
            when (call.method) {
                "listen" -> {
                    if (recognition != null) { result.error("busy", "Already listening", null); return@setMethodCallHandler }
                    recognition = result
                    val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                        putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                        putExtra(RecognizerIntent.EXTRA_PROMPT, "Talk to SyncPulse")
                    }
                    try { startActivityForResult(intent, 7831) }
                    catch (_: Exception) { recognition = null; result.error("unavailable", "Speech recognition unavailable", null) }
                }
                "speak" -> try {
                    val file = File.createTempFile("pulse", ".mp3", cacheDir)
                    clip = file
                    file.writeBytes(call.arguments as ByteArray)
                    val audio = MediaPlayer()
                    player = audio
                    audio.setDataSource(file.path)
                    audio.setOnPreparedListener { if (player === it) it.start() }
                    audio.setOnCompletionListener { if (player === it) stopVoice() }
                    audio.setOnErrorListener { p, _, _ -> if (player === p) stopVoice(failed = true); true }
                    audio.prepareAsync()
                    playback = result
                } catch (_: Exception) { stopVoice(); result.error("playback", "Playback unavailable", null) }
                "stop" -> result.success(null)
                else -> result.notImplemented()
            }
        }
    }
    @Deprecated("Platform speech recognition result")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != 7831) { super.onActivityResult(requestCode, resultCode, data); return }
        recognition?.success(if (resultCode == Activity.RESULT_OK) data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull() else null)
        recognition = null
    }
    override fun onStop() { stopVoice(); super.onStop() }
    override fun onDestroy() { stopVoice(); recognition = null; super.onDestroy() }
}
