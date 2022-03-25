package me.remem.app
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class StackWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.stackwidget).apply {

                // Open App on Widget Click
                // val pendingIntent = HomeWidgetLaunchIntent.getActivity(context,
                //    MainActivity::class.java)
                //setOnClickPendingIntent(R.id.stack_view, pendingIntent)

                val counter = widgetData.getInt("_counter", 0)
                val title = widgetData.getString("title", "No title")

                var counterText = "Your counter value is: $counter"

                if (counter == 0) {
                    counterText = "You have not pressed the counter button"
                }

                setTextViewText(R.id.empty_view, title)

                // Pending intent to update counter on button click
                //val backgroundIntent = HomeWidgetBackgroundIntent.getBroadcast(context,
                //    Uri.parse("myAppWidget://updatecounter"))
                //setOnClickPendingIntent(R.id.bt_update, backgroundIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}