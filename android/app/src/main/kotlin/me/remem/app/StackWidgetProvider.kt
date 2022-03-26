package me.remem.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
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
            setPendingIntentTemplate(R.id.stack_view, mutablePendingIntent(context))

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

    private fun createItemViews(context: Context, jsonArray: JSONArray, pos: Int): RemoteViews {
        return RemoteViews(context.packageName, R.layout.stackwidget_item).apply {
            val id = jsonArray.getJSONObject(pos).getLong("id")
            val passage = jsonArray.getJSONObject(pos).optString("passage")
            val reference = jsonArray.getJSONObject(pos).optString("reference")
            val source = jsonArray.getJSONObject(pos).optString("source")
            val topic = jsonArray.getJSONObject(pos).optString("topic")
            setTextViewText(R.id.widget_text_top, source)
            setTextViewText(R.id.widget_text, passage)
            setOnClickFillInIntent(R.id.stackwidget_item_layout, fillInIntent(id))
        }
    }

    private fun mutablePendingIntent(context: Context, uri: Uri? = null): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
        intent.data = uri
        intent.action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION

        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= 31) {
            flags = flags or PendingIntent.FLAG_MUTABLE
        }
        return PendingIntent.getActivity(context, 0, intent, flags)
    }

    private fun fillInIntent(id: Long): Intent {
        return Intent.parseUri("rm://verse:$id", 0)
    }
}