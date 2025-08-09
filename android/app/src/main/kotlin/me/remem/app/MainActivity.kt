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
        private const val WIDGET_CHANNEL = "me.remem.widget_scheduler"
    }
    
    private var deepLink: String? = null
    private var methodChannel: MethodChannel? = null
    private var widgetChannel: MethodChannel? = null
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
            
            // Set up widget scheduler channel
            widgetChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            widgetChannel?.setMethodCallHandler { call, result ->
                mainScope.launch {
                    try {
                        when (call.method) {
                            "scheduleDailyWidgetUpdate" -> {
                                scheduleDailyAlarm()
                                result.success(true)
                            }
                            "cancelDailyWidgetUpdate" -> {
                                cancelDailyAlarm()
                                result.success(true)
                            }
                            else -> result.notImplemented()
                        }
                    } catch (e: Exception) {
                        Log.e(TAG, "Error handling widget scheduler method call: ${call.method}", e)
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
    
    private fun scheduleDailyAlarm() {
        WidgetAlarmScheduler.scheduleDaily(this)
    }
    
    private fun cancelDailyAlarm() {
        WidgetAlarmScheduler.cancelDaily(this)
    }

    override fun onDestroy() {
        super.onDestroy()
        mainScope.cancel()
        methodChannel?.setMethodCallHandler(null)
        widgetChannel?.setMethodCallHandler(null)
        methodChannel = null
        widgetChannel = null
    }
}
