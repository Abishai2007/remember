package me.remem.app

import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.os.Bundle
import android.util.Log
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import kotlinx.coroutines.*
import java.util.*

class MainActivity: AudioServiceActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val CHANNEL = "me.remem.web"
        private const val WIDGET_CHANNEL = "me.remem.widget_scheduler"
        private const val ALARM_REQUEST_CODE = 12345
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
        try {
            Log.i(TAG, "Scheduling daily widget update alarm")
            
            val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(this, DailyWidgetUpdateReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                this, 
                ALARM_REQUEST_CODE, 
                intent, 
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            
            // Calculate next 2:01 AM
            val calendar = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, 2)
                set(Calendar.MINUTE, 1)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                
                // If it's already past 2:01 AM today, schedule for tomorrow
                if (before(Calendar.getInstance())) {
                    add(Calendar.DAY_OF_MONTH, 1)
                }
            }
            
            // Schedule repeating alarm
            alarmManager.setRepeating(
                AlarmManager.RTC_WAKEUP,
                calendar.timeInMillis,
                AlarmManager.INTERVAL_DAY,
                pendingIntent
            )
            
            Log.i(TAG, "Daily alarm scheduled for: ${calendar.time}")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to schedule daily alarm", e)
        }
    }
    
    private fun cancelDailyAlarm() {
        try {
            Log.i(TAG, "Cancelling daily widget update alarm")
            
            val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(this, DailyWidgetUpdateReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                this, 
                ALARM_REQUEST_CODE, 
                intent, 
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            
            alarmManager.cancel(pendingIntent)
            Log.i(TAG, "Daily alarm cancelled successfully")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to cancel daily alarm", e)
        }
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
