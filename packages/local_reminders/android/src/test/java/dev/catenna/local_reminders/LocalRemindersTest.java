package dev.catenna.local_reminders;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertNotNull;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertTrue;
import static org.robolectric.Shadows.shadowOf;

import android.app.Activity;
import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.content.Context;
import android.content.Intent;
import android.provider.Settings;

import org.junit.After;
import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.robolectric.Robolectric;
import org.robolectric.RobolectricTestRunner;
import org.robolectric.annotation.Config;
import org.robolectric.shadows.ShadowAlarmManager;

import java.lang.reflect.Proxy;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TimeZone;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

@RunWith(RobolectricTestRunner.class)
@Config(sdk = {31, 34})
public class LocalRemindersTest {
    private final TimeZone zone = TimeZone.getDefault();
    private Activity activity;
    private NotificationManager notifications;
    private AlarmManager alarms;

    @Before
    public void setUp() {
        activity = Robolectric.buildActivity(Activity.class).create().get();
        notifications = (NotificationManager) activity.getSystemService(Context.NOTIFICATION_SERVICE);
        alarms = (AlarmManager) activity.getSystemService(Context.ALARM_SERVICE);
    }

    @After
    public void tearDown() {
        TimeZone.setDefault(zone);
    }

    // ---------- расписание ----------

    @Test
    public void lateReminder_sameDayOrWithinTwoHours() {
        LocalDateTime at = LocalDateTime.of(2026, 11, 18, 21, 0);
        assertTrue(ReminderStore.timely(at, LocalDateTime.of(2026, 11, 18, 23, 59)));
        assertTrue(ReminderStore.timely(at.withHour(0), LocalDateTime.of(2026, 11, 18, 23, 59)));
        assertTrue(ReminderStore.timely(at.withHour(23), LocalDateTime.of(2026, 11, 19, 1, 0)));
        assertFalse(ReminderStore.timely(at.withHour(23), LocalDateTime.of(2026, 11, 19, 1, 1)));
        assertFalse(ReminderStore.timely(at, LocalDateTime.of(2026, 11, 19, 9, 0)));
    }

    @Test
    public void tick_showsMissedToday_dropsOld_armsNext() {
        LocalDateTime today = LocalDateTime.now().toLocalDate().atStartOfDay();
        stored(item(1, today, "сегодня"), item(2, today.minusDays(1), "вчера"), item(3, today.plusDays(3).withHour(21), "позже"), item(4, today.plusDays(2), "раньше"));
        new ReminderReceiver().onReceive(activity, new Intent(Intent.ACTION_BOOT_COMPLETED));
        assertEquals(1, shadowOf(notifications).size());
        assertEquals("сегодня", title(shadowOf(notifications).getNotification(1)));
        assertAlarm(today.plusDays(2));

        new ReminderReceiver().onReceive(activity, new Intent()); // второй раз то же не показывается
        assertEquals(1, shadowOf(notifications).size());
    }

    @Test
    public void timeZoneChange_keepsLocalTime() {
        TimeZone.setDefault(TimeZone.getTimeZone("Asia/Dubai"));
        LocalDateTime at = LocalDateTime.now().toLocalDate().plusDays(3).atTime(21, 0);
        ReminderStore.replaceAll(activity, Collections.singletonList(item(1, at, "вечер")));
        assertAlarm(at);
        TimeZone.setDefault(TimeZone.getTimeZone("Asia/Tokyo"));
        ReminderStore.tick(activity);
        assertAlarm(at);
    }

    @Test
    public void emptyOrDamagedSchedule_leavesNoAlarm() {
        ReminderStore.replaceAll(activity, Collections.singletonList(item(1, LocalDateTime.now().plusDays(1), "x")));
        assertNotNull(alarm());
        ReminderStore.replaceAll(activity, Collections.singletonList(item(1, LocalDateTime.now().minusMinutes(1), "прошедшее")));
        assertNull(alarm());

        prefs("не список");
        ReminderStore.tick(activity);
        assertEquals(0, shadowOf(notifications).size());
        assertNull(alarm());
    }

