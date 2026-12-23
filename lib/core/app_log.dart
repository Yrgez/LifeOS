import 'dart:io';

import 'package:flutter/foundation.dart';

/// Уровень записи журнала диагностики.
enum LogLevel {
  /// Ожидаемый ход событий, по которому восстанавливается сценарий: запуск, загрузка, синхронизация, копия.
  info('I'),

  /// Отклонение от сценария без потери данных: операция отклонена, нет разрешения, предел журнала,
  /// подстановка запасного значения, пропущенная битая запись.
  warn('W'),

  /// Сбой: исключение, данные не прочитаны или не записаны, запись запрещена.
  error('E');

  final String code;
  const LogLevel(this.code);
}

/// Журнал диагностики. Пишется ПО-АНГЛИЙСКИ (одним языком, независимо от языка интерфейса — записи разных
/// сеансов сравнимы) и только на устройстве: в памяти и в файле рядом с базой, переживает перезапуск и падение.
///
/// Строка: `время уровень [область] сообщение · ключ=значение …`; у ошибки — тип и текст исключения и
/// верхние кадры стека. ЛИЧНЫХ ДАННЫХ НЕТ: только id, счётчики, коды и длительности — ни названий, ни заметок,
/// ни сумм, ни имён (журнал копируют, чтобы показать). Тексты исключений обрезаются, у `FormatException`
/// исходный фрагмент данных не пишется. Проверяет `test/diagnostics_test.dart`.
///
/// Области: app (запуск, жизненный цикл, необработанные ошибки), storage, data (операции контроллера),
/// health, backup, reminders, lock, crypto, import, ui.
class AppLog {
  static const _memoryLines = 500;
  static const _maxFileBytes = 512 * 1024; // по достижении файл ужимается до последней половины
  static const _stackFrames = 12;

  static final List<String> _buffer = [];
  static File? _file;
  static int _warnings = 0;
  static int _errors = 0;

  /// Дублировать записи в консоль (debugPrint). В release-сборке выключено (консоль — это logcat устройства:
  /// журнал и так в файле), в тестах — тоже, иначе отчёт тонет в записях.
  static bool echo = !kReleaseMode;

  /// Последние записи этого запуска (и прошлых — после [attachFile]), новые в конце.
  static List<String> get recent => List.unmodifiable(_buffer);

  /// Отклонений и сбоев с начала запуска — для подписи в настройках.
  static int get warnings => _warnings;
  static int get errors => _errors;

  /// Только для тестов: начать с чистого журнала без файла.
  @visibleForTesting
  static void reset() {
    _buffer.clear();
    _file = null;
    _warnings = 0;
    _errors = 0;
  }

  static void i(String area, String message, [Map<String, Object?> fields = const {}]) => _write(LogLevel.info, area, message, fields);

  static void w(String area, String message, [Map<String, Object?> fields = const {}]) => _write(LogLevel.warn, area, message, fields);

  static void e(String area, String message, [Object? error, StackTrace? stack, Map<String, Object?> fields = const {}]) =>
      _write(LogLevel.error, area, message, fields, error, stack);

  /// Подключает файл журнала: прошлые записи подтягиваются в память (видно, что было до падения или перезапуска),
  /// записи, сделанные до подключения, дописываются. Слишком большой файл ужимается до последней половины.
  /// Сбой файла не мешает работе: журнал остаётся в памяти.
  static void attachFile(String path) {
    try {
      final f = File(path);
      if (f.existsSync()) {
        var text = f.readAsStringSync();
        if (text.length > _maxFileBytes) {
          text = text.substring(text.length - _maxFileBytes ~/ 2);
          text = text.substring(text.indexOf('\n') + 1); // без обрезанной первой строки
          f.writeAsStringSync(text);
        }
        final previous = text.split('\n').where((l) => l.isNotEmpty).toList();
        final pending = List.of(_buffer);
        _buffer
          ..clear()
          ..addAll(previous.length > _memoryLines ? previous.sublist(previous.length - _memoryLines) : previous)
          ..addAll(pending);
        _trimMemory();
        if (pending.isNotEmpty) f.writeAsStringSync('${pending.join('\n')}\n', mode: FileMode.append);
      } else {
        f.writeAsStringSync(_buffer.isEmpty ? '' : '${_buffer.join('\n')}\n');
      }
      _file = f;
    } catch (e) {
      _file = null;
      _write(LogLevel.error, 'app', 'diagnostics file unavailable, keeping the log in memory only', {'error': e.runtimeType});
    }
  }

