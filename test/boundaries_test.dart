import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Границы областей: какой файл операций (`lib/state/**`) какие данные меняет — с учётом вызовов операций
/// других файлов. Карта ниже — документация связей между областями: межобластная запись в ней всегда с причиной.
/// Новая запись в чужую область (или исчезнувшая) роняет тест: связь либо осознанно вносится в карту,
/// либо изменение переносится в операцию своей области. Производное (`_syncDerived` при каждом `_commit`) —
/// отдельная строка: оно общее для всех операций.
///
/// Разбор статический: прямые записи в `_d.<коллекция>`, записи через локальные переменные и переменные цикла
/// (`final g = _goal(id); g.title = …`, `for (final n in _d.graphNodes) n.label = …`) и через функции поиска.
/// `*` — замена данных целиком (`_d = …`).
const _allowed = <String, Set<String>>{
  // ядро: загрузка, смена дня (снимки, обнуление «сегодня»), повторяющиеся операции и автосинхронизация здоровья
  // при запуске и возврате — оно вызывает операции областей, поэтому меняет многое; замена данных — загрузка и сброс хранилища
  'app_controller.dart': {
    '*', 'activeCalories', 'dailySteps', 'events', 'goals', 'graphNodes', 'healthEnabled', 'lastDay', 'lastHealthSyncMs', //
    'netWorth', 'proteinGrams', 'recurring', 'snapshots', 'transactions', 'weights',
  },
  // восстановление из копии заменяет данные целиком, затем — смена дня и повторяющиеся операции (как при загрузке)
  'backup_ops.dart': {'*', 'activeCalories', 'dailySteps', 'lastDay', 'netWorth', 'proteinGrams', 'recurring', 'snapshots', 'transactions'},
  // оплата счёта по желанию создаёт операцию расхода (и меняет капитал); отмена оплаты её убирает — и её сумму из события
  'bill_ops.dart': {'bills', 'events', 'netWorth', 'transactions'},
  // тело; ручной ввод шагов и калорий пишет «сегодня» и снимок дня; удалённый замер Health Connect запоминается, чтобы не вернулся
  'body_ops.dart': {
    'activeCalories', 'bodyGoal', 'dailySteps', 'heightCm', 'muscles', 'proteinGrams', 'removedHealthWeights', 'snapshots', 'weights', 'workoutSets', //
  },
  // применение правил разбора меняет категорию уже загруженных операций, а с ней — события этих операций и капитал,
  // если расход оказался переводом себе или наоборот
  'category_ops.dart': {'categories', 'events', 'importRules', 'netWorth', 'transactions'},
  'checkin_ops.dart': {'checkIns'},
  // обзор недели может сменить статусы процессов
  'event_ops.dart': {'events', 'processes'},
  // деньги; правка операции дописывает новую версию связанного с ней события (одна правда о деньгах);
  // снимки — только капитал: исправление опечатки за прошедший день и дни, посчитанные при ушедших вперёд часах
  'finance_ops.dart': {
    'accounts', 'budgets', 'events', 'imports', 'monthlyExpense', 'monthlyIncome', 'netWorth', 'recurring', 'salaryHistory', //
    'snapshots', 'transactions',
  },
  // достигнутая цель — веха в журнале событий; удаление цели снимает её с событий
  'goal_ops.dart': {'events', 'goals'},
  'graph_ops.dart': {'graphEdges', 'graphNodes'},
  // Health Connect: «сегодня», снимки прошлых дней (шаги, калории, сон) и вес с источником health
  'health_ops.dart': {
    'activeCalories', 'dailySteps', 'healthEnabled', 'lastHealthSyncMs', 'proteinGrams', 'snapshots', 'weights', //
  },
  'process_ops.dart': {'experiments', 'processes'},
  'section_ops.dart': {'hiddenSections'},
  // настройки; знакомство задаёт стартовые капитал и план; сброс заменяет данные целиком
  'settings_ops.dart': {
    '*', 'currency', 'language', 'monthlyExpense', 'monthlyIncome', 'netWorth', 'onboardingDone', 'proteinGoal', 'stepsGoal', //
    'userName',
  },
  // «Сделано» — событие журнала
  'task_ops.dart': {'events', 'tasks'},
  'reminders.dart': {},
};

