package me.remem.app
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import android.widget.RemoteViews
import android.widget.RemoteViews.RemoteCollectionItems
import androidx.annotation.RequiresApi
import es.antonborri.home_widget.HomeWidgetProvider

class StackWidgetProvider : HomeWidgetProvider() {
    @RequiresApi(Build.VERSION_CODES.S)
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val data = widgetData.getString("verses", "[]")



        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.stackwidget).apply {
                val builder = RemoteCollectionItems.Builder()
                val item1 = RemoteViews(context.packageName, R.layout.stackwidget_item).apply {
                    setTextViewText(R.id.widget_text_top, "Top1")
                    setTextViewText(R.id.widget_text, "Text1")
                }
                val item2 = RemoteViews(context.packageName, R.layout.stackwidget_item).apply {
                    setTextViewText(R.id.widget_text_top, "Top2")
                    setTextViewText(R.id.widget_text, "Text2")
                }
                builder.addItem(1, item1)
                builder.addItem(2, item2)

                setRemoteAdapter(R.id.stack_view, builder.build())
                setEmptyView(R.id.stack_view, R.id.empty_view)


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

               // setTextViewText(R.id.empty_view, title)

                // Pending intent to update counter on button click
                //val backgroundIntent = HomeWidgetBackgroundIntent.getBroadcast(context,
                //    Uri.parse("myAppWidget://updatecounter"))
                //setOnClickPendingIntent(R.id.bt_update, backgroundIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}