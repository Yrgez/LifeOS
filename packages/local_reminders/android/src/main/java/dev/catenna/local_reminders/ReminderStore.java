package dev.catenna.local_reminders;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.time.Duration;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;

/**
 * Расписание напоминаний: хранится в SharedPreferences плагина, в системе стоит один будильник — на ближайшее
 * (AlarmManager.setAndAllowWhileIdle — без разрешения на точные будильники). Сработал он, телефон перезагрузили или
 * сменился часовой пояс — действие одно, {@link #tick}: показать наступившее и поставить следующий.
 *
 * Время — местное («21:00»), а не миг: после перелёта напоминание придёт в 21:00 по новому поясу.
 */
final class ReminderStore {
    private static final String PREFS = "catenna_local_reminders";
    private static final String KEY = "items";

    /** Опоздавшее (телефон был выключен или спал) показывается в тот же день или не позже этого срока: «сегодня срок оплаты» назавтра — неправда. */
    private static final Duration MAX_DELAY = Duration.ofHours(2);

    static final class Item {
        final int id;
        final LocalDateTime at;
        final String title;
        final String body;

        Item(int id, LocalDateTime at, String title, String body) {
            this.id = id;
            this.at = at;
            this.title = title;
            this.body = body;
        }
    }

    private ReminderStore() {
    }

    private static List<Item> load(Context context) {
        List<Item> out = new ArrayList<>();
        String raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, "[]");
        try {
            JSONArray a = new JSONArray(raw);
            for (int i = 0; i < a.length(); i++) {
                JSONObject o = a.getJSONObject(i);
                out.add(new Item(o.getInt("id"), LocalDateTime.parse(o.getString("at")), o.getString("title"), o.getString("body")));
            }
        } catch (Exception ignored) {
            // повреждённое расписание просто не восстанавливается — приложение поставит новое при открытии
        }
        return out;
    }

    private static void save(Context context, List<Item> items) {
        JSONArray a = new JSONArray();
        try {
            for (Item it : items) {
                a.put(new JSONObject().put("id", it.id).put("at", it.at.toString()).put("title", it.title).put("body", it.body));
            }
        } catch (JSONException e) {
            throw new IllegalStateException(e); // строки и числа JSON принимает всегда
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, a.toString()).apply();
    }

    static boolean timely(LocalDateTime at, LocalDateTime now) {
        return at.toLocalDate().equals(now.toLocalDate()) || Duration.between(at, now).compareTo(MAX_DELAY) <= 0;
    }

    private static void armNext(Context context, List<Item> items) {
        AlarmManager am = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        PendingIntent alarm = PendingIntent.getBroadcast(context, 0, new Intent(context, ReminderReceiver.class),
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        LocalDateTime next = null;
        for (Item it : items) {
            if (next == null || it.at.isBefore(next)) next = it.at;
        }
        if (next == null) {
            am.cancel(alarm);
        } else {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli(), alarm);
        }
    }

    /** Заменяет расписание новым (только будущие напоминания). */
    static void replaceAll(Context context, List<Item> items) {
        LocalDateTime now = LocalDateTime.now();
        List<Item> future = new ArrayList<>();
        for (Item it : items) {
            if (it.at.isAfter(now)) future.add(it);
        }
        save(context, future);
        armNext(context, future);
    }

    /** Показывает наступившее, остальное оставляет и ставит будильник на ближайшее. */
    static void tick(Context context) {
        LocalDateTime now = LocalDateTime.now();
        List<Item> left = new ArrayList<>();
        for (Item it : load(context)) {
            if (it.at.isAfter(now)) {
                left.add(it);
            } else if (timely(it.at, now)) {
                ReminderReceiver.show(context, it);
            }
        }
        save(context, left);
        armNext(context, left);
    }
}
