import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart' show debugPrint;

import '../core/palette.dart';
import '../core/currency.dart';
import '../core/finance_categories.dart' show kTransferIn, kTransferOut;
import '../core/utils.dart';
import '../l10n/l10n.dart';
import 'day_snapshot.dart' show dayFromKey, isValidDayKey;

// ---------------- безопасный разбор JSON ----------------

const int _maxMs = 8640000000000000; // предел DateTime.fromMillisecondsSinceEpoch

String? _id(Object? v) => v is String && v.trim().isNotEmpty ? v : null;
double? _d(Object? v) => v is num && v.isFinite ? v.toDouble() : null;
int? _i(Object? v) => v is num && v.isFinite ? v.toInt() : null;

DateTime? _dt(Object? v) {
  final ms = _i(v);
  if (ms == null || ms.abs() > _maxMs) return null;
  return DateTime.fromMillisecondsSinceEpoch(ms);
}

/// Разбирает список записей: битые (null или исключение) пропускает и сообщает в [onSkip].
/// В загрузчике передайте `onSkip: AppLog.<ваш метод записи>`; по умолчанию — debugPrint.
List<T> parseList<T>(
  Object? raw,
  T? Function(Map<String, dynamic>) parse,
  String tag, {
  void Function(String)? onSkip,
}) {
  final log = onSkip ?? (m) => debugPrint(m);
  final out = <T>[];
  if (raw is! List) {
    if (raw != null) log('parse[$tag]: expected a list, got ${raw.runtimeType}');
    return out;
  }
  for (var i = 0; i < raw.length; i++) {
    T? v;
    try {
      final e = raw[i];
      v = e is Map ? parse(Map<String, dynamic>.from(e)) : null;
    } catch (err) {
      log('parse[$tag]: record #$i skipped · error=${err.runtimeType}'); // без текста: в нём бывают сами данные
      continue;
    }
    if (v == null) {
      log('parse[$tag]: record #$i skipped (invalid)');
    } else {
      out.add(v);
    }
  }
  return out;
}

/// Связи: отбрасывает петли, дубли и (если передан [nodeIds]) связи с несуществующими узлами.
/// Для «Связаны» направление не важно (A–B == B–A), для направленных учитывается.
List<GraphEdge> parseEdges(Object? raw, {Set<String>? nodeIds, void Function(String)? onSkip}) {
  final log = onSkip ?? (m) => debugPrint(m);
  final seen = <String>{};
  final out = <GraphEdge>[];
  for (final e in parseList(raw, GraphEdge.tryFromJson, 'edge', onSkip: onSkip)) {
    if (nodeIds != null && (!nodeIds.contains(e.fromId) || !nodeIds.contains(e.toId))) {
      log('parse[edge]: link ${e.key} points to a missing node');
      continue;
    }
    final k = EdgeKind.isDirected(e.kind)
        ? 'd:${e.key}'
        : 'r:${e.fromId.compareTo(e.toId) < 0 ? '${e.fromId}|${e.toId}' : '${e.toId}|${e.fromId}'}';
    if (!seen.add(k)) {
      log('parse[edge]: duplicate link ${e.key}');
      continue;
    }
    out.add(e);
  }
  return out;
}

class MuscleGroup {
  static const Map<String, double> defaultRecoveryHours = {
    'delts': 48, 'chest': 60, 'abs': 36, 'biceps': 48, 'forearms': 36, 'quads': 72,
    'traps': 48, 'lats': 72, 'triceps': 48, 'glutes': 72, 'hamstrings': 72, 'calves': 36,
  };

  final String id;
  final String _name; // как записано в данных (на языке записи)
  final double recoveryHours; // за сколько часов мышца восстанавливается полностью

  /// Название на текущем языке: у двенадцати встроенных групп — из перевода, иначе — как записано.
  String get name => builtinMuscleName(id) ?? _name;

