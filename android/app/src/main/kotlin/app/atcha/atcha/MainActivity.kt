package app.atcha.atcha

import android.graphics.drawable.ColorDrawable
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import org.json.JSONObject

/**
 * The splash follows the theme chosen in the app (BORDO or GÜNEŞ). The app
 * already writes it with the widget snapshot; Android 13+ is told which
 * splash to draw at the next start, and every version gets the matching
 * window color until Flutter's first frame.
 */
class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applyTheme()
    }

    override fun onStop() {
        super.onStop()
        // The theme may have changed while the app was open.
        applyTheme()
    }

    private fun applyTheme() {
        val sun = try {
            val raw = getSharedPreferences("HomeWidgetPreferences", MODE_PRIVATE).getString("snapshot", null)
            raw != null && JSONObject(raw).optString("theme") == "sun"
        } catch (_: Exception) { false }
        window.setBackgroundDrawable(ColorDrawable(getColor(if (sun) R.color.atcha_world_sun else R.color.atcha_world)))
        if (Build.VERSION.SDK_INT >= 33) {
            splashScreen.setSplashScreenTheme(if (sun) R.style.LaunchTheme_Sun else R.style.LaunchTheme)
        }
    }
}
