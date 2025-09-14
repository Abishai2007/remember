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
        Log.d(TAG, "MainActivity onCreate with action: ${intent.action}")
        handleIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        Log.d(TAG, "FlutterEngine configured successfully")
        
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
        
        Log.d(TAG, "onNewIntent called: action=${intent.action}")
        
        // Handle all intents - dispatcher ensures only valid ones reach here
        handleIntent(intent)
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
            // Handle ACTION_SEND (shared text) - forwarded from ShareDispatcherActivity
            else if (Intent.ACTION_SEND == action && intent.type?.startsWith("text/") == true) {
                val sharedText = intent.getStringExtra(Intent.EXTRA_TEXT)
                if (sharedText != null) {
                    Log.i(TAG, "Shared text received from dispatcher: $sharedText")
                    // share_handler package will handle this through its normal stream
                }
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
        Log.d(TAG, "Activity destroyed")
    }
}