  static String? builtinMuscleName(String id) => switch (id) {
        'delts' => tr.muscleDelts,
        'chest' => tr.muscleChest,
        'abs' => tr.muscleAbs,
        'biceps' => tr.muscleBiceps,
        'forearms' => tr.muscleForearms,
        'quads' => tr.muscleQuads,
        'traps' => tr.muscleTraps,
        'lats' => tr.muscleLats,
        'triceps' => tr.muscleTriceps,
        'glutes' => tr.muscleGlutes,
        'hamstrings' => tr.muscleHamstrings,
        'calves' => tr.muscleCalves,
        _ => null,
      };
  DateTime? lastTrainedAt;
  double maxWeight;
  List<String> lastSets;

  /// БАЗОВАЯ история 1RM — то, что было до появления журнала подходов. Не меняется:
  /// дальнейшая прогрессия считается из журнала ([WorkoutSet]), поэтому удаление подхода ничего не ломает.
  final List<double> history1RM;

  /// Базовое состояние до журнала: от него отталкивается пересчёт после добавления/удаления подхода.
  final double baseMax;
  final DateTime? baseTrainedAt;
  final List<String> baseSets;

  MuscleGroup({
    required this.id,
    required String name,
    required this.recoveryHours,
    required this.lastTrainedAt,
    required this.maxWeight,
    required this.lastSets,
    required this.history1RM,
    double? baseMax,
    this.baseTrainedAt,
    List<String>? baseSets,
  })  : _name = name,
        baseMax = baseMax ?? maxWeight,
        baseSets = List<String>.of(baseSets ?? lastSets);

  /// Восстановление на момент [now] (часы контроллера) — оценка по типовому времени восстановления.
  double recoveryAt(DateTime now) {
    if (recoveryHours <= 0) return 1.0;
    final t = lastTrainedAt;
    if (t == null) return 1.0;
    final hours = now.difference(t).inMinutes / 60.0;
    return clampD(0.15 + 0.85 * hours / recoveryHours, 0.15, 1.0);
  }

  /// «2 дн. назад» на момент [now].
  String lastTrainedOn(DateTime now) {
    final t = lastTrainedAt;
    if (t == null) return tr.notTrainedYet;
    // дни — по календарю: от вечера среды до утра пятницы — два дня, хотя прошло полтора
    final days = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(t.year, t.month, t.day)).inDays;
    if (days > 0) return tr.daysAgo(days);
    final h = now.difference(t).inHours;
    return h < 1 ? tr.justNow : tr.hoursAgo(h);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': _name,
        'recoveryHours': recoveryHours,
        'lastTrainedAtMs': lastTrainedAt?.millisecondsSinceEpoch,
        'maxWeight': maxWeight,
        'lastSets': List<String>.of(lastSets),
        'history1RM': List<double>.of(history1RM),
        'baseMax': baseMax,
        'baseTrainedAtMs': baseTrainedAt?.millisecondsSinceEpoch,
        'baseSets': List<String>.of(baseSets),
      };

  /// Строгий вариант: бросает [FormatException] на битой записи. Для загрузки списков используйте [tryFromJson].
  factory MuscleGroup.fromJson(Map<String, dynamic> json) =>
      tryFromJson(json) ?? (throw const FormatException('MuscleGroup'));

  /// null — запись непригодна (нет id).
  static MuscleGroup? tryFromJson(Map<String, dynamic> json) {
    final id = _id(json['id']);
    if (id == null) return null;
    final rhRaw = _d(json['recoveryHours']);
    final rh = (rhRaw != null && rhRaw > 0) ? rhRaw : (defaultRecoveryHours[id] ?? 48.0);

    final at = _dt(json['lastTrainedAtMs']);
    final maxW = _d(json['maxWeight']) ?? 0.0;
    final hist = ((json['history1RM'] as List?) ?? const []).map(_d).whereType<double>().toList();

    return MuscleGroup(
      id: id,
      name: json['name'] is String ? json['name'] as String : id,
      recoveryHours: rh,
      lastTrainedAt: at,
      maxWeight: maxW,
      lastSets: ((json['lastSets'] as List?) ?? const []).map((e) => e.toString()).toList(),
      history1RM: hist,
      baseMax: _d(json['baseMax']),
      baseTrainedAt: _dt(json['baseTrainedAtMs']),
      baseSets: (json['baseSets'] as List?)?.map((e) => e.toString()).toList(),
    );
  }
}

