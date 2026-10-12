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
        views.setInt(R.id.widget_root, "setBackgroundColor", bg)
        val english = context.resources.configuration.locales[0].language == "en"
        val name = if (active && json.optBoolean("show_names", true)) json.optString("partner_name", "") else ""
        views.setTextViewText(R.id.widget_partner, if (name.isEmpty()) "Atcha HS" else name)
        views.setTextColor(R.id.widget_partner, ink)
        views.setImageViewBitmap(R.id.widget_ring, initialRing(context, name, accent, ink))
        val states = json.optJSONArray("states")
        for ((index, id) in listOf(R.id.widget_question, R.id.widget_quiz, R.id.widget_game).withIndex()) {
            val label = if (english) listOf("Question", "Quiz", "Game")[index] else listOf("Soru", "Quiz", "Oyun")[index]
            val state = if (active) states?.optString(index, "open") ?: "open" else "open"
            val mark = if (state == "both") "●●" else if (state == "mine") "●○" else if (state == "partner") "○●" else "○○"
            val words = if (english) when (state) { "both" -> "Both answered"; "mine" -> "You answered"; "partner" -> "Your turn"; else -> "Waiting" }
                else when (state) { "both" -> "İkiniz de cevapladınız"; "mine" -> "Sen cevapladın"; "partner" -> "Sıra sende"; else -> "Sizi bekliyor" }
            views.setTextViewText(id, "$mark  $label")
            views.setTextColor(id, if (state == "both" || state == "mine") accent else secondary)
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
            val days = json.optInt("days", 0)
            val weekLine = if (english) "Our week · $answers answers · $games rounds\n$same same · $different different"
                else "Bu hafta · $answers cevap · $games tur\n$same aynı · $different farklı"
            // "Gün sayımız" leads with the days together, the week below it.
            views.setTextViewText(R.id.widget_week,
                if (active && json.optString("focus") == "days" && days > 0)
                    (if (english) "$days days together\n" else "$days gündür birlikte\n") +
                        (if (english) "This week · $answers answers" else "Bu hafta · $answers cevap")
                else weekLine)
            views.setTextColor(R.id.widget_week, ink)
            val weekUri = Uri.Builder().scheme("atcha").authority("widget").appendQueryParameter("target_type","weekly_report").build()
            views.setOnClickPendingIntent(R.id.widget_week, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, weekUri))

            val action = if (active) action(json.optString("kind"), english) else if (english) "Open your private space" else "Özel alanınızı açın"
            val time = if (active) relativeTime(json.optString("event_at"), english) else ""
            views.setTextViewText(R.id.widget_activity, listOfNotNull(name.takeIf { it.isNotEmpty() }, action).joinToString(" "))
            views.setTextColor(R.id.widget_activity, ink)
            views.setTextViewText(R.id.widget_time, time)
            views.setTextColor(R.id.widget_time, secondary)
        }
        views.setTextViewText(R.id.widget_open, if (english) "Open" else "Aç")
        views.setTextColor(R.id.widget_open, accent)
        val uri = Uri.Builder().scheme("atcha").authority("widget")
            .appendQueryParameter("kind", if (active && medium) json.optString("kind") else "")
            .appendQueryParameter("target_type", if (active && medium) json.optString("target_type", "today") else "today")
            .appendQueryParameter("target_id", if (active && medium) json.optString("target_id", "") else "").build()
        views.setOnClickPendingIntent(R.id.widget_root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, uri))
        for (id in ids) manager.updateAppWidget(id, views)
        // Android 15+ picker preview follows the active app theme and privacy choice.
        if (Build.VERSION.SDK_INT >= 35) {
            manager.setWidgetPreview(ComponentName(context, javaClass), android.appwidget.AppWidgetProviderInfo.WIDGET_CATEGORY_HOME_SCREEN, views)
        }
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
    private fun action(kind: String, en: Boolean): String = if (en) when(kind) {
        "discussion_message", "memory_message" -> "wrote to you"
        "partner_answered", "question_answered" -> "answered a question"
        "game_started", "game_turn" -> "answered in a game"
        "guide_started", "guide_turn" -> "continued a journey"
        "memory_added" -> "added a memory"
        "game_nudge", "guide_nudge", "question_nudge" -> "nudged you"
        "reveal_ready", "game_results", "guide_results" -> "Your answers are ready"
        else -> "Your shared space is waiting"
    } else when(kind) {
        "discussion_message", "memory_message" -> "sana yazdı"
        "partner_answered", "question_answered" -> "soruyu cevapladı"
        "game_started", "game_turn" -> "oyunda cevapladı"
        "guide_started", "guide_turn" -> "yolculukta ilerledi"
        "memory_added" -> "bir anı ekledi"
        "game_nudge", "guide_nudge", "question_nudge" -> "seni dürttü"
        "reveal_ready", "game_results", "guide_results" -> "Cevaplarınız açıldı"
        else -> "Ortak alanınız sizi bekliyor"
    }
    private fun relativeTime(raw: String, en: Boolean): String {
        val at = try {
            val format = java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", java.util.Locale.US)
            format.timeZone = java.util.TimeZone.getTimeZone("UTC")
            format.parse(raw.take(19))?.time ?: return ""
        } catch (_: Exception) { return "" }
        val minutes = ((System.currentTimeMillis() - at).coerceAtLeast(0) / 60000)
        return when { minutes < 1 -> if (en) "Just now" else "Az önce"
            minutes < 60 -> if (en) "$minutes min ago" else "$minutes dk önce"
            minutes < 1440 -> if (en) "${minutes / 60} hours ago" else "${minutes / 60} saat önce"
            minutes < 2880 -> if (en) "Yesterday" else "Dün"
            else -> if (en) "${minutes / 1440} days ago" else "${minutes / 1440} gün önce" }
    }
}
class AtchaSmallWidgetProvider : AtchaWidgetProvider() { override val medium = false }
class AtchaMediumWidgetProvider : AtchaWidgetProvider() { override val medium = true }
