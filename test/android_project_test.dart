import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/core/app_version.dart';

/// Настройки Android-проекта, от которых зависят обновление, приватность и безопасность (docs/RELEASE.md).
/// Сам APK проверяет CI (`aapt2 dump badging`, `apksigner verify`).
void main() {
  String read(String p) => File(p).readAsStringSync();

  test('идентификатор постоянный, minSdk для Health Connect, подпись из ключа, правила R8', () {
    final g = read('android/app/build.gradle.kts');
    expect(g, contains('applicationId = "io.github.yrgez.catenna"'));
    expect(g, contains('namespace = "io.github.yrgez.catenna"'));
    expect(g, contains('minSdk = 26'));
    expect(g, contains('CATENNA_KEYSTORE_PATH'));
    expect(g, contains('"proguard-rules.pro"'));
    expect(read('android/app/proguard-rules.pro'), contains('-keep class net.sqlcipher.** { *; }'));
    expect(File('android/app/src/main/kotlin/io/github/yrgez/catenna/MainActivity.kt').existsSync(), isTrue);
  });

  test('манифест: без сети, без системной копии базы, биометрия и Health Connect', () {
    final m = read('android/app/src/main/AndroidManifest.xml');
    expect(m, contains('android.permission.INTERNET" tools:node="remove"'));
    expect(m, contains('android:allowBackup="false"'));
    expect(m, contains('android:dataExtractionRules="@xml/data_extraction_rules"'));
    expect(m, contains('android.permission.USE_BIOMETRIC'));
    for (final p in ['READ_STEPS', 'READ_ACTIVE_CALORIES_BURNED', 'READ_NUTRITION', 'READ_SLEEP', 'READ_WEIGHT']) {
      expect(m, contains('android.permission.health.$p'), reason: p);
    }
    // MainActivity открывается только значком: пояснение Health Connect, отданное ей, запускало второе приложение над той же базой
    final activities = {for (final x in RegExp(r'<activity\s+android:name="\.(\w+)"[\s\S]*?</activity>').allMatches(m)) x[1]!: x[0]!};
    expect(activities.keys, {'MainActivity', 'HealthRationaleActivity'});
    expect('<intent-filter>'.allMatches(activities['MainActivity']!).length, 1);
    expect(activities['HealthRationaleActivity'], contains('androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE'));
    expect(m, contains('android:targetActivity=".HealthRationaleActivity"'));
    expect(m, isNot(contains('android:targetActivity=".MainActivity"')));
    for (final v in ['values', 'values-ru']) {
      expect(read('android/app/src/main/res/$v/strings.xml'), allOf(contains('health_rationale_title'), contains('health_rationale_body')));
    }
    // Skia вместо Impeller: Impeller портит текст на Galaxy S10 (Mali-G76)
    expect(m, contains('android:name="io.flutter.embedding.android.EnableImpeller"\n            android:value="false"'));
    final rules = read('android/app/src/main/res/xml/data_extraction_rules.xml');
    expect('<exclude domain="database"'.allMatches(rules).length, 2); // и облако, и перенос на новый телефон
  });

  test('MainActivity: FlutterFragmentActivity, каналы защиты экрана и конфиденциального буфера', () {
    final a = read('android/app/src/main/kotlin/io/github/yrgez/catenna/MainActivity.kt');
    expect(a, contains('FlutterFragmentActivity()'));
    expect(a, contains('if (!isTaskRoot) finish()')); // второй экран — второй движок над той же базой (проверяет integration_test/files_test.dart)
    expect(a, contains('"catenna/screen_security"')); // как в lib/security/screen_security.dart
    expect(read('lib/security/screen_security.dart'), contains("'catenna/screen_security'"));
    expect(a, contains('"setRecentsHidden"')); // как в lib/security/screen_security.dart
    expect(a, contains('setRecentsScreenshotEnabled'));
    expect(a, contains('"catenna/clipboard"')); // как в lib/security/sensitive_clipboard.dart
    expect(a, contains('EXTRA_IS_SENSITIVE'));
    expect(read('lib/security/sensitive_clipboard.dart'), contains("'catenna/clipboard'"));
    expect(read('android/app/src/main/res/values/styles.xml'), contains('Theme.AppCompat'));
  });

  test('Gradle скачивается только с опубликованной контрольной суммой: подменённый архив не попадёт в сборку с ключом подписи', () {
    final w = read('android/gradle/wrapper/gradle-wrapper.properties');
    expect(w, contains(RegExp(r'^distributionSha256Sum=[0-9a-f]{64}$', multiLine: true)));
  });

  test('SQLCipher закреплён в линии 4.x (в 5.0 другой формат базы), о новых версиях сообщает Dependabot', () {
    expect(read('android/app/build.gradle.kts'), contains(RegExp(r'^    implementation\("net\.zetetic:sqlcipher-android:4\.\d+\.\d+"\)$', multiLine: true)));
    expect(read('.github/dependabot.yml'), allOf(contains('package-ecosystem: gradle'), contains('dependency-name: net.zetetic:sqlcipher-android')));
  });

  test('свой адаптивный значок: три измерения, тематический слой, без PNG Flutter', () {
    expect(read('android/app/src/main/AndroidManifest.xml'), contains('android:icon="@mipmap/ic_launcher"'));
    final icon = read('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml');
    for (final l in ['@drawable/ic_launcher_foreground', '@drawable/ic_launcher_monochrome']) {
      expect(icon, contains(l));
    }
    final fg = read('android/app/src/main/res/drawable/ic_launcher_foreground.xml');
    for (final c in ['#E2704F', '#7E9BFF', '#D8AE4A']) {
      expect(fg, contains(c)); // как AppColors.body / mind / material (dimensionColor)
    }
    expect(File('android/app/src/main/res/mipmap-hdpi/ic_launcher.png').existsSync(), isFalse);
  });

  test('CI собирает закреплённой версией Flutter (переключатель Impeller в новых версиях могут убрать)', () {
    for (final p in ['.github/workflows/ci.yml', '.github/workflows/release.yml']) {
      final w = read(p);
      expect('subosito/flutter-action'.allMatches(w).length, 'flutter-version: 3.50.1'.allMatches(w).length, reason: p);
    }
  });

  test('CI запускает тот самый release APK на Android 12 (Galaxy S10); ключ подписи к этому времени удалён', () {
    final w = read('.github/workflows/ci.yml');
    final build = w.substring(w.indexOf('build-android:'));
    expect(build, allOf(contains('api-level: 31'), contains('release_smoke.sh catenna-*.apk')));
    expect(build.indexOf('rm -f "\$RUNNER_TEMP/catenna.jks"'), inInclusiveRange(build.indexOf('flutter build apk'), build.indexOf('android-emulator-runner')));
    final sh = read('.github/scripts/release_smoke.sh');
    expect(sh, contains('pkg=io.github.yrgez.catenna'));
    // имена, на которые смотрит сценарий, — из кода плагина
    final store = read('packages/local_reminders/android/src/main/java/dev/catenna/local_reminders/ReminderStore.java');
    expect(store, allOf(contains('"catenna_local_reminders"'), contains('"items"')));
    expect(sh, allOf(contains('shared_prefs/catenna_local_reminders.xml'), contains('name="items"')));
  });

  test('Java своих плагинов проверяется в CI, файлы — через настоящие системные окна эмулятора', () {
    final w = read('.github/workflows/ci.yml');
    for (final d in Directory('packages').listSync().whereType<Directory>()) {
      final plugin = d.path.split('/').last;
      expect(w, contains(':$plugin:testDebugUnitTest'), reason: 'у плагина $plugin нет проверки в CI');
      expect(Directory('${d.path}/android/src/test').existsSync(), isTrue);
    }
    expect(w, contains('.github/scripts/device_tests.sh'));
    expect(w, contains('api-level: [31, 34]')); // второй экран поверх системного окна создаёт только Android 12 (Galaxy S10)
    expect(read('.github/scripts/device_tests.sh'), allOf(contains('device_hands.py'), contains('flutter test integration_test')));
    expect(read('.github/scripts/device_hands.py'), contains('PKG = "io.github.yrgez.catenna"'));
  });

  test('напоминания: перезагрузка, обновление и смена часового пояса пересчитывают расписание', () {
    final m = read('packages/local_reminders/android/src/main/AndroidManifest.xml');
    for (final a in ['BOOT_COMPLETED', 'MY_PACKAGE_REPLACED', 'TIMEZONE_CHANGED']) {
      expect(m, contains('android.intent.action.$a'));
    }
    expect(m, contains('android:exported="false"'));
  });

  test('действия CI закреплены хешами коммитов, токен CI — только на чтение (цепочка поставки и ключ подписи)', () {
    final uses = RegExp(r'uses:\s*(\S+)');
    for (final f in Directory('.github/workflows').listSync().whereType<File>().where((f) => f.path.endsWith('.yml'))) {
      for (final m in uses.allMatches(f.readAsStringSync())) {
        expect(m.group(1), matches(RegExp(r'^[\w.-]+/[\w.-]+@[0-9a-f]{40}$')), reason: '${f.path}: действие по тегу можно подменить');
      }
    }
    expect(read('.github/workflows/ci.yml'), contains('permissions:\n  contents: read'));
    expect(read('.github/dependabot.yml'), contains('github-actions')); // обновления хешей — через PR
  });

  test('ключ подписи не попадает в репозиторий', () {
    final ignore = read('android/.gitignore');
    expect(ignore, contains('key.properties'));
    expect(ignore, contains('**/*.jks'));
  });

  test('версия сборки: из CI — версия, номер и коммит; локально — «сборка для разработки»', () {
    expect(appVersionLabel(version: '', build: '', commit: ''), 'сборка для разработки');
    expect(appVersionLabel(version: '1.1.0', build: '412', commit: '4b9e89e609cf368be66'), '1.1.0 (сборка 412) · 4b9e89e');
    expect(appVersionLabel(version: '1.1.0', build: '', commit: ''), '1.1.0');
  });
}
