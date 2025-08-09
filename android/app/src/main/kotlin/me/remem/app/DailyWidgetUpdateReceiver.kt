package me.remem.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class DailyWidgetUpdateReceiver : BroadcastReceiver() {
    companion object {
        private const val TAG = "DailyWidgetUpdate"
    }

    override fun onReceive(context: Context, intent: Intent) {
        Log.i(TAG, "Daily widget update alarm triggered")
        
        try {
            // Update the widget directly using the existing StackWidgetProvider
            val widgetIntent = Intent(context, StackWidgetProvider::class.java).apply {
                action = "android.appwidget.action.APPWIDGET_UPDATE"
            }
            context.sendBroadcast(widgetIntent)
            
            Log.i(TAG, "Widget update broadcast sent successfully")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to send widget update broadcast", e)
        }
    }
}