/// Один подход в журнале. Объём (тоннаж) = вес × повторы.
class WorkoutSet {
  /// Пределы ввода: больше — опечатка, а рекорд из неё остался бы в прогрессии и целях.
  static const double maxWeight = 2000;
  static const int maxReps = 1000;

  final String id;
  final String muscleId;
  final DateTime at;
  final double weight;
  final int reps;

  const WorkoutSet({
    required this.id,
    required this.muscleId,
    required this.at,
    required this.weight,
    required this.reps,
  });

  double get volume => weight * reps;

  /// Расчётный 1RM, округлённый до 0.1 кг.
  double get estimated1RM => round1(oneRM(weight, reps));

  String get label => tr.setLabel(fmtDec(weight), reps);

  Map<String, dynamic> toJson() => {
        'id': id,
        'm': muscleId,
        't': at.millisecondsSinceEpoch,
        'w': weight,
        'r': reps,
      };

  factory WorkoutSet.fromJson(Map<String, dynamic> j) =>
      tryFromJson(j) ?? (throw const FormatException('WorkoutSet'));

  /// null — нет id/мышцы/времени, либо вес или повторы не положительные.
  static WorkoutSet? tryFromJson(Map<String, dynamic> j) {
    final id = _id(j['id']);
    final m = _id(j['m']);
    final at = _dt(j['t']);
    final w = _d(j['w']);
    final r = _i(j['r']);
    if (id == null || m == null || at == null || w == null || r == null || w <= 0 || r <= 0) return null;
    return WorkoutSet(id: id, muscleId: m, at: at, weight: w, reps: r);
  }
}

/// Привязка чекпоинта к метрике: чекпоинт выполнен автоматически, пока значение метрики ≥ цели.
class MetricLink {
  static const oneRM = 'oneRM'; // расчётный рекорд 1RM по мышце (кг)
  static const netWorth = 'netWorth'; // чистый капитал (₽)
  static const income = 'income'; // доход в месяц (₽)
  static const _kinds = {oneRM, netWorth, income};

  final String kind;
  final String? muscleId; // только для oneRM
  final double target;

  const MetricLink({required this.kind, this.muscleId, required this.target});

  String get unit => kind == oneRM ? tr.kg : cur;

  Map<String, dynamic> toJson() => {'kind': kind, 'muscleId': muscleId, 'target': target};

  factory MetricLink.fromJson(Map<String, dynamic> j) =>
      tryFromJson(j) ?? (throw const FormatException('MetricLink'));

  /// null — неизвестный вид метрики, нет цели, либо oneRM без мышцы.
  static MetricLink? tryFromJson(Map<String, dynamic> j) {
    final kind = j['kind'];
    final target = _d(j['target']);
    if (kind is! String || !_kinds.contains(kind) || target == null) return null;
    final muscle = j['muscleId'] is String ? j['muscleId'] as String : null;
    if (kind == oneRM && _id(muscle) == null) return null;
    return MetricLink(kind: kind, muscleId: muscle, target: target);
  }
}

class GoalCheckpoint {
  String title;
  bool isCompleted; // для чекпоинтов с [link] — по лучшему значению метрики в журналах (см. AppController._syncGoals)
  DateTime? at; // когда выполнен: у привязанного к метрике — день самого факта, у ручного — отметка человека; null — не выполнен
  final MetricLink? link;
  GoalCheckpoint({required this.title, this.isCompleted = false, this.at, this.link});

  Map<String, dynamic> toJson() => {'title': title, 'isCompleted': isCompleted, if (at != null) 'at': at!.millisecondsSinceEpoch, 'link': link?.toJson()};