  /// Весь журнал одним текстом (для копирования и сохранения файлом).
  static String export() => '${_buffer.join('\n')}\n';

  /// Очистить журнал (и файл). Сама очистка записывается — видно, откуда начинается журнал.
  static void clear() {
    _buffer.clear();
    _warnings = 0;
    _errors = 0;
    try {
      _file?.writeAsStringSync('');
    } catch (_) {
      _file = null;
    }
    i('app', 'diagnostic log cleared');
  }

  static void _write(LogLevel level, String area, String message, Map<String, Object?> fields, [Object? error, StackTrace? stack]) {
    if (level == LogLevel.warn) _warnings++;
    if (level == LogLevel.error) _errors++;
    final b = StringBuffer()
      ..write(_timestamp(DateTime.now()))
      ..write(' ')
      ..write(level.code)
      ..write(' [')
      ..write(area)
      ..write('] ')
      ..write(message);
    final parts = [
      for (final e in fields.entries) '${e.key}=${_value(e.value)}',
      if (error != null) 'error=${describeError(error)}',
    ];
    if (parts.isNotEmpty) b.write(' · ${parts.join(' ')}');
    final lines = [b.toString()];
    if (stack != null) {
      final frames = stack.toString().split('\n').where((l) => l.trim().isNotEmpty).take(_stackFrames);
      lines.addAll(frames.map((f) => '    $f'));
    }
    _buffer.addAll(lines);
    _trimMemory();
    if (echo) lines.forEach(debugPrint);
    final f = _file;
    if (f != null) {
      try {
        f.writeAsStringSync('${lines.join('\n')}\n', mode: FileMode.append, flush: level == LogLevel.error);
      } catch (_) {
        _file = null; // диск недоступен: дальше — только память, без повторных попыток на каждой записи
      }
    }
  }

  static void _trimMemory() {
    if (_buffer.length > _memoryLines) _buffer.removeRange(0, _buffer.length - _memoryLines);
  }

  // Адреса файлов вне приложения: имена папок и файлов выбирал человек. До кавычки, «: » или конца текста — в именах бывают пробелы.
  static final _userPath = RegExp(r"""(?:(?:content|file)://|/storage/|/sdcard/)[^'"]*?(?=['"]|: |$)""");

  // Ошибка базы несёт и значения записи: «… sql 'INSERT …' args [имя, сумма]» (sqflite), «…, parameters: …» (sqlite3).
  // Запрос полезен, а значения — это сами данные человека: отрезаются до конца текста.
  static final _sqlValues = RegExp(r'(?: args \[|,? parameters: |, arguments: \[).*$');

  /// Ошибка без личных данных: тип и сообщение, обрезанное до 300 знаков. У FormatException — только сообщение
  /// (исходный фрагмент — это сами данные человека); значения записей и пути к файлам человека скрыты.
  static String describeError(Object error) {
    final text = switch (error) {
      FormatException(:final message) => 'FormatException: $message',
      _ => error.toString(),
    };
    final oneLine = text.replaceAll(RegExp(r'\s+'), ' ').trim().replaceAll(_sqlValues, ' <values>').replaceAll(_userPath, '<path>');
    return oneLine.length > 300 ? '${oneLine.substring(0, 300)}…' : oneLine;
  }

  static String _value(Object? v) {
    final s = switch (v) {
      null => 'null',
      Duration d => '${d.inMilliseconds}ms',
      DateTime t => _timestamp(t),
      Iterable<Object?> it => '[${it.join(',')}]',
      _ => v.toString(),
    };
    return s.contains(' ') ? '"$s"' : s;
  }

  /// Местное время с поправкой к UTC: записи с разных дней и поясов однозначны.
  static String _timestamp(DateTime t) {
    final off = t.timeZoneOffset;
    final sign = off.isNegative ? '-' : '+';
    final h = off.inHours.abs().toString().padLeft(2, '0');
    final m = (off.inMinutes.abs() % 60).toString().padLeft(2, '0');
    return '${t.toIso8601String()}$sign$h:$m';
  }
}
