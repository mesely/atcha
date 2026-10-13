package app.atcha.atcha

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProviderInfo
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONObject

/**
 * Atcha's home-screen widgets. The app draws their faces with its own
 * components (see lib/features/home_widget/widget_faces.dart) and writes
 * them as pictures; each widget here shows the picture that matches its
 * size, and the text layout stays underneath until the first one exists.
 *
 * Private metadata only. No answer/message text exists in the widget schema.
 */
abstract class AtchaWidgetProvider : HomeWidgetProvider() {
    enum class Kind { TODAY, WEEK, MEMORY }

    abstract val kind: Kind

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray, data: SharedPreferences) {
        for (id in ids) manager.updateAppWidget(id, views(context, manager, id, data))
        when (kind) {
            Kind.TODAY -> schedule(context, TODAY_TURN, 20)
            Kind.MEMORY -> schedule(context, MEMORY_TURN, 5)
            Kind.WEEK -> {}
        }
        // Android 15+ picker preview follows the active app theme and privacy choice.
        if (Build.VERSION.SDK_INT >= 35 && ids.isNotEmpty()) {
            manager.setWidgetPreview(ComponentName(context, javaClass),
                AppWidgetProviderInfo.WIDGET_CATEGORY_HOME_SCREEN, views(context, manager, ids.first(), data))
        }
    }

    /** A resized widget gets the face drawn for its new cells. */
    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        super.onAppWidgetOptionsChanged(context, manager, id, options)
        manager.updateAppWidget(id, views(context, manager, id, HomeWidgetPlugin.getData(context)))
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        when (kind) {
            Kind.TODAY -> alarms.cancel(turnIntent(context, TODAY_TURN))
            Kind.MEMORY -> alarms.cancel(turnIntent(context, MEMORY_TURN))
            Kind.WEEK -> {}
        }
    }

    private fun views(context: Context, manager: AppWidgetManager, id: Int, data: SharedPreferences): RemoteViews {
        val json = try { JSONObject(data.getString("snapshot", "{}") ?: "{}") } catch (_: Exception) { JSONObject() }
        val active = json.optString("couple_id").let { it.isNotBlank() && it != "null" }
        val labels = try { JSONObject(data.getString("labels", "{}") ?: "{}") } catch (_: Exception) { JSONObject() }
        fun t(key: String) = labels.optString(key).ifEmpty { FALLBACK[key] ?: "" }
        val options = manager.getAppWidgetOptions(id)
        val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250)
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 180)

        val views = if (kind == Kind.MEMORY) memoryFallback(context, data, json)
            else textFallback(context, data, json, active, ::t)

        // The face for this size and moment, and where a tap leads.
        var face: String? = null
        var description = ""
        var target = Uri.Builder().scheme("atcha").authority("widget").appendQueryParameter("target_type", "today").build()
        when (kind) {
            Kind.WEEK -> {
                face = data.getString(weekFaceFor(width, height), null) ?: data.getString("week_face", null)
                val week = json.optJSONObject("week")
                description = t("week").replace("{a}", "${week?.optInt("answers", 0) ?: 0}")
                    .replace("{g}", "${week?.optInt("games", 0) ?: 0}")
                    .replace("{s}", "${week?.optInt("same", 0) ?: 0}")
                    .replace("{d}", "${week?.optInt("different", 0) ?: 0}")
                target = Uri.Builder().scheme("atcha").authority("widget").appendQueryParameter("target_type", "weekly_report").build()
            }
            Kind.TODAY -> {
                val turn = turnIndex(data, "today_count", 20)
                if (turn >= 0) {
                    face = data.getString("today_$turn", null)
                    description = data.getString("today_desc_$turn", "") ?: ""
                }
            }
            Kind.MEMORY -> {
                val turn = turnIndex(data, "memory_count", 5)
                if (turn >= 0) {
                    face = data.getString(if (width >= 220) "memory_wide_$turn" else "memory_sq_$turn", null)
                    description = data.getString("memory_desc_$turn", "") ?: ""
                    val memory = data.getString("memory_id_$turn", null)
                    target = Uri.Builder().scheme("atcha").authority("widget")
                        .appendQueryParameter("target_type", "memory")
                        .appendQueryParameter("target_id", memory ?: "").build()
                }
            }
        }
        val bitmap = if (active) face?.let(::decode) else null
        if (bitmap != null) {
            views.setImageViewBitmap(R.id.widget_image, bitmap)
            views.setViewVisibility(R.id.widget_image, View.VISIBLE)
            views.setViewVisibility(R.id.widget_fallback, View.GONE)
            views.setContentDescription(R.id.widget_image, description)
            views.setOnClickPendingIntent(R.id.widget_root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, target))
        } else {
            views.setViewVisibility(R.id.widget_image, View.GONE)
            views.setViewVisibility(R.id.widget_fallback, View.VISIBLE)
        }
        return views
    }

    /** "Bu hafta biz" in the face drawn for these cells. */
    private fun weekFaceFor(width: Int, height: Int): String = when {
        height < 110 -> if (width >= 220) "week_strip" else "week_mini"
        width < 110 -> "week_tall"
        width < 220 -> "week_square"
        height < 150 -> "week_strip"
        else -> "week_face"
    }

    private fun decode(path: String): Bitmap? =
        try { if (java.io.File(path).exists()) BitmapFactory.decodeFile(path) else null } catch (_: Exception) { null }

    /** The text layout of the Today and week widgets (before any picture). */
    private fun textFallback(context: Context, data: SharedPreferences, json: JSONObject, active: Boolean,
                             t: (String) -> String): RemoteViews {
        val medium = kind == Kind.WEEK
        val ink = data.getLong("ink", 0xFFF8E9E3L).toInt()
        val secondary = data.getLong("secondary", 0xFFE0BCC9L).toInt()
        val bg = data.getLong("background", 0xFF3F0F24L).toInt()
        val accent = data.getLong("accent", 0xFFEAA6B8L).toInt()
        val views = RemoteViews(context.packageName, if (medium) R.layout.atcha_widget_medium else R.layout.atcha_widget_small)
        views.setInt(R.id.widget_fallback, "setBackgroundColor", bg)
        // Words come from the app, in the language chosen there; English until the app first writes them.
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
            val end = try { java.time.Instant.parse(week?.optString("end_at")).toEpochMilli() } catch (_: Exception) { 0L }
            val fresh = active && end > System.currentTimeMillis()
            val answers = if (fresh) week?.optInt("answers", 0) ?: 0 else 0
            val games = if (fresh) week?.optInt("games", 0) ?: 0 else 0
            val same = if (fresh) week?.optInt("same", 0) ?: 0 else 0
            val different = if (fresh) week?.optInt("different", 0) ?: 0 else 0
            val weekLine = t("week").replace("{a}", "$answers").replace("{g}", "$games")
                .replace("{s}", "$same").replace("{d}", "$different")
            val daysLine = t("days")
            // "Gün sayımız" leads with the days together, the week below it.
            views.setTextViewText(R.id.widget_week,
                if (active && json.optString("focus") == "days" && daysLine.isNotEmpty())
                    daysLine + "\n" + t("week_short").replace("{a}", "$answers")
                else weekLine)
            views.setTextColor(R.id.widget_week, ink)
            val weekUri = Uri.Builder().scheme("atcha").authority("widget").appendQueryParameter("target_type", "weekly_report").build()
            views.setOnClickPendingIntent(R.id.widget_week, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, weekUri))
            val action = if (active) t(actionKey(json.optString("kind"))) else t("open_space")
            val time = if (active) relativeTime(json.optString("event_at"), t) else ""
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
        return views
    }

    /** The photo widget before its first picture: the world's tone. */
    private fun memoryFallback(context: Context, data: SharedPreferences, json: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.atcha_widget_memory)
        views.setInt(R.id.widget_fallback, "setBackgroundColor", data.getLong("background", 0xFF3F0F24L).toInt())
        views.setTextColor(R.id.widget_memory_empty, data.getLong("ink", 0xFFF8E9E3L).toInt())
        val uri = Uri.Builder().scheme("atcha").authority("widget").appendQueryParameter("target_type", "memory").build()
        views.setOnClickPendingIntent(R.id.widget_root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, uri))
        return views
    }

    /**
     * Which of [countKey] pictures to show now: they turn every [minutes]
     * in an order shuffled per day, so the widget never shows the same one
     * twice in a row before it has shown them all.
     */
    private fun turnIndex(data: SharedPreferences, countKey: String, minutes: Long): Int {
        val count = readInt(data, countKey)
        if (count <= 0) return -1
        val day = java.util.Calendar.getInstance().get(java.util.Calendar.DAY_OF_YEAR)
        val order = (0 until count).shuffled(java.util.Random(day.toLong()))
        val slot = (System.currentTimeMillis() / (minutes * 60_000L)).toInt()
        return order[Math.floorMod(slot, count)]
    }

    private fun readInt(data: SharedPreferences, key: String): Int =
        try { data.getInt(key, 0) } catch (_: ClassCastException) {
            try { data.getLong(key, 0L).toInt() } catch (_: ClassCastException) { 0 }
        }

    /** An inexact alarm redraws this kind of widget with its next picture;
     *  it stops when the last one is removed. */
    private fun schedule(context: Context, code: Int, minutes: Long) {
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val every = minutes * 60_000L
        alarms.setInexactRepeating(AlarmManager.RTC, System.currentTimeMillis() + every, every, turnIntent(context, code))
    }

    private fun turnIntent(context: Context, code: Int): PendingIntent {
        val intent = Intent(context, javaClass)
            .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS,
                AppWidgetManager.getInstance(context).getAppWidgetIds(ComponentName(context, javaClass)))
        return PendingIntent.getBroadcast(context, code, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    private fun initialRing(context: Context, name: String, accent: Int, ink: Int): Bitmap {
        val size = (32 * context.resources.displayMetrics.density).toInt().coerceAtLeast(32)
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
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

    private fun actionKey(kind: String): String = when (kind) {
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
        private const val TODAY_TURN = 20
        private const val MEMORY_TURN = 21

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

class AtchaSmallWidgetProvider : AtchaWidgetProvider() { override val kind = Kind.TODAY }
class AtchaMediumWidgetProvider : AtchaWidgetProvider() { override val kind = Kind.WEEK }
class AtchaMemoryWidgetProvider : AtchaWidgetProvider() { override val kind = Kind.MEMORY }
