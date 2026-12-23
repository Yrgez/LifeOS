# Подключение Health Connect (Android)

Catenna читает из Health Connect **шаги**, **активные калории**, **белок** (из записей питания), **сон** и **вес**.
Samsung Health, часы и другие приложения записывают данные туда же (в Samsung Health включите обмен
с Health Connect в его настройках, в том числе запись питания).

> Весь платформенный код — в `lib/data/health_connect_source.dart` (плагин `health: ^12.0.0`).
> Остальное приложение зависит только от интерфейса `HealthDataSource`.
> Шаги ниже собраны по README плагина и документации Health Connect; сверьте их с README
> установленной версии плагина — требования Android меняются между релизами.

## Где это настроено
Android-проект хранится в репозитории (`android/`), настройки из разделов 1–3 в нём уже сделаны
(`test/android_project_test.dart` проверяет их). Разделы ниже — пояснение, что и зачем; вручную ничего делать не нужно.
Сборка и подпись — [`RELEASE.md`](RELEASE.md).

## 1. `android/app/build.gradle(.kts)`
- `minSdk` — не ниже **26** (Android 8.0).
- `compileSdk` — **35 или выше** (требует библиотека Health Connect; в CI ставится 36 для всех плагинов).

## 2. `MainActivity` — наследник `FlutterFragmentActivity`
```kotlin
package io.github.yrgez.catenna

import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity()
```

## 3. `android/app/src/main/AndroidManifest.xml`
Разрешения (внутри `<manifest>`):
```xml
<uses-permission android:name="android.permission.health.READ_STEPS"/>
<uses-permission android:name="android.permission.health.READ_ACTIVE_CALORIES_BURNED"/>
<uses-permission android:name="android.permission.health.READ_NUTRITION"/>
<!-- сон и вес (необязательно: без них шаги и калории работают) -->
<uses-permission android:name="android.permission.health.READ_SLEEP"/>
<uses-permission android:name="android.permission.health.READ_WEIGHT"/>
```
Проверка наличия Health Connect (внутри `<manifest>`):
```xml
<queries>
    <package android:name="com.google.android.apps.healthdata" />
</queries>
```
Экран с пояснением разрешений — отдельный, без Flutter (`HealthRationaleActivity.kt`, тексты — `res/values*/strings.xml`).
Отдавать эту ссылку `MainActivity` нельзя: Health Connect запустил бы поверх себя вторую копию приложения над той же базой,
и правки в двух окнах затирали бы друг друга.
```xml
<activity android:name=".HealthRationaleActivity" android:exported="true" android:theme="@style/NormalTheme">
    <intent-filter>
        <action android:name="androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE" />
    </intent-filter>
</activity>
```
Для Android 14+ (просмотр использования разрешений) рядом с `<activity>`:
```xml
<activity-alias
    android:name="ViewPermissionUsageActivity"
    android:exported="true"
    android:targetActivity=".HealthRationaleActivity"
    android:permission="android.permission.START_VIEW_PERMISSION_USAGE">
    <intent-filter>
        <action android:name="android.intent.action.VIEW_PERMISSION_USAGE" />
        <category android:name="android.intent.category.HEALTH_PERMISSIONS" />
    </intent-filter>
</activity-alias>
```

## 4. Проверка
1. Установите приложение **Health Connect** из Google Play, если его нет (на Android 13 и ниже оно не встроено;
   встроено с Android 14). Запускайте на **реальном устройстве**.
2. «Сегодня» → плитка шагов → карточка «Здоровье и активность» → ⟳ (или Настройки → Health Connect → «Подключить»)
   → системные запросы разрешений → «Разрешить». Запросов три: шаги и калории; питание (белок); сон и вес.
   Читается то, что разрешено: достаточно шагов или калорий, отказ в остальном не мешает.
3. Если данных нет, откройте Health Connect → «Доступ приложений» и убедитесь, что Samsung Health/другое
   приложение записывает данные, а Catenna имеет доступ к шагам, калориям, питанию, сну и весу.
   Что именно пришло, видно в журнале диагностики (Настройки → «Журнал диагностики», область `[health]`).
4. Если подключали раньше (до появления белка, сна и веса), отключите синхронизацию в настройках и подключите снова,
   чтобы выдать новые разрешения.

## Что делает синхронизация
- Читает последние 7 дней: шаги (агрегат платформы за полные сутки, без двойного учёта источников) и активные
  калории. Калории пишет каждое приложение само, поэтому они не складываются: за день берётся приложение с наибольшей суммой.
- Белок: суммируется по записям питания за сегодня. Если значение больше нуля, оно заменяет введённый вручную
  белок за сегодня; нулевое или отсутствующее ручной ввод не трогает. Истории белка нет.
- Сон: сеансы относятся ко дню пробуждения и записываются в снимок дня; ночь, записанная и часами, и телефоном, считается
  один раз (объединение отрезков). Вес: последний замер дня с его настоящим временем — запись с источником Health Connect
  (ручные замеры не трогаются, видны оба); удалённый вами замер синхронизация не возвращает.
- Обновляет «сегодня» и недельные графики. Если источник не вернул значение за день — старое не затирается. Ноль шагов от
  плагина значит «записей нет» (запись в Health Connect — не меньше одного шага) и тоже ничего не затирает.
- Приложение-источник плагин называет в `sourceName`; `sourceId` на Android всегда пустой. Сбой чтения записей (калории, сон,
  вес, белок) плагин скрывает и отдаёт пустой список — в журнале это честно названо «записей нет или не прочитались».
- Автосинхронизация при запуске и возврате в приложение, не чаще раза в 2 минуты. «Отключить» выключает её
  (разрешение в системе остаётся — отозвать его можно в Health Connect).
- iOS (HealthKit) сознательно не подключён: чтение разрешений там скрыто системой и требует отдельной логики.