  factory GoalCheckpoint.fromJson(Map<String, dynamic> json) =>
      tryFromJson(json) ?? (throw const FormatException('GoalCheckpoint'));

  /// null — нет названия, либо привязка к метрике есть, но битая
  /// (молча превращать такой чекпоинт в ручной нельзя: пропадёт автоматика).
  static GoalCheckpoint? tryFromJson(Map<String, dynamic> json) {
    final title = json['title'];
    if (title is! String) return null;
    MetricLink? link;
    final rawLink = json['link'];
    if (rawLink != null) {
      if (rawLink is! Map) return null;
      link = MetricLink.tryFromJson(Map<String, dynamic>.from(rawLink));
      if (link == null) return null;
    }
    final done = json['isCompleted'] as bool? ?? false;
    return GoalCheckpoint(title: title, isCompleted: done, at: done ? _dt(json['at']) : null, link: link);
  }
}

/// План ресурсов цели: сколько времени и денег человек готов вложить. null — не задано.
/// План — намерение, а не оценка: факт сравнивается с ним, но ничего не «предсказывается».
class GoalPlan {
  final int? minutes;
  final int? money; // ₽
  const GoalPlan({this.minutes, this.money});

  bool get isEmpty => minutes == null && money == null;
  bool get isValid => (minutes == null || minutes! > 0) && (money == null || money! > 0);

  Map<String, dynamic> toJson() => {if (minutes != null) 'min': minutes, if (money != null) 'rub': money};

  /// null — значения недопустимы (отрицательные, нецелые, не объект).
  static GoalPlan? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    int? f(Object? v) => v == null ? null : (v is num && v.isFinite && v == v.roundToDouble() ? v.toInt() : -1);
    final p = GoalPlan(minutes: f(raw['min']), money: f(raw['rub']));
    return p.isValid ? p : null;
  }
}

/// Запись журнала изменений: когда и что изменилось. У цели — формулировка, срок, план, достижение, закрытие;
/// у операции — прежние сумма, дата, категория. Правка не затирает прежнее бесследно.
class ChangeNote {
  static const maxText = 400;
  final DateTime at;
  final String text;
  const ChangeNote(this.at, this.text);

  Map<String, dynamic> toJson() => {'t': at.millisecondsSinceEpoch, 'x': text};

  static ChangeNote? tryFromJson(Map<String, dynamic> j) {
    final at = _dt(j['t']);
    final x = j['x'];
    if (at == null || x is! String || x.trim().isEmpty || x.length > maxText) return null;
    return ChangeNote(at, x);
  }

  /// Новая запись в конец [log]: время не раньше последней записи, текст не длиннее [maxText].
  static void append(List<ChangeNote> log, DateTime now, String text) {
    final at = log.isNotEmpty && now.isBefore(log.last.at) ? log.last.at : now;
    log.add(ChangeNote(at, text.length > maxText ? '${text.substring(0, maxText - 1)}…' : text));
  }
}

class GlobalGoal {
  final String id;
  String title;
  String category;
  DateTime? deadline; // только дата, без времени
  bool celebrated; // веха «Достигнута цель» уже записана (чтобы не создавать повторно / после ручной отмены)
  List<GoalCheckpoint> checkpoints;
  GoalPlan? plan; // план ресурсов; null — не задан
  final DateTime? createdAt; // когда цель поставлена
  DateTime? closedAt; // цель закрыта человеком (оставлена или больше не актуальна); null — открыта
  final List<ChangeNote> history; // журнал изменений, по возрастанию времени: формулировку и срок не затираем бесследно

  GlobalGoal({
    required this.id,
    required this.title,
    required this.category,
    required this.checkpoints,
    this.deadline,
    this.celebrated = false,
    this.plan,
    this.createdAt,
    this.closedAt,
    List<ChangeNote>? history,
  }) : history = history ?? [];

  bool get isClosed => closedAt != null;

