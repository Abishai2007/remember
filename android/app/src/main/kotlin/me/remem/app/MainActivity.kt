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
        
        @Volatile
        private var isEngineAttached = false
    }
    
    private var deepLink: String? = null
    private var methodChannel: MethodChannel? = null
    private val mainScope = MainScope()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Check if launched from history (not a fresh intent)
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) {
            Log.w(TAG, "Activity launched from history, finishing to prevent duplicate")
            finish()
            return
        }
        
        handleIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // Guard against multiple attachments
        if (isEngineAttached) {
            Log.w(TAG, "FlutterEngine already attached, skipping configuration")
            return
        }
        
        super.configureFlutterEngine(flutterEngine)
        isEngineAttached = true
        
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
        setIntent(intent) // Update the activity's intent
        
        // Only handle valid share intents or view intents
        if (intent.action == Intent.ACTION_SEND || intent.action == Intent.ACTION_VIEW) {
            handleIntent(intent)
        } else {
            Log.d(TAG, "Ignoring intent with action: ${intent.action}")
        }
    }

    private fun handleIntent(intent: Intent) {
        try {
            Log.d(TAG, "Handling intent: action=${intent.action}, data=${intent.data}, type=${intent.type}")
            
            val action = intent.action
            val data = intent.data
            
            // Handle ACTION_VIEW (deep links)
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
            // Handle ACTION_SEND (shared text)
            else if (Intent.ACTION_SEND == action && intent.type == "text/plain") {
                val sharedText = intent.getStringExtra(Intent.EXTRA_TEXT)
                if (sharedText != null) {
                    Log.i(TAG, "Shared text received via ACTION_SEND: $sharedText")
                    // Let share_handler package handle this through its normal flow
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error handling intent", e)
        }
    }

    override fun detachFromFlutterEngine() {
        super.detachFromFlutterEngine()
        isEngineAttached = false
        Log.d(TAG, "Detached from FlutterEngine")
    }
    
    override fun onDestroy() {
        super.onDestroy()
        mainScope.cancel()
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        isEngineAttached = false
        Log.d(TAG, "Activity destroyed")
    }
}
