import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/data/app_data.dart';
import 'package:catenna/data/app_repository.dart';
import 'package:catenna/models/life_event.dart';
import 'package:catenna/models/models.dart';
import 'package:catenna/state/app_controller.dart';

/// Целостность истории и «одна правда»: достигнутое не стирается колебаниями, правка не затирает прежнее,
/// скрытые числа не дрейфуют, примеры не подменяют данные человека.
void main() {
  late DateTime now;

  Future<AppController> make() async {
    final c = AppController(MemoryAppRepository(), clock: () => now, saveDelay: const Duration(days: 1), initialData: (n) => AppData.blank(now: n));
    await c.load();
    return c;
  }

  setUp(() => now = DateTime(2026, 3, 10, 12));

  test('событие операции следует за ней: удалили — сумма ушла, вернули — вернулась; правку человека не трогаем', () async {
    final c = await make();
    c.addTransaction(categoryId: 'food', amount: 700, note: 'Ужин');
    final t = c.transactions.single;
    final e = c.eventFromTransaction(t.id)!;
    LifeEvent event() => c.events.single;
    expect(event().cost.money, 700);
    final removed = c.deleteTransaction(t.id)!;
    expect((event().title, event().cost.money), ('Ужин', null)); // само событие было — остаётся
    c.restoreTransaction(removed);
    expect(event().cost.money, 700);
    expect(c.allEvents.length, 3); // прежние версии целы
    expect(event().id, isNot(e));

    c.reviseEvent(event().id, title: 'Ужин', dimensions: event().dimensions, kind: event().kind, at: event().at, cost: const ResourceCost(money: 350));
    c.deleteTransaction(t.id);
    expect(event().cost.money, 350); // сумму поправил человек
    c.restoreTransaction(removed);
    expect(event().cost.money, 350);
  });

  test('событие из сегодняшней операции записывается и утром (операции датированы полуднем)', () async {
    now = DateTime(2026, 3, 10, 8);
    final c = await make();
    c.addTransaction(categoryId: 'food', amount: 700, at: DateTime(2026, 3, 10, 12));
    expect(c.eventFromTransaction(c.transactions.single.id), isNotNull);
    expect(c.events.single.at.isAfter(now), isFalse);
  });

  group('цель по капиталу', () {
    test('достигнута — и не «отменяется», когда капитал потом снизился', () async {
      final c = await make();
      c.addGoal('Миллион', 'Финансы', []);
      final id = c.goals.single.id;
      c.addCheckpoint(id, '', link: const MetricLink(kind: MetricLink.netWorth, target: 1000000));
      c.addAccount('Вклад', 1000000);
      expect(c.goals.single.isComplete, isTrue);
      expect(c.goals.single.checkpoints.single.at, now);
      final milestone = c.milestones.single;
      expect(milestone.goalIds, [id]);
      expect(milestone.dimensions, [LifeDimension.material]);

      now = DateTime(2026, 4, 2, 12);
      c.setAccountBalance(c.accounts.single.id, 990000);
      expect(c.goals.single.isComplete, isTrue);
      expect(c.milestones.single.id, milestone.id);
      expect(c.goals.single.history.map((h) => h.text), isNot(contains(startsWith('Цель снова'))));
      expect(c.metricValue(const MetricLink(kind: MetricLink.netWorth, target: 1)), 1000000); // лучшее значение из снимков дней
    });
  });

  group('закрытие и удаление цели', () {
    test('закрытая цель остаётся с журналом, не предлагается заново, но не теряется у события', () async {
      final c = await make();
      c.addGoal('Марафон', 'Спорт', ['10 км']);
      final id = c.goals.single.id;
      final ev = c.addEvent(title: 'Пробежка', dimensions: [LifeDimension.body], goalIds: [id])!;
      expect(c.closeGoal(id, note: 'травма колена'), isTrue);
      expect(c.closeGoal(id), isFalse);
      final g = c.goals.single;
      expect(g.isClosed, isTrue);
      expect(g.history.last.text, 'Цель закрыта: травма колена');
      expect(c.goalChoices(), isEmpty);
      expect(c.goalChoices(c.eventById(ev)!.goalIds).single.id, id);
      // закрытая цель не пересчитывается: новая веха не появляется
      c.toggleCheckpoint(id, 0, true);
      expect(c.milestones, isEmpty);

      expect(c.reopenGoal(id), isTrue);
      expect(c.goals.single.history.reversed.take(2).map((h) => h.text), ['Цель достигнута', 'Цель снова открыта']);
      expect(c.milestones.single.goalIds, [id]); // открыта и выполнена — веха записана

      final back = GlobalGoal.tryFromJson(jsonDecode(jsonEncode(c.goals.single.toJson())) as Map<String, dynamic>)!;
      expect(back.isClosed, isFalse);
      c.closeGoal(id);
      final closed = GlobalGoal.tryFromJson(jsonDecode(jsonEncode(c.goals.single.toJson())) as Map<String, dynamic>)!;
      expect(closed.closedAt, now);
    });

    test('чекпоинты: добавление, выполнение и удаление — в журнале цели', () async {
      final c = await make();
      c.addGoal('Цель', '', []);
      final id = c.goals.single.id;
      c.addCheckpoint(id, 'Шаг');
      c.toggleCheckpoint(id, 0, true);
      c.toggleCheckpoint(id, 0, true); // повтор — без записи
      c.removeCheckpoint(id, 0);
      expect(c.goals.single.history.map((h) => h.text), [
        'Цель поставлена',
        'Чекпоинт добавлен: «Шаг»',
        'Чекпоинт выполнен: «Шаг»',
        'Цель достигнута',
        'Чекпоинт удалён: «Шаг»',
        'Цель снова не выполнена (изменились чекпоинты или исправлены данные)',
      ]);
      expect(c.milestones, isEmpty); // веха отменена пометкой (запись в журнале остаётся — см. goals_test)
    });
  });

  group('капитал при счетах', () {
    test('операции не сдвигают скрытый ручной капитал; после удаления счёта он прежний', () async {
      final c = await make();
      c.updateWealth(netWorth: 50000);
      c.addAccount('Карта', 70000);
      c.addTransaction(categoryId: 'food', amount: 5000);
      expect(c.transactions.single.affectsNetWorth, isFalse);
      expect(c.netWorth, 70000);
      expect(c.manualNetWorth, 50000);
      c.updateTransaction(c.transactions.single.id, categoryId: 'food', amount: 6000, at: c.transactions.single.at, affectsNetWorth: true);
      expect(c.transactions.single.affectsNetWorth, isFalse); // при счетах отметка не меняется
      c.removeAccount(c.accounts.single.id);
      expect(c.netWorth, 50000);
    });

    test('без счетов операция по-прежнему меняет ручной капитал', () async {
      final c = await make();
      c.updateWealth(netWorth: 50000);
      c.addTransaction(categoryId: 'food', amount: 5000);
      expect(c.netWorth, 45000);
      c.deleteTransaction(c.transactions.single.id);
      expect(c.netWorth, 50000);
    });
  });

  group('правка операции', () {
    test('прежние значения — в журнале правок; событие из операции получает новую версию', () async {
      final c = await make();
      c.addTransaction(categoryId: 'food', amount: 500, note: 'обед');
      final t = c.transactions.single;
      final evId = c.eventFromTransaction(t.id)!;
      expect(c.eventById(evId)!.cost.money, 500);

      now = now.add(const Duration(hours: 2));
      expect(c.updateTransaction(t.id, categoryId: 'food', amount: 450, at: t.at, note: 'обед', affectsNetWorth: true), isTrue);
      final edited = c.transactions.single;
      expect(edited.history.single.text, 'Было: сумма −500 ₽');
      expect(edited.history.single.at, now);
      final current = c.events.single;
      expect(current.cost.money, 450);
      expect(current.supersedesId, evId); // прежняя версия события осталась в истории
      expect(c.eventRevisions(current.id), hasLength(2));

      // правка без изменений ничего не пишет
      c.updateTransaction(t.id, categoryId: 'food', amount: 450, at: t.at, note: 'обед', affectsNetWorth: true);
      expect(c.transactions.single.history, hasLength(1));

      final back = MoneyTx.fromJson(jsonDecode(jsonEncode(c.transactions.single.toJson())) as Map<String, dynamic>);
      expect(back.history.single.text, edited.history.single.text);
    });
  });

  group('импорт копии', () {
    test('недостающие разделы — пустые, а не примеры', () {
      final d = AppData.fromJson({'schemaVersion': kSchemaVersion}, strict: true);
      expect(d.userName, '');
      expect(d.netWorth, 0);
      expect(d.goals, isEmpty);
      expect(d.events, isEmpty);
      expect(d.graphNodes, isEmpty);
      expect(d.salaryHistory, isEmpty);
      expect(d.muscles.values.where((m) => m.maxWeight > 0), isEmpty);
    });

    test('схема 22: достижения становятся вехами, повторы id отвергаются', () {
      final base = AppData.blank(now: now).toJson()..['schemaVersion'] = 22;
      final d = AppData.fromJson({
        ...base,
        'achievements': [
          {'id': 'a1', 'title': 'Закрыл кредит', 'date': 'Март 2026', 'atMs': DateTime(2026, 3, 1, 9).millisecondsSinceEpoch, 'category': 'Финансы'},
        ],
      }, strict: true);
      final m = d.events.single;
      expect(m.kind, LifeEventKind.milestone);
      expect(m.dimensions, [LifeDimension.material]);
      expect(m.at, DateTime(2026, 3, 1, 9));
      expect(m.note, 'Категория: Финансы');
      final dup = {'id': 'a1', 'title': 'x', 'date': 'Март 2026'};
      expect(() => AppData.fromJson({...base, 'achievements': [dup, dup]}, strict: true), throwsFormatException);
      // в схеме 23 поле не читается
      final v23 = AppData.fromJson({...base, 'schemaVersion': 23, 'achievements': [dup]}, strict: true);
      expect(v23.events, isEmpty);
    });
  });
}
