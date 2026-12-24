part of '../app_controller.dart';

/// Настройки, язык и валюта, знакомство, сброс данных.
extension SettingsOps on AppController {
  static const maxUserName = 40;

  static String _cleanName(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Код основной валюты (RUB, USD…).
  String get currency => _d.currency;

  /// Язык интерфейса: выбранный человеком или язык по умолчанию (английский).
  String get language => currentLanguage;

  /// Выбрать язык интерфейса. Уже записанные тексты (журналы целей, правок) остаются на языке записи.
  bool setAppLanguage(String code) {
    if (!kLanguages.contains(code)) return _reject('setAppLanguage', '!kLanguages.contains(code)');
    AppLog.i('data', 'language changed', {'from': language, 'to': code});
    _commit(() => _d.language = code);
    return true;
  }

  /// Меняет обозначение валюты. Суммы НЕ пересчитываются: курс неизвестен, а выдумывать его нельзя.
  bool setCurrency(String code) {
    if (currencyByCode(code) == null) return _reject('setCurrency', 'currencyByCode(code) == null');
    AppLog.i('data', 'currency changed (amounts not converted)', {'from': _d.currency, 'to': code});
    _commit(() => _d.currency = code);
    return true;
  }

  /// Как обращаться; пусто — без имени.
  bool setUserName(String name) {
    final n = _cleanName(name);
    if (n.length > maxUserName) return _reject('setUserName', 'n.length > maxUserName');
    _commit(() => _d.userName = n);
    return true;
  }

  /// Цель по шагам на день; null снимает: заводской цели нет, её ставит человек.
  bool setStepsGoal(int? v) {
    if (v != null && (v < 1 || v > 100000)) return _reject('setStepsGoal', 'v < 1 || v > 100000');
    _commit(() => _d.stepsGoal = v);
    return true;
  }

  /// Цель по белку на день, г; null снимает.
  bool setProteinGoal(int? v) {
    if (v != null && (v < 1 || v > 1000)) return _reject('setProteinGoal', 'v < 1 || v > 1000');
    _commit(() => _d.proteinGoal = v);
    return true;
  }

  /// Завершает знакомство. Необязательные значения применяются, только если заданы и допустимы.
  /// [demo] заменяет данные примерами (только для «пустого» приложения — иначе пользовательские данные не трогаются).
  void completeOnboarding({
    String userName = '',
    int? stepsGoal,
    int? proteinGoal,
    int? netWorth,
    int? income,
    int? expense,
    bool demo = false,
  }) {
    final name = _cleanName(userName);
    final ignored = [
      if (name.length > maxUserName) 'userName',
      if (stepsGoal != null && (stepsGoal < 1 || stepsGoal > 100000)) 'stepsGoal',
      if (proteinGoal != null && (proteinGoal < 1 || proteinGoal > 1000)) 'proteinGoal',
      if (income != null && income < 0) 'income',
      if (expense != null && expense < 0) 'expense',
    ];
    if (ignored.isNotEmpty) AppLog.w('data', 'onboarding values out of range — ignored', {'fields': ignored});
    if (demo && !isBlank) AppLog.w('data', 'demo data not applied: the app already has data');
    AppLog.i('data', 'onboarding completed', {'demo': demo && isBlank});
    _commit(() {
      if (demo && isBlank) _replaceKeepingSettings(AppData.defaults(now: _clock()));
      if (name.length <= maxUserName) _d.userName = name;
      if (stepsGoal != null && stepsGoal >= 1 && stepsGoal <= 100000) _d.stepsGoal = stepsGoal;
      if (proteinGoal != null && proteinGoal >= 1 && proteinGoal <= 1000) _d.proteinGoal = proteinGoal;
      if (netWorth != null && _d.accounts.isEmpty) _d.netWorth = netWorth; // при счетах капитал — их остатки
      if (income != null && income >= 0) _d.monthlyIncome = income;
      if (expense != null && expense >= 0) _d.monthlyExpense = expense;
      _d.onboardingDone = true;
    });
  }

  /// Показать знакомство снова (данные не затрагиваются).
  void restartOnboarding() {
    AppLog.i('data', 'onboarding restarted');
    _commit(() => _d.onboardingDone = false);
  }

  /// Сбросить все данные: пустое состояние или примеры. Имя, цели дня, скрытые разделы и подключение Health Connect сохраняются.
  void resetAllData({bool demo = false}) {
    AppLog.w('data', 'all data reset by the user', {'demo': demo, 'events': _d.events.length, 'transactions': _d.transactions.length, 'goals': _d.goals.length});
    _commit(() => _replaceKeepingSettings(demo ? AppData.defaults(now: _clock()) : AppData.blank(now: _clock())));
  }

  void _replaceKeepingSettings(AppData fresh) {
    _pending.markFull();
    fresh
      ..userName = _d.userName
      ..stepsGoal = _d.stepsGoal
      ..proteinGoal = _d.proteinGoal
      ..healthEnabled = _d.healthEnabled
      ..currency = _d.currency
      ..language = _d.language
      ..heightCm = _d.heightCm
      ..bodyGoal = _d.bodyGoal
      ..hiddenSections = _d.hiddenSections
      ..lastHealthSyncMs = _d.lastHealthSyncMs
      ..onboardingDone = true;
    _d = fresh;
  }
}
