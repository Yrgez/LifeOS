package io.github.yrgez.catenna

import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import android.os.PersistableBundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity — нужна для системного окна биометрии (local_auth) и запроса разрешений Health Connect.
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Поверх открытого системного окна (выбор файла, разрешения) уведомление, а иногда и значок создаёт второй экран
        // приложения: два движка над одной базой затирали бы правки друг друга. Второй закрывается раньше, чем в нём
        // запустится Dart (это происходит в onStart), и человек остаётся там, где был.
        if (!isTaskRoot) finish()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // «Скрывать содержимое»: FLAG_SECURE — без миниатюры в недавних, скриншотов и записи экрана
        // (lib/security/screen_security.dart)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "catenna/screen_security")
            .setMethodCallHandler { call, result ->
                if (call.method == "setSecure") {
                    val secure = call.arguments as? Boolean ?: false
                    if (secure) {
                        window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                } else if (call.method == "setRecentsHidden") {
                    // при включённой блокировке — без миниатюры в недавних (Android 13+); скриншоты не запрещаются
                    val hidden = call.arguments as? Boolean ?: false
                    if (Build.VERSION.SDK_INT >= 33) setRecentsScreenshotEnabled(!hidden)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        // Личные данные в буфер обмена с пометкой «конфиденциально» (Android 13+): без превью и истории клавиатуры
        // (lib/security/sensitive_clipboard.dart). До Android 13 пометки нет — копируется как обычно.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "catenna/clipboard")
            .setMethodCallHandler { call, result ->
                if (call.method == "copySensitive") {
                    val text = call.argument<String>("text") ?: ""
                    try {
                        val clip = ClipData.newPlainText("Catenna", text)
                        if (Build.VERSION.SDK_INT >= 33) {
                            clip.description.extras = PersistableBundle().apply { putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true) }
                        }
                        (getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager).setPrimaryClip(clip)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("clipboard", e.javaClass.simpleName, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
