package me.remem.app

import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.os.Bundle
import android.util.Log
import android.os.Handler
import android.os.Looper
import kotlinx.coroutines.*

class MainActivity: AudioServiceActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val CHANNEL = "me.remem.web"
        private const val ANR_DETECTION_DELAY = 5000L // 5 seconds
    }
    
    private var deepLink: String? = null
    private var methodChannel: MethodChannel? = null
    private val mainScope = MainScope()
    private var anrDetectionJob: Job? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
        startAnrDetection()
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
                deepLink = data.toString()
                Log.i(TAG, "Deep link received: $deepLink")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error handling intent", e)
        }
    }
    
    private fun startAnrDetection() {
        anrDetectionJob = mainScope.launch {
            while (isActive) {
                val handler = Handler(Looper.getMainLooper())
                val startTime = System.currentTimeMillis()
                var posted = false
                
                handler.post {
                    posted = true
                }
                
                delay(ANR_DETECTION_DELAY)
                
                if (!posted) {
                    Log.e(TAG, "Potential ANR detected - main thread blocked for ${System.currentTimeMillis() - startTime}ms")
                }
            }
        }
    }
    
    override fun onDestroy() {
        super.onDestroy()
        anrDetectionJob?.cancel()
        mainScope.cancel()
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
    }

}