/// Производное при каждом изменении: снимок дня, вехи и отметки целей, подписи узлов графа из связанных сущностей.
const _derived = {'events', 'goals', 'graphNodes', 'snapshots'};

/// Вызовы, которые не переносят записи вызывающему: общий цикл изменения и сохранения.
const _shared = {'_commit', '_syncDerived', '_notify', '_scheduleSave', 'load', 'flush'};

/// Функции поиска, возвращающие хранимый объект: изменение результата — изменение коллекции.
const _lookups = {
  'eventById': 'events', 'billById': 'bills', 'taskById': 'tasks', 'processById': 'processes', 'experimentById': 'experiments', //
  'nodeById': 'graphNodes', '_goal': 'goals', 'lastSetFor': 'workoutSets',
};

const _mut = r'(?:add|addAll|insert|insertAll|remove|removeAt|removeLast|removeWhere|removeRange|retainWhere|clear|sort|putIfAbsent|update|updateAll|setAll|fillRange)';

/// Члены класса (методы, геттеры) — по строкам с отступом 2, начинающимся с буквы, `_`, `@` или `/`.
List<String> _members(String src) => src.split(RegExp(r'\n(?=  [A-Za-z_@/])'));

Set<String> _directWrites(String s) {
  final w = <String>{};
  void add(Iterable<RegExpMatch> ms) => w.addAll(ms.map((m) => m.group(1)!));
  add(RegExp(r'_d\.(\w+)\s*(?:\[[^\]]*\]\s*)?(?:=(?!=)|\+=|-=|\?\?=)').allMatches(s));
  add(RegExp(r'_d\.(\w+)\s*\.\.?' + _mut + r'\b').allMatches(s));
  add(RegExp(r'_d\.(\w+)\s*\n\s*\.\.' + _mut + r'\b').allMatches(s));
  add(RegExp(r'insertSorted\(_d\.(\w+)').allMatches(s));
  if (RegExp(r'\b_d\s*=(?!=)').hasMatch(s)) w.add('*');

  final alias = <String, String>{};
  for (final m in RegExp(r'(?:final|var|late final)\s+(?:\w+\??\s+)?(\w+)\s*=\s*_d\.(\w+)\b').allMatches(s)) {
    alias[m.group(1)!] = m.group(2)!;
  }
  for (final m in RegExp(r'for\s*\(\s*final\s+(?:\w+\s+)?(\w+)\s+in\s+_d\.(\w+)').allMatches(s)) {
    alias[m.group(1)!] = m.group(2)!;
  }
  for (final m in RegExp(r'(?:final|var)\s+(\w+)\s*=\s*(\w+)\(').allMatches(s)) {
    if (_lookups[m.group(2)] case final coll?) alias[m.group(1)!] = coll;
  }
  alias.forEach((a, coll) {
    final field = RegExp(r'\b' + a + r'\s*(?:\n\s*)?\.\.?\s*\w+\s*(?:\[[^\]]*\]\s*)?(?:=(?!=)|\+=|-=)');
    final list = RegExp(r'\b' + a + r'\.\w+\s*\.\.?' + _mut + r'\b');
    if (field.hasMatch(s) || list.hasMatch(s)) w.add(coll);
  });
  return w;
}

class _Member {
  final String file;
  final Set<String> writes;
  final Set<String> calls;
  _Member(this.file, this.writes, this.calls);
}

