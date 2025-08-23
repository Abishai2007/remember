package me.remem.app

import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.os.Bundle
import android.util.Log
import kotlinx.coroutines.*

class MainActivity: AudioServiceActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val CHANNEL = "me.remem.web"
    }
    
    private var deepLink: String? = null
    private var methodChannel: MethodChannel? = null
    private val mainScope = MainScope()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        try {
            methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            methodChannel?.setMethodCallHandler { call, result ->
                mainScope.launch {
                    try {
                        when (call.method) {
                            "initiallyLaunchedFromDeepLink" -> {
                                result.success(deepLink)
                                deepLink = null
                            }
                            else -> result.notImplemented()
                        }
                    } catch (e: Exception) {
                        Log.e(TAG, "Error handling method call: ${call.method}", e)
                        result.error("INTERNAL_ERROR", e.message, null)
                    }
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to configure Flutter engine", e)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent) {
        try {
            val action = intent.action
            val data = intent.data
            if (Intent.ACTION_VIEW == action && data != null) {
                var link = data.toString()
                
                // Convert old app:// scheme to new https:// scheme for compatibility
                if (link.startsWith("app://remem.me/")) {
                    val path = link.substring("app://remem.me/".length)
                    link = "https://web.remem.me/$path"
                    Log.i(TAG, "Converted app:// URL to https:// URL: $link")
                }
                
                deepLink = link
                Log.i(TAG, "Deep link received: $deepLink")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error handling intent", e)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        mainScope.cancel()
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
    }
}