  double get progress {
    if (checkpoints.isEmpty) return 0;
    return checkpoints.where((c) => c.isCompleted).length / checkpoints.length;
  }

  bool get isComplete => checkpoints.isNotEmpty && progress == 1.0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        if (deadline != null) 'deadline': dayKey(deadline!), // день, а не миг: в другом поясе срок не сдвигается
        'celebrated': celebrated,
        'checkpoints': checkpoints.map((c) => c.toJson()).toList(),
        if (plan != null) 'plan': plan!.toJson(),
        if (createdAt != null) 'ct': createdAt!.millisecondsSinceEpoch,
        if (closedAt != null) 'closed': closedAt!.millisecondsSinceEpoch,
        if (history.isNotEmpty) 'hist': history.map((h) => h.toJson()).toList(),
      };

  factory GlobalGoal.fromJson(Map<String, dynamic> json) =>
      tryFromJson(json) ?? (throw const FormatException('GlobalGoal'));

  /// null — нет id или названия, либо план ресурсов битый. Битые чекпоинты пропускаются по отдельности.
  static GlobalGoal? tryFromJson(Map<String, dynamic> json, {void Function(String)? onSkip}) {
    final id = _id(json['id']);
    final title = json['title'];
    if (id == null || title is! String) return null;
    GoalPlan? plan;
    if (json['plan'] != null) {
      plan = GoalPlan.tryFromJson(json['plan']);
      if (plan == null) return null; // молча терять план нельзя
    }
    final dl = json['deadline'];
    if (dl != null && (dl is! String || !isValidDayKey(dl))) return null; // молча терять срок нельзя
    final g = GlobalGoal(
      plan: plan == null || plan.isEmpty ? null : plan,
      id: id,
      title: title,
      category: json['category'] as String? ?? tr.goalCategoryDefault,
      deadline: dl == null ? null : dayFromKey(dl as String),
      checkpoints: parseList(json['checkpoints'], GoalCheckpoint.tryFromJson, 'checkpoint', onSkip: onSkip),
      createdAt: _dt(json['ct']),
      closedAt: _dt(json['closed']),
      celebrated: json['celebrated'] as bool? ?? false,
      history: parseList(json['hist'], ChangeNote.tryFromJson, 'goalChange', onSkip: onSkip),
    );
    return g;
  }
}

class SalaryStep {
  final String year;
  final String role;
  final int salary;

  const SalaryStep({required this.year, required this.role, required this.salary});

  Map<String, dynamic> toJson() => {'year': year, 'role': role, 'salary': salary};

  factory SalaryStep.fromJson(Map<String, dynamic> json) =>
      tryFromJson(json) ?? (throw const FormatException('SalaryStep'));

  /// null — нет года или зарплата не число / отрицательная.
  static SalaryStep? tryFromJson(Map<String, dynamic> json) {
    final year = json['year']?.toString();
    final salary = _i(json['salary']);
    if (year == null || year.isEmpty || salary == null || salary < 0) return null;
    return SalaryStep(year: year, role: json['role'] as String? ?? '', salary: salary);
  }
}

/// Ссылка узла графа на сущность жизни: процесс или цель. Подпись такого узла берётся из сущности,
/// а с экрана графа можно перейти к ней — граф перестаёт быть набором отдельных подписей.
class NodeRef {
  static const process = 'process';
  static const goal = 'goal';

  final String type;
  final String id;
  const NodeRef(this.type, this.id);

  Map<String, dynamic> toJson() => {'type': type, 'id': id};

  static NodeRef? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final t = raw['type'];
    final id = _id(raw['id']);
    if ((t != process && t != goal) || id == null) return null;
    return NodeRef(t as String, id);
  }

  @override
  bool operator ==(Object other) => other is NodeRef && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}

class GraphNode {
  final String id;
  String label;
  String category;
  NodeRef? ref; // связь с процессом или целью; null — обычный узел
  Offset position; // ДОЛИ холста (0..1), а не пиксели — граф не «вылезает» на других экранах

