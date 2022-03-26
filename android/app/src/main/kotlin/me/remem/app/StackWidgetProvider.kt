package me.remem.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import androidx.core.widget.RemoteViewsCompat
import es.antonborri.home_widget.HomeWidgetLaunchIntent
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
            val views = createCollectionViews(context, widgetId, widgetData)
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun createCollectionViews(context: Context, widgetId: Int, widgetData: SharedPreferences): RemoteViews {
        return RemoteViews(context.packageName, R.layout.stackwidget).apply {
            val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java
            )
            setPendingIntentTemplate(R.id.stack_view, pendingIntent)

            val builder = RemoteViewsCompat.RemoteCollectionItems.Builder()
            val data = widgetData.getString("verses", "[]")
            val jsonArray = JSONTokener(data).nextValue() as JSONArray
            for (i in 0 until jsonArray.length()) {
                val id = jsonArray.getJSONObject(i).getLong("id")
                val item = createItemViews(context, jsonArray, i)
                builder.addItem(id, item)
            }
            RemoteViewsCompat.setRemoteAdapter(context, this, widgetId, R.id.stack_view, builder.build())
            setEmptyView(R.id.stack_view, R.id.empty_view)
        }
    }

    private fun createItemViews(context: Context, jsonArray: JSONArray, i: Int): RemoteViews {
        return RemoteViews(context.packageName, R.layout.stackwidget_item).apply {
            val passage = jsonArray.getJSONObject(i).optString("passage")
            val reference = jsonArray.getJSONObject(i).optString("reference")
            val source = jsonArray.getJSONObject(i).optString("source")
            val topic = jsonArray.getJSONObject(i).optString("topic")
            setTextViewText(R.id.widget_text_top, source)
            setTextViewText(R.id.widget_text, passage)
            val fillInIntent = Intent()
            setOnClickFillInIntent(R.id.stackwidget_item_layout, fillInIntent)
        }
    }
}