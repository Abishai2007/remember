package me.remem.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import androidx.core.widget.RemoteViewsCompat
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONTokener

class StackWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {


        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.stackwidget).apply {

                val builder = RemoteViewsCompat.RemoteCollectionItems.Builder()
                val data = widgetData.getString("verses", "[]")

                val jsonArray = JSONTokener(data).nextValue() as JSONArray
                for (i in 0 until jsonArray.length()) {

                    val id = jsonArray.getJSONObject(i).getLong("id")
                    val passage = jsonArray.getJSONObject(i).optString("passage")
                    val reference = jsonArray.getJSONObject(i).optString("reference")
                    val source = jsonArray.getJSONObject(i).optString("source")
                    val topic = jsonArray.getJSONObject(i).optString("topic")

                    val item = RemoteViews(context.packageName, R.layout.stackwidget_item).apply {
                        setTextViewText(R.id.widget_text_top, source)
                        setTextViewText(R.id.widget_text, passage)
                    }
                    builder.addItem(id, item)
                }
                RemoteViewsCompat.setRemoteAdapter(context, this, widgetId, R.id.stack_view, builder.build())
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