void main() {
  final members = <String, List<_Member>>{};
  final byFile = <String, List<String>>{};
  final name = RegExp(r'^  (?:static\s+)?(?:(?:Future|List|Map|Set|Iterable)<[^\n]*?>\??\s+|[\w?]+\s+)?(?:get\s+)?(_?\w+)\s*(?:\(|=>|\{|<)');
  for (final f in Directory('lib/state').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
    final file = f.uri.pathSegments.last;
    byFile[file] = [];
    for (final chunk in _members(f.readAsStringSync())) {
      final first = chunk.trimLeft().split('\n').first;
      final m = name.firstMatch('  $first');
      if (m == null || first.startsWith('//') || first.startsWith('@')) continue;
      final n = m.group(1)!;
      if (const {'get', 'set', 'final', 'const', 'static', 'void', 'return', 'if', 'for'}.contains(n)) continue;
      final calls = {for (final c in RegExp(r'\b(_?\w+)\s*\(').allMatches(chunk)) c.group(1)!};
      (members[n] ??= []).add(_Member(file, _directWrites(chunk), calls));
      byFile[file]!.add(n);
    }
  }

  final memo = <String, Set<String>>{};
  Set<String> writes(String n, [Set<String> stack = const {}]) {
    if (memo[n] case final w?) return w;
    if (stack.contains(n)) return const {};
    final w = <String>{};
    for (final m in members[n] ?? const <_Member>[]) {
      w.addAll(m.writes);
      for (final c in m.calls) {
        if (c != n && !_shared.contains(c) && members.containsKey(c)) w.addAll(writes(c, {...stack, n}));
      }
    }
    return memo[n] = w;
  }

  test('разбор находит известные записи (проверка самого разбора)', () {
    expect(writes('logWorkout'), containsAll(['workoutSets', 'muscles']));
    expect(writes('completeTask'), containsAll(['tasks', 'events'])); // через операцию событий
    expect(writes('updateTransaction'), containsAll(['transactions', 'events']));
    expect(writes('payBill'), containsAll(['bills', 'transactions']));
    expect(writes('setProcessStatus'), {'processes'});
  });

  test('производное при каждом изменении — только снимки, цели и их вехи, подписи узлов', () {
    expect(writes('_syncDerived'), _derived);
  });

  test('каждый файл меняет только то, что записано в карте границ', () {
    expect(byFile.keys.toSet(), _allowed.keys.toSet(), reason: 'новый файл в lib/state — добавьте его в карту границ');
    final problems = <String>[];
    for (final MapEntry(key: file, value: names) in byFile.entries) {
      final actual = <String>{for (final n in names) ...writes(n)};
      final allowed = _allowed[file]!;
      for (final coll in actual.difference(allowed)) {
        final via = [for (final n in names) if (writes(n).contains(coll)) n];
        problems.add('$file теперь меняет «$coll» (через: ${via.join(', ')}) — осознанная связь областей? Внесите в карту '
            'с причиной; иначе перенесите изменение в операцию своей области.');
      }
      for (final coll in allowed.difference(actual)) {
        problems.add('$file больше не меняет «$coll» — уберите из карты границ.');
      }
    }
    expect(problems, isEmpty);
  });

  test('интерфейс не меняет данные мимо контроллера: ни полей моделей, ни коллекций', () {
    // присваивание поля чужому объекту (кроме полей ввода: text, value, selection) и изменение коллекции контроллера
    final field = RegExp(r'\b([a-z_]\w*)\.([a-z]\w*)\s*(?:=(?![=>])|\+=|-=)');
    final collection = RegExp(r'\b(?:c|controller|widget\.controller)\.\w+\.(?:add|addAll|insert|remove|removeAt|removeWhere|removeLast|clear|sort|shuffle)\(');
    final problems = <String>[];
    for (final f in Directory('lib/ui').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = lines[i].replaceFirst(RegExp(r'//.*'), '');
        for (final m in field.allMatches(code)) {
          if (m.group(1) == 'this' || const {'text', 'value', 'selection'}.contains(m.group(2))) continue;
          problems.add('${f.path}:${i + 1}: ${code.trim()}');
        }
        if (collection.hasMatch(code)) problems.add('${f.path}:${i + 1}: ${code.trim()}');
      }
    }
    expect(problems, isEmpty, reason: 'данные меняются только операциями AppController (внутри _commit)');
  });

  test('слои: логика, модели, данные и состояние — без интерфейса', () {
    // допускаются dart:ui (типы-значения Offset), flutter/foundation и flutter/services (каналы плагинов);
    // подписи через tr — осознанный компромисс (CLAUDE.md). Нельзя: виджеты, иконки, цвета темы, файлы lib/ui.
    final ui = RegExp(r'''^import\s+'(package:material_ui/|package:flutter/(material|widgets|cupertino|painting|rendering)\.dart|package:catenna/ui/|(\.\./)+ui/)''',
        multiLine: true);
    final problems = <String>[];
    for (final dir in ['lib/core', 'lib/models', 'lib/data', 'lib/state']) {
      for (final f in Directory(dir).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
        for (final m in ui.allMatches(f.readAsStringSync())) {
          problems.add('${f.path}: ${m.group(0)}');
        }
      }
    }
    expect(problems, isEmpty);
  });
}

