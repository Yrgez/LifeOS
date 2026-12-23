package dev.catenna.local_reminders;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/**
 * Будильник напоминаний, перезагрузка, обновление приложения (будильники при них пропадают) и смена часового пояса.
 * Нажатие на уведомление открывает приложение.
 */
public class ReminderReceiver extends BroadcastReceiver {
    static final String CHANNEL = "catenna_reminders";

    static void ensureChannel(Context context) {
        NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm.getNotificationChannel(CHANNEL) == null) {
            NotificationChannel ch = new NotificationChannel(CHANNEL, context.getString(R.string.catenna_reminders_channel), NotificationManager.IMPORTANCE_DEFAULT);
            ch.setDescription(context.getString(R.string.catenna_reminders_channel_description));
            nm.createNotificationChannel(ch);
        }
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        ReminderStore.tick(context);
    }

    static void show(Context context, ReminderStore.Item item) {
        NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        if (!nm.areNotificationsEnabled()) return;
        ensureChannel(context);

        Intent launch = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
        PendingIntent open = launch == null ? null
                : PendingIntent.getActivity(context, item.id, launch, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);

        // на экране блокировки — только нейтральная строка: суммы и заметки видны после разблокировки
        Notification publicVersion = new Notification.Builder(context, CHANNEL)
                .setSmallIcon(R.drawable.ic_catenna_reminder)
                .setContentTitle("Catenna")
                .setContentText(context.getString(R.string.catenna_reminder_public))
                .build();
        Notification.Builder b = new Notification.Builder(context, CHANNEL)
                .setSmallIcon(R.drawable.ic_catenna_reminder)
                .setContentTitle(item.title)
                .setContentText(item.body)
                .setStyle(new Notification.BigTextStyle().bigText(item.body))
                .setAutoCancel(true)
                .setVisibility(Notification.VISIBILITY_PRIVATE)
                .setPublicVersion(publicVersion);
        if (open != null) b.setContentIntent(open);
        try {
            nm.notify(item.id, b.build());
        } catch (SecurityException ignored) {
            // разрешение на уведомления отозвано — молча пропускаем
        }
    }
}
