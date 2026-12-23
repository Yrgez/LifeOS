package dev.catenna.local_reminders;

import android.Manifest;
import android.app.Activity;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;
import android.provider.Settings;

import androidx.annotation.NonNull;

import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityAware;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.PluginRegistry;

/** Локальные напоминания: разрешение на уведомления и замена расписания целиком. */
public class LocalRemindersPlugin implements FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware,
        PluginRegistry.RequestPermissionsResultListener {
    private static final int REQUEST_NOTIFICATIONS = 0x4C06;

    private MethodChannel channel;
    private Context context;
    private ActivityPluginBinding activityBinding;
    private MethodChannel.Result pendingPermission;
    private boolean settingsIfNotAsked;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        channel = new MethodChannel(binding.getBinaryMessenger(), "catenna/local_reminders");
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        channel = null;
    }

    @Override
    public void onAttachedToActivity(@NonNull ActivityPluginBinding binding) {
        activityBinding = binding;
        binding.addRequestPermissionsResultListener(this);
    }

    @Override
    public void onDetachedFromActivityForConfigChanges() {
        onDetachedFromActivity();
    }

    @Override
    public void onReattachedToActivityForConfigChanges(@NonNull ActivityPluginBinding binding) {
        onAttachedToActivity(binding);
    }

    @Override
    public void onDetachedFromActivity() {
        if (activityBinding != null) activityBinding.removeRequestPermissionsResultListener(this);
        activityBinding = null;
    }

    private boolean permitted() {
        if (Build.VERSION.SDK_INT >= 33
                && context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            return false;
        }
        NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        NotificationChannel ch = nm.getNotificationChannel(ReminderReceiver.CHANNEL); // напоминания можно выключить и отдельно
        return nm.areNotificationsEnabled() && (ch == null || ch.getImportance() != NotificationManager.IMPORTANCE_NONE);
    }

    @Override
    @SuppressWarnings("unchecked")
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        switch (call.method) {
            case "permitted":
                result.success(permitted());
                return;
            case "requestPermission":
                requestPermission(result, Boolean.TRUE.equals(call.argument("openSettings")));
                return;
            case "replaceAll":
                try {
                    List<Map<String, Object>> raw = call.argument("items");
                    List<ReminderStore.Item> items = new ArrayList<>();
                    if (raw != null) {
                        for (Map<String, Object> m : raw) {
                            Instant at = Instant.ofEpochMilli(((Number) m.get("at")).longValue());
                            items.add(new ReminderStore.Item(((Number) m.get("id")).intValue(), LocalDateTime.ofInstant(at, ZoneId.systemDefault()),
                                    (String) m.get("title"), (String) m.get("body")));
                        }
                    }
                    ReminderReceiver.ensureChannel(context);
                    ReminderStore.replaceAll(context, items);
                    result.success(null);
                } catch (Exception e) {
                    result.error("schedule", e.getClass().getSimpleName(), null); // текст ошибки попадает в журнал — без личных данных
                }
                return;
            default:
                result.notImplemented();
        }
    }

    /**
     * Спрашивает разрешение. Когда система спросить не может (Android 12 и раньше, канал выключен, отказ «навсегда»),
     * остаются только настройки: с openSettings они и открываются — иначе кнопка «Разрешить» ничего бы не делала.
     */
    private void requestPermission(MethodChannel.Result result, boolean openSettings) {
        Activity activity = activityBinding == null ? null : activityBinding.getActivity();
        if (permitted() || activity == null) {
            result.success(permitted());
            return;
        }
        if (Build.VERSION.SDK_INT < 33 || context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) {
            if (openSettings) openNotificationSettings(activity);
            result.success(false);
            return;
        }
        if (pendingPermission != null) {
            result.error("busy", "Permission request is already open", null);
            return;
        }
        pendingPermission = result;
        settingsIfNotAsked = openSettings && !activity.shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS);
        activity.requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, REQUEST_NOTIFICATIONS);
    }

    private static void openNotificationSettings(Activity activity) {
        try {
            activity.startActivity(new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, activity.getPackageName()));
        } catch (ActivityNotFoundException ignored) {
            // такого экрана нет — остаётся подсказка в приложении: разрешить в настройках Android
        }
    }

    @Override
    public boolean onRequestPermissionsResult(int requestCode, @NonNull String[] permissions, @NonNull int[] grantResults) {
        if (requestCode != REQUEST_NOTIFICATIONS) return false;
        MethodChannel.Result r = pendingPermission;
        pendingPermission = null;
        boolean ok = permitted();
        Activity activity = activityBinding == null ? null : activityBinding.getActivity();
        // отказ без вопроса: система больше не показывает окно (после первого отказа в окне подсказка уже положена)
        if (!ok && settingsIfNotAsked && activity != null && !activity.shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS)) {
            openNotificationSettings(activity);
        }
        if (r != null) r.success(ok);
        return true;
    }
}
