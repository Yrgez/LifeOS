import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_log.dart';
import '../core/reminders.dart';
import '../core/sections.dart';
import '../data/reminder_scheduler.dart';
import 'app_controller.dart';

/// Локальные напоминания: отметка дня, сроки счетов, обзор недели. Всё выключено, пока человек не включит.
/// Расписание пересчитывается при входе в приложение и выходе из него — уже сделанное не напоминается.
/// Настройки — устройства (SharedPreferences), не данных: на другом телефоне человек решит заново.
class Reminders extends ChangeNotifier {
  static const _kCheckIn = 'rm_checkin';
  static const _kCheckInTime = 'rm_checkin_time';
  static const _kBills = 'rm_bills';
  static const _kBillsTime = 'rm_bills_time';
  static const _kReview = 'rm_review';
  static const _kReviewTime = 'rm_review_time';

  Reminders({required this.controller, required this.scheduler, SharedPreferences? prefs}) : _store = prefs;

  factory Reminders.disabled(AppController controller) => Reminders(controller: controller, scheduler: const UnsupportedReminderScheduler());

  final AppController controller;
  final ReminderScheduler scheduler;
  SharedPreferences? _store;

  ReminderPrefs _prefs = const ReminderPrefs();

  /// Напоминать о счетах без названий и сумм. Выставляет [SecurityService] по шифрованию базы: тексты напоминаний
  /// хранятся у системы открыто (иначе напоминание не сработало бы без запуска приложения).
  bool privateBills = false;
  bool _permitted = false;
  List<ReminderPlan> _scheduled = const [];

  bool get supported => scheduler.supported;
  ReminderPrefs get prefs => _prefs;
  bool get permitted => _permitted;

  /// Что сейчас поставлено (для строки «ближайшее — …»).
  List<ReminderPlan> get scheduled => List.unmodifiable(_scheduled);

  Future<SharedPreferences> get _p async => _store ??= await SharedPreferences.getInstance();

  Future<void> init() async {
    try {
      final p = await _p;
      ReminderTime t(String k, ReminderTime d) => p.getInt(k) == null ? d : ReminderTime.decode(p.getInt(k)!);
      const d = ReminderPrefs();
      _prefs = ReminderPrefs(
        checkIn: p.getBool(_kCheckIn) ?? false,
        checkInTime: t(_kCheckInTime, d.checkInTime),
        bills: p.getBool(_kBills) ?? false,
        billsTime: t(_kBillsTime, d.billsTime),
        review: p.getBool(_kReview) ?? false,
        reviewTime: t(_kReviewTime, d.reviewTime),
      );
      _permitted = supported && await scheduler.permitted();
      AppLog.i('reminders', 'state', {
        'supported': supported,
        'permitted': _permitted,
        'checkIn': _prefs.checkIn,
        'bills': _prefs.bills,
        'review': _prefs.review,
      });
    } catch (e, st) {
      AppLog.e('reminders', 'reading reminder settings failed', e, st);
    }
    notifyListeners();
  }

  /// Новые настройки. Включение хотя бы одного напоминания запрашивает разрешение на уведомления.
  Future<void> update(ReminderPrefs next) async {
    _prefs = next;
    try {
      final p = await _p;
      await p.setBool(_kCheckIn, next.checkIn);
      await p.setInt(_kCheckInTime, next.checkInTime.encoded);
      await p.setBool(_kBills, next.bills);
      await p.setInt(_kBillsTime, next.billsTime.encoded);
      await p.setBool(_kReview, next.review);
      await p.setInt(_kReviewTime, next.reviewTime.encoded);
      AppLog.i('reminders', 'settings changed', {'checkIn': next.checkIn, 'bills': next.bills, 'review': next.review});
    } catch (e, st) {
      AppLog.e('reminders', 'saving reminder settings failed', e, st);
    }
    if (next.any && supported && !_permitted) {
      _permitted = await scheduler.requestPermission();
      if (!_permitted) AppLog.w('reminders', 'notification permission denied — reminders will not be shown');
    }
    await resync();
  }

  /// Повторный запрос разрешения — кнопкой. Если система больше не спрашивает, открываются её настройки уведомлений;
  /// вернётся человек оттуда — расписание пересчитается само ([resync] при входе в приложение).
  Future<bool> requestPermission() async {
    if (!supported) return false;
    try {
      _permitted = await scheduler.requestPermission(openSettings: true);
    } catch (e, st) {
      AppLog.e('reminders', 'requesting notification permission failed', e, st);
    }
    (_permitted ? AppLog.i : AppLog.w)('reminders', _permitted ? 'notification permission granted' : 'notification permission denied again');
    await resync();
    return _permitted;
  }

  /// Пересчёт расписания по текущим данным. Разделы, скрытые человеком, не напоминают о себе.
  Future<void> resync() async {
    if (!supported || !controller.loaded) return;
    try {
      _permitted = await scheduler.permitted();
      final effective = ReminderPrefs(
        checkIn: _prefs.checkIn && controller.isShown(Sections.checkIn),
        checkInTime: _prefs.checkInTime,
        bills: _prefs.bills && controller.isShown(Sections.bills),
        billsTime: _prefs.billsTime,
        review: _prefs.review && controller.isShown(Sections.review),
        reviewTime: _prefs.reviewTime,
      );
      _scheduled = !_permitted || !effective.any
          ? const []
          : planReminders(
              now: controller.now,
              prefs: effective,
              checkedDays: controller.checkInsByDay.keys.toSet(),
              bills: controller.bills,
              reviewDueAt: controller.nextReviewDueAt,
              privateBills: privateBills,
            );
      await scheduler.replaceAll(_scheduled);
      if (effective.any && !_permitted) {
        AppLog.w('reminders', 'reminders are on but notifications are not permitted — nothing scheduled');
      } else if (effective.any) {
        AppLog.i('reminders', 'schedule updated', {'count': _scheduled.length, 'privateBills': privateBills, 'next': _scheduled.isEmpty ? null : _scheduled.map((x) => x.at).reduce((a, b) => a.isBefore(b) ? a : b)});
      }
    } catch (e, st) {
      AppLog.e('reminders', 'updating the schedule failed', e, st);
    }
    notifyListeners();
  }
}