  /// Пользовательский цвет (ARGB); null — цвет берётся из сферы (`nodeArgbFor`) и следует за ней.
  int? _override;

  GraphNode({
    required this.id,
    required this.label,
    required this.category,
    required this.position,
    int? colorArgb,
    this.ref,
  }) {
    _override = colorArgb == nodeArgbFor(category) ? null : colorArgb;
  }

  /// Цвет узла (ARGB): выбранный или по сфере — тренировки и здоровье «Тело», капитал «Материальное», остальное «Разум».
  int get argb => _override ?? nodeArgbFor(category);

  set argb(int c) => _override = c == nodeArgbFor(category) ? null : c;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'category': category,
        'fx': position.dx,
        'fy': position.dy,
        if (_override != null) 'color': _override, // цвет по сфере не записывается: он следует за палитрой
        if (ref != null) 'ref': ref!.toJson(),
      };

  factory GraphNode.fromJson(Map<String, dynamic> j) =>
      tryFromJson(j) ?? (throw const FormatException('GraphNode'));

  /// null — нет id.
  static GraphNode? tryFromJson(Map<String, dynamic> j) {
    final id = _id(j['id']);
    if (id == null) return null;
    final fx = _d(j['fx']) ?? 0.5;
    final fy = _d(j['fy']) ?? 0.5;
    final cat = j['category'] as String? ?? 'mind';
    final rawColor = _i(j['color']);
    NodeRef? ref;
    if (j['ref'] != null) {
      ref = NodeRef.tryFromJson(j['ref']);
      if (ref == null) return null; // битая ссылка: узел не превращается молча в обычный
    }
    return GraphNode(
      id: id,
      label: j['label'] as String? ?? '',
      category: cat,
      position: Offset(clampD(fx, 0.05, 0.95), clampD(fy, 0.05, 0.95)), // те же пределы, что при перетаскивании
      ref: ref,
      colorArgb: rawColor == null ? null : rawColor & 0xFFFFFFFF,
    );
  }
}

/// Тип связи между узлами графа.
class EdgeKind {
  static const related = 'related'; // просто связаны (без направления)
  static const supports = 'supports'; // A помогает B (направленная)
  static const conflicts = 'conflicts'; // A мешает B (направленная)

  static Map<String, String> get labels => {related: tr.edgeRelated, supports: tr.edgeSupports, conflicts: tr.edgeConflicts};
  static bool isValid(String k) => labels.containsKey(k);
  static bool isDirected(String k) => k != related;
}

class GraphEdge {
  final String fromId;
  final String toId;
  final String kind;
  final int weight; // сила связи 1..3

  const GraphEdge(this.fromId, this.toId, {this.kind = EdgeKind.related, this.weight = 1});

  /// Ключ связи для выбора и правок (направление учитывается).
  String get key => '$fromId>$toId';

  GraphEdge copyWith({String? kind, int? weight}) =>
      GraphEdge(fromId, toId, kind: kind ?? this.kind, weight: weight ?? this.weight);

  Map<String, dynamic> toJson() => {'fromId': fromId, 'toId': toId, 'kind': kind, 'weight': weight};

  factory GraphEdge.fromJson(Map<String, dynamic> json) =>
      tryFromJson(json) ?? (throw const FormatException('GraphEdge'));

  /// null — пустой конец или петля (A→A). Дубли и «висячие» связи отсекает [parseEdges].
  static GraphEdge? tryFromJson(Map<String, dynamic> json) {
    final from = _id(json['fromId']);
    final to = _id(json['toId']);
    if (from == null || to == null || from == to) return null;
    final k = json['kind'];
    return GraphEdge(
      from,
      to,
      kind: (k is String && EdgeKind.isValid(k)) ? k : EdgeKind.related,
      weight: clampI(_i(json['weight']) ?? 1, 1, 3),
    );
  }
}

/// Денежная операция. Сумма всегда положительная, знак задаёт [isIncome].
class MoneyTx {
  final String id;
  final DateTime at;
  final bool isIncome;
  final int amount; // ₽
  final String categoryId;
  final String note;

