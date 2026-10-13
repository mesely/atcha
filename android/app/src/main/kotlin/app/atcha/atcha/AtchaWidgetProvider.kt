package app.atcha.atcha

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import org.json.JSONObject

/** Private metadata only. No answer/message text exists in the widget schema. */
abstract class AtchaWidgetProvider : HomeWidgetProvider() {
    abstract val medium: Boolean
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray, data: SharedPreferences) {
        val json = try { JSONObject(data.getString("snapshot", "{}") ?: "{}") } catch (_: Exception) { JSONObject() }
        val active = json.optString("couple_id").let { it.isNotBlank() && it != "null" }
        val ink = data.getLong("ink", 0xFFF8E9E3L).toInt()
        val secondary = data.getLong("secondary", 0xFFE0BCC9L).toInt()
        val bg = data.getLong("background", 0xFF3F0F24L).toInt()
        val accent = data.getLong("accent", 0xFFEAA6B8L).toInt()
        val views = RemoteViews(context.packageName, if (medium) R.layout.atcha_widget_medium else R.layout.atcha_widget_small)
        views.setInt(R.id.widget_fallback, "setBackgroundColor", bg)
        // Words come from the app, in the language chosen there; English until the app first writes them.
        val labels = try { JSONObject(data.getString("labels", "{}") ?: "{}") } catch (_: Exception) { JSONObject() }
        fun t(key: String) = labels.optString(key).ifEmpty { FALLBACK[key] ?: "" }
        val name = if (active && json.optBoolean("show_names", true)) json.optString("partner_name", "") else ""
        views.setTextViewText(R.id.widget_partner, if (name.isEmpty()) "Atcha HS" else name)
        views.setTextColor(R.id.widget_partner, ink)
        views.setImageViewBitmap(R.id.widget_ring, initialRing(context, name, accent, ink))
        val states = json.optJSONArray("states")
        for ((index, id) in listOf(R.id.widget_question, R.id.widget_quiz, R.id.widget_game).withIndex()) {
            val label = t(listOf("question", "quiz", "game")[index])
            val state = if (active) states?.optString(index, "open") ?: "open" else "open"
            val mark = if (state == "both") "●●" else if (state == "mine") "●○" else if (state == "partner") "○●" else "○○"
            val words = t(if (state in setOf("both", "mine", "partner")) state else "open")
            views.setTextViewText(id, "$mark  $label")
            views.setTextColor(id, if (state == "both" || state == "mine") accent else secondary)
            // The dots are visual only; screen readers hear the state in words.
            views.setContentDescription(id, "$label · $words")
        }
        if (medium) {
            val week = json.optJSONObject("week")
            val end = try { java.time.Instant.parse(week?.optString("end_at")).toEpochMilli() } catch (_:Exception) { 0L }
            val fresh = active && end > System.currentTimeMillis()
            val answers = if (fresh) week?.optInt("answers",0) ?: 0 else 0
            val games = if (fresh) week?.optInt("games",0) ?: 0 else 0
            val same = if (fresh) week?.optInt("same",0) ?: 0 else 0
            val different = if (fresh) week?.optInt("different",0) ?: 0 else 0
            val weekLine = t("week").replace("{a}", "$answers").replace("{g}", "$games")
                .replace("{s}", "$same").replace("{d}", "$different")
            val daysLine = t("days")
            // "Gün sayımız" leads with the days together, the week below it.
            views.setTextViewText(R.id.widget_week,
                if (active && json.optString("focus") == "days" && daysLine.isNotEmpty())
                    daysLine + "\n" + t("week_short").replace("{a}", "$answers")
                else weekLine)
            views.setTextColor(R.id.widget_week, ink)
            val weekUri = Uri.Builder().scheme("atcha").authority("widget").appendQueryParameter("target_type","weekly_report").build()
            views.setOnClickPendingIntent(R.id.widget_week, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, weekUri))

            val action = if (active) t(actionKey(json.optString("kind"))) else t("open_space")
            val time = if (active) relativeTime(json.optString("event_at"), ::t) else ""
            views.setTextViewText(R.id.widget_activity,
                if (name.isEmpty()) action.replaceFirstChar { it.uppercase() }
                else t("action_line").replace("{name}", name).replace("{action}", action))
            views.setTextColor(R.id.widget_activity, ink)
            views.setTextViewText(R.id.widget_time, time)
            views.setTextColor(R.id.widget_time, secondary)
        }
        views.setTextViewText(R.id.widget_open, t("open_button"))
        views.setTextColor(R.id.widget_open, accent)
        val uri = Uri.Builder().scheme("atcha").authority("widget")
            .appendQueryParameter("kind", if (active && medium) json.optString("kind") else "")
            .appendQueryParameter("target_type", if (active && medium) json.optString("target_type", "today") else "today")
            .appendQueryParameter("target_id", if (active && medium) json.optString("target_id", "") else "").build()
        views.setOnClickPendingIntent(R.id.widget_root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, uri))
        // The app draws the faces with its own components (week card; one
        // card per open thing of Today). The text layout stays underneath
        // until the first picture exists.
        val turn = if (medium) -1 else todayIndex(data)
        val face = if (medium) data.getString("week_face", null)
            else if (turn >= 0) data.getString("today_$turn", null) else null
        val bitmap = face?.let { path ->
            try { if (java.io.File(path).exists()) android.graphics.BitmapFactory.decodeFile(path) else null } catch (_: Exception) { null }
        }
        if (active && bitmap != null) {
            views.setImageViewBitmap(R.id.widget_image, bitmap)
            views.setViewVisibility(R.id.widget_image, android.view.View.VISIBLE)
            views.setViewVisibility(R.id.widget_fallback, android.view.View.GONE)
            views.setContentDescription(R.id.widget_image,
                if (medium) t("week").replace("{a}", "${json.optJSONObject("week")?.optInt("answers", 0) ?: 0}")
                    .replace("{g}", "${json.optJSONObject("week")?.optInt("games", 0) ?: 0}")
                    .replace("{s}", "${json.optJSONObject("week")?.optInt("same", 0) ?: 0}")
                    .replace("{d}", "${json.optJSONObject("week")?.optInt("different", 0) ?: 0}")
                else data.getString("today_desc_$turn", "") ?: "")
        } else {
            views.setViewVisibility(R.id.widget_image, android.view.View.GONE)
            views.setViewVisibility(R.id.widget_fallback, android.view.View.VISIBLE)
        }
        if (!medium) scheduleTurns(context)
        for (id in ids) manager.updateAppWidget(id, views)
        // Android 15+ picker preview follows the active app theme and privacy choice.
        if (Build.VERSION.SDK_INT >= 35) {
            manager.setWidgetPreview(ComponentName(context, javaClass), android.appwidget.AppWidgetProviderInfo.WIDGET_CATEGORY_HOME_SCREEN, views)
        }
    }
    /** Today's open things, turned every 20 minutes in an order shuffled
     *  per day, so the widget never shows the same card twice in a row
     *  before it has shown them all. */
    private fun todayIndex(data: SharedPreferences): Int {
        val count = readInt(data, "today_count")
        if (count <= 0) return -1
        val day = java.util.Calendar.getInstance().get(java.util.Calendar.DAY_OF_YEAR)
        val order = (0 until count).shuffled(java.util.Random(day.toLong()))
        val slot = (System.currentTimeMillis() / TURN_MILLIS).toInt()
        return order[Math.floorMod(slot, count)]
    }

    private fun readInt(data: SharedPreferences, key: String): Int =
        try { data.getInt(key, 0) } catch (_: ClassCastException) {
            try { data.getLong(key, 0L).toInt() } catch (_: ClassCastException) { 0 }
        }

    /** An inexact alarm every 20 minutes redraws the Today widget with its
     *  next card; it stops when the last Today widget is removed. */
    private fun scheduleTurns(context: Context) {
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as? android.app.AlarmManager ?: return
        alarms.setInexactRepeating(android.app.AlarmManager.RTC,
            System.currentTimeMillis() + TURN_MILLIS, TURN_MILLIS, turnIntent(context))
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        if (!medium) {
            (context.getSystemService(Context.ALARM_SERVICE) as? android.app.AlarmManager)
                ?.cancel(turnIntent(context))
        }
    }

    private fun turnIntent(context: Context): android.app.PendingIntent {
        val intent = android.content.Intent(context, AtchaSmallWidgetProvider::class.java)
            .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS,
                AppWidgetManager.getInstance(context).getAppWidgetIds(ComponentName(context, AtchaSmallWidgetProvider::class.java)))
        return android.app.PendingIntent.getBroadcast(context, 20, intent,
            android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE)
    }

    private fun initialRing(context: Context, name: String, accent: Int, ink: Int): android.graphics.Bitmap {
        val size = (32 * context.resources.displayMetrics.density).toInt().coerceAtLeast(32)
        val bitmap = android.graphics.Bitmap.createBitmap(size, size, android.graphics.Bitmap.Config.ARGB_8888)
        val canvas = android.graphics.Canvas(bitmap)
        val paint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG)
        paint.color = accent; paint.style = android.graphics.Paint.Style.STROKE; paint.strokeWidth = size / 20f
        canvas.drawCircle(size / 2f, size / 2f, size * .44f, paint)
        if (name.isNotEmpty()) {
            paint.color = ink; paint.style = android.graphics.Paint.Style.FILL; paint.textAlign = android.graphics.Paint.Align.CENTER
            paint.textSize = size * .48f; paint.typeface = android.graphics.Typeface.create("sans-serif", android.graphics.Typeface.NORMAL)
            canvas.drawText(name.take(1).uppercase(), size / 2f, size / 2f - (paint.ascent() + paint.descent()) / 2, paint)
        }
        return bitmap
    }
    private fun actionKey(kind: String): String = when(kind) {
        "discussion_message", "memory_message" -> "action_message"
        "partner_answered", "question_answered" -> "action_answered"
        "game_started", "game_turn" -> "action_game"
        "guide_started", "guide_turn" -> "action_journey"
        "memory_added" -> "action_memory"
        "game_nudge", "guide_nudge", "question_nudge" -> "action_nudge"
        "reveal_ready", "game_results", "guide_results" -> "action_reveal"
        else -> "action_default"
    }
    private fun relativeTime(raw: String, t: (String) -> String): String {
        val at = try {
            val format = java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", java.util.Locale.US)
            format.timeZone = java.util.TimeZone.getTimeZone("UTC")
            format.parse(raw.take(19))?.time ?: return ""
        } catch (_: Exception) { return "" }
        val minutes = ((System.currentTimeMillis() - at).coerceAtLeast(0) / 60000)
        return when { minutes < 1 -> t("just_now")
            minutes < 60 -> t("minutes_ago").replace("{n}", "$minutes")
            minutes < 1440 -> t("hours_ago").replace("{n}", "${minutes / 60}")
            minutes < 2880 -> t("yesterday")
            else -> t("days_ago").replace("{n}", "${minutes / 1440}") }
    }
    companion object {
        private const val TURN_MILLIS = 20L * 60L * 1000L

        /** Used only before the app has written its labels once. */
        private val FALLBACK = mapOf(
            "question" to "Question", "quiz" to "Quiz", "game" to "Game",
            "both" to "Both answered", "mine" to "You answered", "partner" to "Your turn", "open" to "Waiting for you",
            "open_button" to "Open", "open_space" to "Open your private space",
            "week" to "This week · answers: {a} · rounds: {g}\nsame: {s} · different: {d}",
            "week_short" to "This week · answers: {a}", "action_line" to "{name} · {action}",
            "action_message" to "New message", "action_answered" to "Answered a question", "action_game" to "Played a round",
            "action_journey" to "Moved on in a journey", "action_memory" to "Added a memory", "action_nudge" to "Nudged you",
            "action_reveal" to "Your answers are ready", "action_default" to "Your shared space is waiting",
            "just_now" to "Just now", "minutes_ago" to "{n} min ago", "hours_ago" to "{n} h ago",
            "yesterday" to "Yesterday", "days_ago" to "{n} d ago")
    }
}
class AtchaSmallWidgetProvider : AtchaWidgetProvider() { override val medium = false }
class AtchaMediumWidgetProvider : AtchaWidgetProvider() { override val medium = true }
