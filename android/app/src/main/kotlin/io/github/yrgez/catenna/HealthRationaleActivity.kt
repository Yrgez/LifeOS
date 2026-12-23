package io.github.yrgez.catenna

import android.app.Activity
import android.graphics.Color
import android.os.Bundle
import android.util.TypedValue
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/**
 * Пояснение, зачем нужны данные Health Connect: его открывает ссылка о конфиденциальности в окне разрешений.
 * Отдельный экран без Flutter: если отдать эту ссылку MainActivity, поверх окна разрешений запустится второе приложение
 * над той же базой, и правки в двух окнах затрут друг друга.
 */
class HealthRationaleActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        fun text(res: Int, sp: Float) = TextView(this).apply {
            setText(res)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, sp)
            setTextColor(Color.WHITE)
        }
        val pad = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, 24f, resources.displayMetrics).toInt()
        val column = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(pad, pad, pad, pad)
            addView(text(R.string.health_rationale_title, 22f))
            addView(text(R.string.health_rationale_body, 16f).apply { setPadding(0, pad / 2, 0, 0) })
        }
        setContentView(ScrollView(this).apply {
            fitsSystemWindows = true // Android 15+: содержимое не заходит под системные панели
            addView(column, MATCH_PARENT, WRAP_CONTENT)
        })
    }
}
