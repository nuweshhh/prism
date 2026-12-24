package com.nuweshhh.prism

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

class UpcomingDeadlinesWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val count = widgetData.getInt("upcoming_tasks_count", 0)
        val jsonStr = widgetData.getString("upcoming_tasks_json", "[]") ?: "[]"
        val theme = widgetData.getString("widget_theme", "dark") ?: "dark"
        val bgColor = if (theme == "transparent") Color.parseColor("#660E1324") else Color.parseColor("#E6101524")
        val tasks = JSONArray(jsonStr)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_upcoming_deadlines)
            views.setInt(R.id.widget_root, "setBackgroundColor", bgColor)
            views.setTextViewText(R.id.tasks_count, "$count pending")
            views.removeAllViews(R.id.tasks_container)

            for (i in 0 until tasks.length()) {
                val obj = tasks.getJSONObject(i)
                val row = RemoteViews(context.packageName, R.layout.widget_task_row)
                row.setTextViewText(R.id.task_title, obj.optString("title"))
                row.setTextViewText(R.id.task_badge, obj.optString("badge"))
                row.setTextColor(
                    R.id.task_badge,
                    if (obj.optBoolean("isOverdue")) Color.parseColor("#F87171")
                    else Color.parseColor("#FBBF24")
                )
                views.addView(R.id.tasks_container, row)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}