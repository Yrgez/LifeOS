import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/core/utils.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/models/models.dart';
import 'package:catenna/state/app_controller.dart';

void main() {
  late DateTime now;
  late MemoryAppRepository repo;

  Future<AppController> make() async {
    repo = MemoryAppRepository();
    final c = AppController(repo, clock: () => now, saveDelay: Duration.zero, initialData: (n) => AppData.defaults(now: n));
    await c.load();
    return c;
  }

  setUp(() => now = DateTime(2026, 10, 24, 12));

  String newGoal(AppController c) {
    c.addGoal('Жим', '', []);
    return c.goals.last.id;
  }

  const bench150 = MetricLink(kind: MetricLink.oneRM, muscleId: 'chest', target: 150);

  group('чекпоинты, привязанные к метрикам', () {
    test('1RM: выполняется по журналу и откатывается при удалении подхода', () async {
      final c = await make();
      final id = newGoal(c);
      expect(c.addCheckpoint(id, '', link: bench150), isTrue);
      final cp = c.goals.last.checkpoints.single;
      expect(cp.isCompleted, isFalse); // рекорд 120 < 150

      c.logWorkout('chest', 200, 1);
      expect(cp.isCompleted, isTrue);

      c.deleteSet(c.sets.single.id);
      expect(cp.isCompleted, isFalse);
    });

    test('капитал и доход', () async {
      final c = await make();
      final id = newGoal(c);
      c.addCheckpoint(id, '', link: const MetricLink(kind: MetricLink.netWorth, target: 5000000));
      c.addCheckpoint(id, '', link: const MetricLink(kind: MetricLink.income, target: 500000));
      final cps = c.goals.last.checkpoints;
      expect(cps.map((e) => e.isCompleted), [false, false]);
      c.updateWealth(netWorth: 5000000, income: 520000);
      expect(cps.map((e) => e.isCompleted), [true, false]); // план дохода — намерение, а не доход
      c.addTransaction(categoryId: 'salary', amount: 520000, at: DateTime(2026, 9, 10));
      expect(cps.map((e) => e.isCompleted), [true, true]);
    });

    test('дата выполнения — день факта, а не день, когда добавлен чекпоинт', () async {
      final c = await make();
      final id = newGoal(c);
      c.logWorkout('chest', 160, 1, daysAgo: 3);
      c.logWorkout('chest', 170, 1, daysAgo: 1);
      c.addTransaction(categoryId: 'salary', amount: 90000, at: DateTime(2026, 8, 5));
      c.addTransaction(categoryId: 'side', amount: 60000, at: DateTime(2026, 8, 25));
      c.addTransaction(categoryId: 'salary', amount: 300000, at: DateTime(2026, 9, 5));
      c.updateWealth(netWorth: 7000000);
      now = DateTime(2026, 10, 30, 12);
      c.refresh();
      c.addCheckpoint(id, '', link: bench150);
      c.addCheckpoint(id, '', link: const MetricLink(kind: MetricLink.income, target: 150000));
      c.addCheckpoint(id, '', link: const MetricLink(kind: MetricLink.netWorth, target: 7000000));
      expect([for (final cp in c.goals.last.checkpoints) dayKey(cp.at!)], ['2026-10-21', '2026-08-25', '2026-10-24']);
    });

    test('без данных сравнивать не с чем: капитал не указан, подходов и доходов нет', () {
      final c = AppController(MemoryAppRepository(), clock: () => now, initialData: (n) => AppData.blank(now: n))..updateWealth(income: 900000);
      for (final link in const [
        MetricLink(kind: MetricLink.oneRM, muscleId: 'chest', target: 10),
        MetricLink(kind: MetricLink.netWorth, target: 1),
        MetricLink(kind: MetricLink.income, target: 1),
      ]) {
        expect(c.metricValue(link), isNull, reason: link.kind);
      }
    });

    test('две цели, созданные в одно мгновение, — две цели', () async {
      final c = await make();
      expect(newGoal(c), isNot(newGoal(c)));
      expect(c.goals.map((g) => g.id).toSet().length, c.goals.length);
    });

    test('вручную переключить такой чекпоинт нельзя', () async {
      final c = await make();
      final id = newGoal(c);
      c.addCheckpoint(id, '', link: bench150);
      c.toggleCheckpoint(id, 0, true);
      expect(c.goals.last.checkpoints.single.isCompleted, isFalse);
    });

    test('название генерируется из метрики', () async {
      final c = await make();
      final id = newGoal(c);
      c.addCheckpoint(id, '', link: bench150);
      final t = c.goals.last.checkpoints.single.title;
      expect(t, contains('Грудные мышцы'));
      expect(t, contains('150'));
    });

    test('валидация: цель ≤ 0, неизвестная мышца, пустое ручное название', () async {
      final c = await make();
      final id = newGoal(c);
      expect(c.addCheckpoint(id, '', link: const MetricLink(kind: MetricLink.netWorth, target: 0)), isFalse);
      expect(c.addCheckpoint(id, '', link: const MetricLink(kind: MetricLink.oneRM, muscleId: 'нет', target: 10)), isFalse);
      expect(c.addCheckpoint(id, '   '), isFalse);
      expect(c.addCheckpoint('нет такой цели', 'x'), isFalse);
      expect(c.goals.last.checkpoints, isEmpty);
    });

    test('метрика мышцы, которой нет, не ломает пересчёт', () {
      final c = AppController(MemoryAppRepository(), clock: () => now, initialData: (n) => AppData.defaults(now: n));
      const link = MetricLink(kind: MetricLink.oneRM, muscleId: 'нет', target: 10);
      expect(c.metricValue(link), isNull);
    });
  });

  group('веха за цель', () {
    LifeEvent? milestoneOf(AppController c, String id) => c.milestones.where((e) => e.goalIds.contains(id)).firstOrNull;

    test('записывается при автоматическом выполнении и отменяется пометкой, если рекорд удалён', () async {
      final c = await make();
      final id = newGoal(c);
      c.addCheckpoint(id, '', link: bench150);

      c.logWorkout('chest', 200, 1);
      final m = milestoneOf(c, id)!;
      expect(m.source, EventSource.auto);
      expect(m.kind, LifeEventKind.milestone);
      expect(c.goals.last.celebrated, isTrue);

      c.deleteSet(c.sets.single.id); // «опечатка» удалена → цель снова не выполнена
      expect(milestoneOf(c, id), isNull);
      expect(c.eventById(m.id)!.isVoided, isTrue); // не стёрта: отменена, видна в истории
      expect(c.goals.last.celebrated, isFalse);
      expect(c.goals.last.history.last.text, contains('снова не выполнена'));
    });

    test('вручную отменённая веха не возвращается сама', () async {
      final c = await make();
      final id = newGoal(c);
      c.addCheckpoint(id, '', link: bench150);
      c.logWorkout('chest', 200, 1);
      c.voidEvent(milestoneOf(c, id)!.id);
      c.updateHealth(steps: 1); // любая правка запускает пересчёт
      c.logWorkout('chest', 210, 1);
      expect(milestoneOf(c, id), isNull);
    });

    test('цель без чекпоинтов не считается выполненной', () async {
      final c = await make();
      final id = newGoal(c);
      expect(milestoneOf(c, id), isNull);
    });
  });

  group('редактирование целей', () {
    test('updateGoal меняет название, категорию, срок (только дата)', () async {
      final c = await make();
      final id = newGoal(c);
      expect(c.updateGoal(id, title: ' Новый ', category: 'Спорт', deadline: DateTime(2026, 12, 31, 18, 45)), isTrue);
      final g = c.goals.last;
      expect(g.title, 'Новый');
      expect(g.category, 'Спорт');
      expect(g.deadline, DateTime(2026, 12, 31));
    });

    test('срок можно снять', () async {
      final c = await make();
      c.addGoal('Цель', '', [], deadline: DateTime(2027, 1, 1));
      expect(c.goals.last.deadline, DateTime(2027, 1, 1));
      c.updateGoal(c.goals.last.id, title: 'Цель', category: '', deadline: null);
      expect(c.goals.last.deadline, isNull);
    });

    test('пустое название и неизвестная цель отклоняются', () async {
      final c = await make();
      final id = newGoal(c);
      expect(c.updateGoal(id, title: '  ', category: ''), isFalse);
      expect(c.updateGoal('нет', title: 'x', category: ''), isFalse);
    });

    test('removeCheckpoint и границы индекса', () async {
      final c = await make();
      c.addGoal('Цель', '', ['a', 'b', 'c']);
      final id = c.goals.last.id;
      c.removeCheckpoint(id, 1);
      expect(c.goals.last.checkpoints.map((e) => e.title), ['a', 'c']);
      c.removeCheckpoint(id, 99);
      c.removeCheckpoint(id, -1);
      expect(c.goals.last.checkpoints.length, 2);
    });
  });

  group('сохранение целей', () {
    test('срок, привязка и флаг достижения переживают круг JSON', () {
      final d = AppData.defaults(now: now);
      d.goals.add(GlobalGoal(
        id: 'g9',
        title: 'T',
        category: 'C',
        deadline: DateTime(2026, 12, 31),
        celebrated: true,
        checkpoints: [GoalCheckpoint(title: 'x', isCompleted: true, link: bench150)],
      ));
      final back = AppData.fromJson(d.toJson()).goals.last;
      expect(back.deadline, DateTime(2026, 12, 31));
      expect(back.celebrated, isTrue);
      expect(back.checkpoints.single.link!.kind, MetricLink.oneRM);
      expect(back.checkpoints.single.link!.muscleId, 'chest');
      expect(back.checkpoints.single.link!.target, 150);
    });

    test('необязательные поля читаются как «не задано»', () {
      final g = GlobalGoal.fromJson({
        'id': 'b', 'title': 'T', 'category': 'C',
        'checkpoints': [{'title': 'x'}],
      });
      expect(g.deadline, isNull);
      expect(g.closedAt, isNull);
      expect(g.celebrated, isFalse);
      expect(g.checkpoints.single.link, isNull);
      expect(g.checkpoints.single.at, isNull);
    });
  });
}
