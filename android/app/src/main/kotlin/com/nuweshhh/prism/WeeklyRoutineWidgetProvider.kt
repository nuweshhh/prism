package com.nuweshhh.prism

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

class WeeklyRoutineWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val rangeLabel = widgetData.getString("weekly_range_label", "Mon – Sat") ?: "Mon – Sat"
        val headersStr = widgetData.getString("weekly_headers_json", "[]") ?: "[]"
        val jsonStr = widgetData.getString("weekly_grid_json", "[]") ?: "[]"
        val theme = widgetData.getString("widget_theme", "dark") ?: "dark"
        val bgRes = if (theme == "transparent") R.drawable.widget_bg_transparent else R.drawable.widget_bg_dark

        val headers = JSONArray(headersStr)
        val rows = JSONArray(jsonStr)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_weekly_routine)
            views.setInt(R.id.widget_root, "setBackgroundResource", bgRes)
            views.setTextViewText(R.id.weekly_range, rangeLabel)

            // Populate aligned time headers
            views.removeAllViews(R.id.weekly_headers_container)
            for (h in 0 until headers.length()) {
                val hView = RemoteViews(context.packageName, R.layout.widget_weekly_cell)
                hView.setTextViewText(R.id.cell_text, headers.getString(h))
                hView.setTextColor(R.id.cell_text, Color.parseColor("#94A3B8"))
                hView.setInt(R.id.cell_text, "setBackgroundColor", Color.TRANSPARENT)
                views.addView(R.id.weekly_headers_container, hView)
            }

            // Populate symmetrical day rows
            views.removeAllViews(R.id.weekly_rows_container)
            for (r in 0 until rows.length()) {
                val dayObj = rows.getJSONObject(r)
                val rowView = RemoteViews(context.packageName, R.layout.widget_weekly_row)
                rowView.setTextViewText(R.id.day_label, dayObj.optString("dayLabel"))
                rowView.removeAllViews(R.id.cells_container)

                val cells = dayObj.getJSONArray("cells")
                for (c in 0 until cells.length()) {
                    val cellObj = cells.getJSONObject(c)
                    val cellView = RemoteViews(context.packageName, R.layout.widget_weekly_cell)
                    cellView.setTextViewText(R.id.cell_text, cellObj.optString("label"))

                    val cellBgRes = when {
                        cellObj.optBoolean("isLunch") -> R.drawable.widget_pill_lunch
                        cellObj.optBoolean("isEmpty") -> R.drawable.widget_pill_empty
                        cellObj.optString("status") == "present" -> R.drawable.widget_pill_present
                        cellObj.optString("status") == "absent" -> R.drawable.widget_pill_absent
                        else -> R.drawable.widget_pill_neutral
                    }
                    cellView.setInt(R.id.cell_text, "setBackgroundResource", cellBgRes)
                    rowView.addView(R.id.cells_container, cellView)
                }
                views.addView(R.id.weekly_rows_container, rowView)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}