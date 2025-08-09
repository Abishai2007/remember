package me.remem.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import java.util.Calendar

/**
 * Utility class to handle widget update alarm scheduling
 * Centralizes the logic for scheduling daily widget updates at 2:01 AM
 */
object WidgetAlarmScheduler {
    private const val TAG = "WidgetAlarmScheduler"
    private const val ALARM_REQUEST_CODE = 12345
    
    /**
     * Schedule or reschedule the daily widget update alarm
     * @param context Application context
     * @return true if scheduling was successful, false otherwise
     */
    fun scheduleDaily(context: Context): Boolean {
        return try {
            Log.i(TAG, "Scheduling daily widget update alarm")
            
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, DailyWidgetUpdateReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                context, 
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
            
            // Schedule alarm based on API level
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                // API 23+ - Use inexact alarm for Doze compatibility (no permission needed)
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    calendar.timeInMillis,
                    pendingIntent
                )
                Log.i(TAG, "Scheduled inexact alarm for Doze mode compatibility")
            } else {
                // API < 23 - Use repeating alarm
                alarmManager.setRepeating(
                    AlarmManager.RTC_WAKEUP,
                    calendar.timeInMillis,
                    AlarmManager.INTERVAL_DAY,
                    pendingIntent
                )
                Log.i(TAG, "Scheduled repeating alarm for older API")
            }
            
            Log.i(TAG, "Daily alarm scheduled for: ${calendar.time}")
            true
        } catch (e: Exception) {
            Log.e(TAG, "Failed to schedule daily alarm", e)
            false
        }
    }
    
    /**
     * Cancel the daily widget update alarm
     * @param context Application context
     * @return true if cancellation was successful, false otherwise
     */
    fun cancelDaily(context: Context): Boolean {
        return try {
            Log.i(TAG, "Cancelling daily widget update alarm")
            
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, DailyWidgetUpdateReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                context, 
                ALARM_REQUEST_CODE, 
                intent, 
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            
            alarmManager.cancel(pendingIntent)
            pendingIntent.cancel()
            
            Log.i(TAG, "Daily alarm cancelled successfully")
            true
        } catch (e: Exception) {
            Log.e(TAG, "Failed to cancel daily alarm", e)
            false
        }
    }
}