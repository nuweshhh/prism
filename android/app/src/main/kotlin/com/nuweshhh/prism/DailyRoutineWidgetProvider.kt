package com.nuweshhh.prism

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

class DailyRoutineWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val dateLabel = widgetData.getString("today_date_label", "") ?: ""
        val jsonStr = widgetData.getString("today_classes_json", "[]") ?: "[]"
        val theme = widgetData.getString("widget_theme", "dark") ?: "dark"
        val bgRes = if (theme == "transparent") R.drawable.widget_bg_transparent else R.drawable.widget_bg_dark
        val items = JSONArray(jsonStr)

        // No-op intent so stray taps on a class row don't accidentally launch the app
        val noopIntent = PendingIntent.getBroadcast(
            context,
            9999,
            Intent(context, DailyRoutineWidgetProvider::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_daily_routine)
            views.setInt(R.id.widget_root, "setBackgroundResource", bgRes)
            views.setTextViewText(R.id.widget_date, dateLabel)
            views.removeAllViews(R.id.classes_container)

            if (items.length() == 0) {
                views.setViewVisibility(R.id.empty_view, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.empty_view, View.GONE)
                for (i in 0 until items.length().coerceAtMost(6)) {
                    val obj = items.getJSONObject(i)
                    val row = RemoteViews(context.packageName, R.layout.widget_daily_class_row)
                    val status = obj.optString("status", "unmarked")

                    row.setTextViewText(R.id.row_subject, obj.optString("subjectName"))
                    row.setTextViewText(
                        R.id.row_time,
                        "${obj.optString("startTime")} – ${obj.optString("endTime")}"
                    )

                    val rowBgRes = when (status) {
                        "present" -> R.drawable.widget_pill_present
                        "absent" -> R.drawable.widget_pill_absent
                        else -> R.drawable.widget_pill_neutral
                    }
                    row.setInt(R.id.row_root, "setBackgroundResource", rowBgRes)
                    row.setOnClickPendingIntent(R.id.row_root, noopIntent)

                    fun markIntent(newStatus: String) = HomeWidgetBackgroundIntent.getBroadcast(
                        context,
                        Uri.parse(
                            "prism://mark?date=${obj.optString("dateKey")}" +
                                    "&entryId=${obj.optString("entryId")}" +
                                    "&subjectId=${obj.optString("subjectId")}" +
                                    "&start=${obj.optString("startTime")}" +
                                    "&end=${obj.optString("endTime")}" +
                                    "&status=$newStatus"
                        )
                    )

                    row.setOnClickPendingIntent(R.id.btn_present, markIntent("present"))
                    row.setOnClickPendingIntent(R.id.btn_absent, markIntent("absent"))
                    row.setOnClickPendingIntent(R.id.btn_unmarked, markIntent("unmarked"))

                    views.addView(R.id.classes_container, row)
                }
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}