  /// Изменяла ли операция чистый капитал при добавлении (нужно, чтобы удаление откатило ровно то же).
  final bool affectsNetWorth;

  /// Создана правилом повторяющейся операции (id правила); null — введена вручную.
  final String? recurringId;

  /// Пришла из импорта выписки (id импорта); null — введена в приложении. Видна как источник операции.
  final String? importId;

  /// Отпечаток строки выписки, из которой пришла операция: по нему повторная загрузка той же выписки узнаёт строку после
  /// правки операции и смены часового пояса. null — операция не из выписки.
  final String? importKey;

  /// Журнал правок: что было до каждой правки (сумма, дата, категория, заметка). Правка не затирает прежнее бесследно.
  final List<ChangeNote> history;

  const MoneyTx({
    required this.id,
    required this.at,
    required this.isIncome,
    required this.amount,
    required this.categoryId,
    this.note = '',
    this.affectsNetWorth = true,
    this.recurringId,
    this.importId,
    this.importKey,
    this.history = const [],
  });

  int get signed => isIncome ? amount : -amount;

  /// Перевод между своими счетами: ни доход, ни трата. [isIncome] у него — только направление (пришло или ушло).
  bool get isTransfer => categoryId == kTransferOut || categoryId == kTransferIn;
  bool get isEarning => isIncome && !isTransfer;
  bool get isExpense => !isIncome && !isTransfer;

  Map<String, dynamic> toJson() => {
        'id': id,
        't': at.millisecondsSinceEpoch,
        'in': isIncome,
        'a': amount,
        'c': categoryId,
        'n': note,
        'nw': affectsNetWorth,
        'rid': recurringId,
        if (importId != null) 'imp': importId,
        if (importKey != null) 'ik': importKey,
        if (history.isNotEmpty) 'hist': [for (final h in history) h.toJson()],
      };

  factory MoneyTx.fromJson(Map<String, dynamic> j) =>
      tryFromJson(j) ?? (throw const FormatException('MoneyTx'));

  /// null — нет id, даты, типа (доход/расход) или положительной суммы.
  static MoneyTx? tryFromJson(Map<String, dynamic> j) {
    final id = _id(j['id']);
    final at = _dt(j['t']);
    final amount = _i(j['a']);
    final isIncome = j['in'];
    if (id == null || at == null || amount == null || amount <= 0 || isIncome is! bool) return null;
    return MoneyTx(
      id: id,
      at: at,
      isIncome: isIncome,
      amount: amount,
      categoryId: j['c'] as String? ?? '',
      note: j['n'] as String? ?? '',
      affectsNetWorth: j['nw'] as bool? ?? true,
      recurringId: j['rid'] as String?,
      importId: j['imp'] as String?,
      importKey: j['ik'] as String?,
      history: List.unmodifiable(parseList(j['hist'], ChangeNote.tryFromJson, 'txChange')),
    );
  }
}

/// Правило повторяющейся операции: каждый месяц в [dayOfMonth]-е число (в коротких месяцах — в последний день).
class RecurringTx {
  static final _monthRe = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  final String id;
  final String categoryId;
  final int amount;
  final int dayOfMonth; // 1..31
  final String note;
  final bool affectsNetWorth;
  final DateTime start; // первая операция — не раньше этой даты
  String lastMonth; // «гггг-мм» последнего обработанного месяца; пусто — ничего не создавалось

  /// День, когда правило сработало в последний раз (yyyy-MM-dd), и [lastMonth] до того: если этот день оказался
  /// в будущем (часы уходили вперёд и вернулись), прогон отменяется.
  String lastRun;
  String monthBefore;

