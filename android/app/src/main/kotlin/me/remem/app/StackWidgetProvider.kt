package me.remem.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import androidx.core.widget.RemoteViewsCompat
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONTokener
import kotlinx.coroutines.*
import android.util.Log

/**
 * Launch with
 * `adb shell am start -a es.antonborri.home_widget.action.LAUNCH -d "https://web.remem.me/verses/695306087601153" -n me.remem.app/.MainActivity`
 * Update with
 * `adb shell am broadcast -a es.antonborri.home_widget.action.BACKGROUND -n me.remem.app/.HomeWidgetBackgroundReceiver`
 */
class StackWidgetProvider : HomeWidgetProvider() {
    companion object {
        private const val TAG = "StackWidgetProvider"
        private val coroutineScope = CoroutineScope(Dispatchers.Default + SupervisorJob())
    }
    
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        Log.d(TAG, "onUpdate called for ${appWidgetIds.size} widgets")
        
        appWidgetIds.forEach { widgetId ->
            coroutineScope.launch {
                var views: RemoteViews? = null
                try {
                    Log.d(TAG, "Creating views for widget $widgetId")
                    views = withTimeout(8000L) { // 8 second timeout for ANR prevention
                        withContext(Dispatchers.Default) {
                            createCollectionViews(context, widgetId, widgetData)
                        }
                    }
                    
                    // Ensure we have valid views before updating
                    if (views != null) {
                        withContext(Dispatchers.Main) {
                            try {
                                appWidgetManager.updateAppWidget(widgetId, views)
                                Log.d(TAG, "Successfully updated widget $widgetId")
                            } catch (e: Exception) {
                                Log.e(TAG, "Failed to apply views to widget $widgetId", e)
                                // Silent failure - don't update widget, keeps previous state
                            }
                        }
                    } else {
                        Log.e(TAG, "Views creation returned null for widget $widgetId")
                        // Silent failure - don't update widget, keeps previous state
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "Critical error updating widget $widgetId", e)
                    // Silent failure - don't update widget, keeps previous state
                }
            }
        }
    }

    private suspend fun createCollectionViews(context: Context, widgetId: Int, widgetData: SharedPreferences): RemoteViews {
        val box = widgetData.getString("box", "DUE") ?: "DUE"
        val data = widgetData.getString("verses", "[]") ?: "[]"
        val emptyMessage = widgetData.getString("empty", "...") ?: "..."
        val topicPreferred = widgetData.getBoolean("topicPreferred", false)
        
        return RemoteViews(context.packageName, R.layout.stackwidget).apply {
            try {
                // Set pending intent template first for safety
                setPendingIntentTemplate(R.id.stack_view, mutablePendingIntent(context))
                
                Log.d(TAG, "Creating widget views for box: $box with ${data.length} chars of data")
                
                // Only set up collection if we have valid data
                if (data.isNotEmpty() && data != "[]") {
                    try {
                        val builder = RemoteViewsCompat.RemoteCollectionItems.Builder()
                        val jsonArray = JSONTokener(data).nextValue() as JSONArray
                        
                        Log.d(TAG, "Parsing ${jsonArray.length()} verses for widget")
                        
                        var itemsAdded = 0
                        for (i in 0 until jsonArray.length()) {
                            try {
                                // Yield control every 10 items to prevent ANR on large datasets
                                if (i % 10 == 0 && i > 0) {
                                    yield()
                                }
                                
                                val jsonObject = jsonArray.getJSONObject(i)
                                val id = jsonObject.optLong("id", -1L)
                                if (id != -1L) {
                                    val item = createItemViews(context, jsonObject, box, topicPreferred)
                                    if (item != null) {
                                        builder.addItem(id, item)
                                        itemsAdded++
                                    }
                                }
                            } catch (e: Exception) {
                                Log.w(TAG, "Failed to parse verse at index $i", e)
                                // Continue with other items
                            }
                        }
                        
                        Log.d(TAG, "Successfully added $itemsAdded items to widget")
                        
                        // Only set remote adapter if we have items
                        if (itemsAdded > 0) {
                            RemoteViewsCompat.setRemoteAdapter(context, this, widgetId, R.id.stack_view, builder.build())
                        } else {
                            Log.w(TAG, "No valid items to display in widget")
                        }
                        
                    } catch (e: Exception) {
                        Log.e(TAG, "Failed to parse verses JSON or create remote adapter", e)
                        // Fall through to empty view setup
                    }
                } else {
                    Log.d(TAG, "No verse data available for widget")
                }
                
                // Always set up empty view as fallback
                setEmptyView(R.id.stack_view, R.id.empty_view)
                setTextViewText(R.id.empty_view, emptyMessage)
                setOnClickPendingIntent(R.id.empty_view, mutablePendingIntent(context))
                
            } catch (e: Exception) {
                Log.e(TAG, "Critical error creating widget views", e)
                // Create minimal safe view without error message
                setEmptyView(R.id.stack_view, R.id.empty_view)
                setTextViewText(R.id.empty_view, emptyMessage)
                setOnClickPendingIntent(R.id.empty_view, mutablePendingIntent(context))
            }
        }
    }

    private fun createItemViews(
        context: Context,
        jsonObject: org.json.JSONObject,
        box: String,
        topicPreferred: Boolean
    ): RemoteViews? {
        return try {
            RemoteViews(context.packageName, R.layout.stackwidget_item_2x3).apply {
                val id = jsonObject.optLong("id", -1L)
                if (id == -1L) {
                    Log.w(TAG, "Invalid verse ID in JSON object")
                    return null
                }
                
                if (box == "KNOWN") {
                    // Safe visibility changes with error handling
                    try {
                        setViewVisibility(R.id.widget_text_top, View.GONE)
                        setViewVisibility(R.id.widget_text_middle, View.GONE)
                        setViewVisibility(R.id.widget_text_bottom, View.GONE)
                        val passage = jsonObject.optString("passage", "No passage available")
                        setTextViewText(R.id.widget_text, passage)
                    } catch (e: Exception) {
                        Log.w(TAG, "Error setting up KNOWN verse view", e)
                        return null
                    }
                } else {
                    try {
                        setViewVisibility(R.id.widget_text, View.GONE)
                        val source = if (jsonObject.isNull("source")) null else jsonObject.optString("source")
                        val reference = jsonObject.optString("reference", "Unknown reference")
                        val topic = if (jsonObject.isNull("topic")) null else jsonObject.optString("topic")
                        
                        if (!source.isNullOrEmpty()) {
                            setTextViewText(R.id.widget_text_top, source)
                        } else {
                            setViewVisibility(R.id.widget_text_top, View.GONE)
                        }
                        
                        val referenceResId = if(topicPreferred) R.id.widget_text_bottom else R.id.widget_text_middle
                        val topicResId = if(topicPreferred) R.id.widget_text_middle else R.id.widget_text_bottom
                        
                        setTextViewText(referenceResId, reference)
                        if (topic.isNullOrEmpty()) {
                            setViewVisibility(topicResId, View.GONE)
                        } else {
                            setTextViewText(topicResId, topic)
                        }
                    } catch (e: Exception) {
                        Log.w(TAG, "Error setting up verse view for box $box", e)
                        return null
                    }
                }
                
                try {
                    setOnClickFillInIntent(R.id.stackwidget_item_layout, fillInIntent(id))
                } catch (e: Exception) {
                    Log.w(TAG, "Error setting click intent for verse $id", e)
                    // Continue without click intent rather than failing completely
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to create RemoteViews for verse", e)
            null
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
        return Intent.parseUri("https://web.remem.me/verses/$id", 0)
    }
    
    
    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        coroutineScope.coroutineContext.cancelChildren()
    }
}