    @Test
    public void lockScreen_showsNeutralText() {
        ReminderReceiver.show(activity, item(7, LocalDateTime.now(), "Аренда — 45 000 ₽"));
        Notification n = shadowOf(notifications).getNotification(7);
        assertEquals(Notification.VISIBILITY_PRIVATE, n.visibility);
        assertEquals("Catenna", title(n.publicVersion));
        assertFalse(n.publicVersion.extras.toString().contains("45 000"));
    }

    // ---------- канал ----------

    @Test
    public void replaceAll_fromChannel() {
        LocalDateTime at = LocalDateTime.now().plusDays(1).withNano(0);
        Map<String, Object> item = new HashMap<>();
        item.put("id", 5);
        item.put("at", at.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli());
        item.put("title", "t");
        item.put("body", "b");
        assertNull(call("replaceAll", "items", Collections.singletonList(item)));
        assertAlarm(at);
        item.remove("title"); // чего не ждали — ошибка только своим видом, без текста
        item.put("at", "не число");
        assertEquals("schedule: ClassCastException", call("replaceAll", "items", Collections.singletonList(item)));
    }

    @Test
    @Config(sdk = 31)
    public void requestPermission_whenSystemCannotAsk_opensSettingsOnlyFromButton() {
        assertEquals(true, call("requestPermission", "openSettings", true));
        ReminderReceiver.ensureChannel(activity);
        notifications.createNotificationChannel(new NotificationChannel(ReminderReceiver.CHANNEL, "x", NotificationManager.IMPORTANCE_NONE));
        shadowOf(notifications).setNotificationsEnabled(false);
        assertEquals(false, call("requestPermission", "openSettings", false));
        assertNull(shadowOf(activity).getNextStartedActivity());
        assertEquals(false, call("requestPermission", "openSettings", true));
        assertEquals(Settings.ACTION_APP_NOTIFICATION_SETTINGS, shadowOf(activity).getNextStartedActivity().getAction());
    }

    // ---------- вспомогательное ----------

    /** Ответ канала: значение или «код: сообщение». */
    private Object call(String method, String key, Object value) {
        LocalRemindersPlugin plugin = new LocalRemindersPlugin();
        plugin.onAttachedToEngine(new FlutterPlugin.FlutterPluginBinding(activity.getApplicationContext(), null, fake(BinaryMessenger.class), null, null, null, null));
        plugin.onAttachedToActivity(fake(ActivityPluginBinding.class));
        List<Object> answers = new ArrayList<>();
        plugin.onMethodCall(new MethodCall(method, Collections.singletonMap(key, value)), new MethodChannel.Result() {
            @Override
            public void success(Object result) {
                answers.add(result);
            }

            @Override
            public void error(String code, String message, Object details) {
                answers.add(code + ": " + message);
            }

            @Override
            public void notImplemented() {
                throw new AssertionError(method);
            }
        });
        assertEquals("канал отвечает ровно один раз", 1, answers.size());
        return answers.get(0);
    }

    @SuppressWarnings("unchecked")
    private <T> T fake(Class<T> type) {
        return (T) Proxy.newProxyInstance(type.getClassLoader(), new Class<?>[]{type}, (self, method, args) -> method.getName().equals("getActivity") ? activity : null);
    }

    private static ReminderStore.Item item(int id, LocalDateTime at, String title) {
        return new ReminderStore.Item(id, at, title, title);
    }

    private void stored(ReminderStore.Item... items) {
        StringBuilder json = new StringBuilder("[");
        for (ReminderStore.Item it : items) {
            if (json.length() > 1) json.append(',');
            json.append("{\"id\":").append(it.id).append(",\"at\":\"").append(it.at).append("\",\"title\":\"").append(it.title).append("\",\"body\":\"b\"}");
        }
        prefs(json.append(']').toString());
    }

    private void prefs(String json) {
        activity.getSharedPreferences("catenna_local_reminders", Context.MODE_PRIVATE).edit().putString("items", json).commit();
    }

    private static String title(Notification n) {
        return String.valueOf(n.extras.getCharSequence(Notification.EXTRA_TITLE));
    }

    private ShadowAlarmManager.ScheduledAlarm alarm() {
        return shadowOf(alarms).peekNextScheduledAlarm();
    }

    private void assertAlarm(LocalDateTime at) {
        assertEquals(1, shadowOf(alarms).getScheduledAlarms().size());
        assertEquals(at.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli(), alarm().getTriggerAtMs());
    }
}