  RecurringTx({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.dayOfMonth,
    required this.start,
    this.note = '',
    this.affectsNetWorth = true,
    this.lastMonth = '',
    this.lastRun = '',
    this.monthBefore = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'c': categoryId,
        'a': amount,
        'd': dayOfMonth,
        'n': note,
        'nw': affectsNetWorth,
        's': start.millisecondsSinceEpoch,
        'lm': lastMonth,
        if (lastRun.isNotEmpty) 'ran': lastRun,
        if (lastRun.isNotEmpty) 'pm': monthBefore,
      };

  factory RecurringTx.fromJson(Map<String, dynamic> j) =>
      tryFromJson(j) ?? (throw const FormatException('RecurringTx'));

  /// null — нет id, даты старта, суммы или дня, либо битый lastMonth.
  /// Битый lastMonth нельзя заменять на '' — правило заново создаст операции за все прошлые месяцы.
  static RecurringTx? tryFromJson(Map<String, dynamic> j) {
    final id = _id(j['id']);
    final start = _dt(j['s']);
    final amount = _i(j['a']);
    final day = _i(j['d']);
    final lm = j['lm'] ?? '';
    if (id == null || start == null || amount == null || amount <= 0 || day == null) return null;
    final ran = j['ran'] ?? '', pm = j['pm'] ?? '';
    if (lm is! String || (lm.isNotEmpty && !_monthRe.hasMatch(lm))) return null;
    if (ran is! String || (ran.isNotEmpty && !isValidDayKey(ran)) || pm is! String || (pm.isNotEmpty && !_monthRe.hasMatch(pm))) return null;
    return RecurringTx(
      id: id,
      categoryId: j['c'] as String? ?? '',
      amount: amount,
      dayOfMonth: clampI(day, 1, 31),
      note: j['n'] as String? ?? '',
      affectsNetWorth: j['nw'] as bool? ?? true,
      start: start,
      lastMonth: lm,
      lastRun: ran,
      monthBefore: pm,
    );
  }
}

/// Счёт (вклад, брокер, карта, наличные): остаток фиксируется снимками — история не перезаписывается.
/// Капитал = сумма последних остатков счетов. Каждая цифра видна вместе с датой своего снимка.
class BalanceSnapshot {
  final DateTime at;
  final int amount; // ₽ (в основной валюте), может быть отрицательным (долг, кредитная карта)
  const BalanceSnapshot(this.at, this.amount);

  Map<String, dynamic> toJson() => {'t': at.millisecondsSinceEpoch, 'a': amount};

  static BalanceSnapshot? tryFromJson(Map<String, dynamic> j) {
    final at = _dt(j['t']);
    final a = _i(j['a']);
    if (at == null || a == null || j['a'] is! int) return null;
    return BalanceSnapshot(at, a);
  }
}

class Account {
  static const maxName = 60;
  static const maxHistory = 5000;

  final String id;
  String name;
  final List<BalanceSnapshot> history; // по возрастанию времени, не пустая

  Account({required this.id, required this.name, required List<BalanceSnapshot> history}) : history = List.of(history);

  BalanceSnapshot get latest => history.last;

  bool get isValid =>
      _id(id) != null && name.trim().isNotEmpty && name.length <= maxName && history.isNotEmpty && history.length <= maxHistory &&
      [for (var i = 1; i < history.length; i++) !history[i].at.isBefore(history[i - 1].at)].every((x) => x);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'hist': history.map((h) => h.toJson()).toList()};

  factory Account.fromJson(Map<String, dynamic> j) => tryFromJson(j) ?? (throw const FormatException('Account'));

  /// null — запись битая (любой битый снимок отвергает счёт: молча терять остатки нельзя).
  static Account? tryFromJson(Map<String, dynamic> j) {
    final id = _id(j['id']);
    final name = j['name'];
    final raw = j['hist'];
    if (id == null || name is! String || raw is! List) return null;
    final hist = <BalanceSnapshot>[];
    for (final r in raw) {
      final b = r is Map ? BalanceSnapshot.tryFromJson(Map<String, dynamic>.from(r)) : null;
      if (b == null) return null;
      hist.add(b);
    }
    final a = Account(id: id, name: name, history: hist);
    return a.isValid ? a : null;
  }
}
