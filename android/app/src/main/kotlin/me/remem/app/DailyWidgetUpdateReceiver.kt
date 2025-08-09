package me.remem.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import java.util.Calendar

class DailyWidgetUpdateReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "DailyWidgetUpdate"
        private const val ALARM_REQUEST_CODE = 12345
    }

    override fun onReceive(context: Context, intent: Intent) {
        Log.i(TAG, "Received intent: ${intent.action}")
        
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED -> {
                // Device rebooted or app updated - reschedule the daily alarm
                Log.i(TAG, "Boot or package replaced detected, rescheduling daily alarm")
                WidgetAlarmScheduler.scheduleDaily(context)
            }
            else -> {
                // Normal alarm trigger - update the widget
                handleWidgetUpdate(context)
            }
        }
    }
    
    private fun handleWidgetUpdate(context: Context) {
        Log.i(TAG, "Daily widget update alarm triggered")
        
        try {
            // Update the widget directly using the existing StackWidgetProvider
            val widgetIntent = Intent(context, StackWidgetProvider::class.java).apply {
                action = "android.appwidget.action.APPWIDGET_UPDATE"
            }
            context.sendBroadcast(widgetIntent)
            
            Log.i(TAG, "Widget update broadcast sent successfully")
            
            // For API 23+, reschedule the next alarm since setExactAndAllowWhileIdle doesn't repeat
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                WidgetAlarmScheduler.scheduleDaily(context)
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to send widget update broadcast", e)
        }
    }
}