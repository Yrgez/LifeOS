// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get afterWeeklyReview => 'по итогам обзора недели';

  @override
  String get appTitle => 'Catenna';

  @override
  String approxDays(Object p0) {
    return '≈ $p0 дн';
  }

  @override
  String approxHours(Object p0) {
    return '≈ $p0 ч';
  }

  @override
  String get attFocused => 'В фокусе';

  @override
  String get attScattered => 'Урывками';

  @override
  String backupNoFolderAccess(Object p0) {
    return 'нет доступа к папке «$p0» — выберите её заново';
  }

  @override
  String get backupNoPassword => 'пароль копий не найден — задайте его заново';

  @override
  String get backupPartialData =>
      'данные прочитаны не полностью — копия не делается, прежние копии сохранены';

  @override
  String backupWriteFailed(Object p0) {
    return 'копия не записана: $p0';
  }

  @override
  String get backupsFolderDefault => 'копии';

  @override
  String get bill => 'Счёт';

  @override
  String get billMonthly => 'каждый месяц';

  @override
  String get billOnce => 'разово';

  @override
  String billTxNote(Object p0) {
    return 'Счёт: $p0';
  }

  @override
  String get billYearly => 'каждый год';

  @override
  String get bmiNormal => 'норма';

  @override
  String get bmiObese => 'ожирение';

  @override
  String get bmiOver => 'выше нормы';

  @override
  String get bmiUnder => 'ниже нормы';

  @override
  String get bodyGoalGain => 'Набор';

  @override
  String get bodyGoalLose => 'Похудение';

  @override
  String get bodyGoalMaintain => 'Поддержание';

  @override
  String get buildDev => 'сборка для разработки';

  @override
  String get catFood => 'Еда';

  @override
  String get catFun => 'Развлечения';

  @override
  String get catHealth => 'Здоровье';

  @override
  String get catHousing => 'Жильё';

  @override
  String get catInvest => 'Проценты и инвестиции';

  @override
  String get catOther => 'Прочее';

  @override
  String get catSalary => 'Зарплата';

  @override
  String get catShopping => 'Покупки';

  @override
  String get catSideIncome => 'Подработка';

  @override
  String get catSubscriptions => 'Подписки';

  @override
  String get catTransport => 'Транспорт';

  @override
  String chartSummary(Object p0, Object p1, Object p2, Object p3, Object p4) {
    return 'точек: $p0; первое $p1, последнее $p2, наименьшее $p3, наибольшее $p4';
  }

  @override
  String get checkIn => 'Отметка дня';

  @override
  String get checkinScaleHint => '1 — тяжёлый, 3 — обычный, 5 — отличный';

  @override
  String chronGoal(Object p0) {
    return 'Цель «$p0»';
  }

  @override
  String get chronProcessStarted => 'Начат процесс';

  @override
  String chronProcessStatus(Object p0) {
    return 'Процесс $p0';
  }

  @override
  String cpIncome(Object p0) {
    return 'Доход ≥ $p0 / мес';
  }

  @override
  String cpNetWorth(Object p0) {
    return 'Капитал ≥ $p0';
  }

  @override
  String cpOneRm(Object p0, Object p1) {
    return 'Расчётный 1RM «$p0» ≥ $p1 кг';
  }

  @override
  String get csvActiveKcal => 'активные ккал';

  @override
  String get csvActivitySource => 'источник активности';

  @override
  String get csvAmount => 'сумма';

  @override
  String get csvAttention => 'внимание';

  @override
  String get csvCategory => 'категория';

  @override
  String get csvDay => 'день';

  @override
  String get csvDimensions => 'измерения';

  @override
  String get csvEnergy => 'энергия';

  @override
  String get csvEst1rm => 'расчётный 1RM';

  @override
  String get csvExpense => 'расход';

  @override
  String get csvGoals => 'цели';

  @override
  String get csvGraphNodes => 'узлы графа';

  @override
  String get csvImport => 'импорт';

  @override
  String get csvInNetWorth => 'в капитале';

  @override
  String get csvIncome => 'доход';

  @override
  String get csvKind => 'вид';

  @override
  String get csvManual => 'вручную';

  @override
  String get csvMinutes => 'минуты';

  @override
  String get csvMoney => 'деньги';

  @override
  String get csvMuscleGroup => 'группа мышц';

  @override
  String get csvNetWorth => 'капитал';

  @override
  String get csvNo => 'нет';

  @override
  String get csvNote => 'заметка';

  @override
  String get csvProcesses => 'процессы';

  @override
  String get csvProteinG => 'белок г';

  @override
  String get csvRating => 'оценка';

  @override
  String get csvRecorded => 'записано';

  @override
  String get csvRecurring => 'повтор';

  @override
  String get csvReps => 'повторы';

  @override
  String get csvSleepMin => 'сон мин';

  @override
  String get csvSource => 'источник';

  @override
  String get csvSteps => 'шаги';

  @override
  String get csvSupersedes => 'заменяет';

  @override
  String get csvTags => 'метки';

  @override
  String get csvTitle => 'название';

  @override
  String get csvType => 'тип';

  @override
  String get csvVoided => 'отменено';

  @override
  String get csvWeightKg => 'вес кг';

  @override
  String get csvWhen => 'когда';

  @override
  String get csvYes => 'да';

  @override
  String get damagedAccounts => 'счета';

  @override
  String get damagedBills => 'счета к оплате';

  @override
  String get damagedCategories => 'категории';

  @override
  String get damagedCheckins => 'отметки дня';

  @override
  String get damagedDays => 'дни';

  @override
  String get damagedEvents => 'события';

  @override
  String get damagedExperiments => 'эксперименты';

  @override
  String get damagedGoals => 'цели';

  @override
  String get damagedGraph => 'граф';

  @override
  String get damagedImportRules => 'правила выписки';

  @override
  String get damagedProcesses => 'процессы';

  @override
  String get damagedRecurring => 'повторяющиеся операции';

  @override
  String get damagedSets => 'подходы';

  @override
  String get damagedSettings => 'настройки';

  @override
  String get damagedTasks => 'задачи';

  @override
  String get damagedTransactions => 'операции';

  @override
  String get damagedWeight => 'вес';

  @override
  String dataUnchangedSuffix(Object p0) {
    return '$p0\nДанные не изменены.';
  }

  @override
  String dayRatingOf(Object p0, Object p1) {
    return 'день $p0 из $p1';
  }

  @override
  String daysAgo(int p0) {
    return '$p0 дн. назад';
  }

  @override
  String get demoCp1 => 'Пройти аудит навыков и System Design';

  @override
  String get demoCp2 => 'Грейд Lead / Head (ЗП 380 000 ₽)';

  @override
  String get demoCp3 => 'Запустить 2-й поток дохода (консалтинг)';

  @override
  String get demoCp4 => 'Оффер на 500к+ с бонусами';

  @override
  String get demoCp5 => 'Жим 90 кг на 5 повторов';

  @override
  String get demoCp6 => 'Пробежать 10 км без остановки';

  @override
  String get demoCp7 => 'Жим 100 кг на 1 раз';

  @override
  String get demoCp8 => 'Финиш полумарафона (21.1 км)';

  @override
  String get demoGoal1 => 'Карьерный левел-ап: доход 500 000 ₽ / мес';

  @override
  String get demoGoal1Cat => 'Карьера и Финансы';

  @override
  String get demoGoal2 => 'Спорт: Жим 100 кг и Полумарафон';

  @override
  String get demoGoal2Cat => 'Спорт и Тело';

  @override
  String get demoNodeBench => 'Цель: Жим 100';

  @override
  String get demoNodeCushion => 'Подушка 1М';

  @override
  String get demoNodeGoal500 => 'Цель: 500к';

  @override
  String get demoNodeSleep => 'Сон / Отдых';

  @override
  String get demoSet1 => '14кг × 15';

  @override
  String get demoSet10 => '120кг × 8';

  @override
  String get demoSet11 => 'Шраги 90кг × 12';

  @override
  String get demoSet12 => 'Подтягивания +20кг × 6';

  @override
  String get demoSet13 => 'Французский жим 45кг × 8';

  @override
  String get demoSet14 => 'Мостик 140кг × 10';

  @override
  String get demoSet15 => 'Мертвая тяга 120кг × 8';

  @override
  String get demoSet16 => 'Подъемы 100кг × 15';

  @override
  String get demoSet2 => '16кг × 12';

  @override
  String get demoSet3 => '80кг × 12';

  @override
  String get demoSet4 => '100кг × 6';

  @override
  String get demoSet5 => 'Скручивания +15кг × 20';

  @override
  String get demoSet6 => '35кг × 10';

  @override
  String get demoSet7 => '40кг × 8';

  @override
  String get demoSet8 => 'Хват 40кг × 40с';

  @override
  String get demoSet9 => '100кг × 10';

  @override
  String get demoUserName => 'Александр';

  @override
  String get dimBody => 'Тело';

  @override
  String get dimMaterial => 'Материальное';

  @override
  String get dimMind => 'Разум';

  @override
  String dueInDays(int p0) {
    return 'через $p0 дн.';
  }

  @override
  String get dueToday => 'сегодня';

  @override
  String get dueTomorrow => 'завтра';

  @override
  String get edgeConflicts => 'Мешает';

  @override
  String get edgeRelated => 'Связаны';

  @override
  String get edgeSupports => 'Помогает';

  @override
  String get encChangeFailed =>
      'Не удалось изменить шифрование. Данные не изменены.';

  @override
  String get encUnavailable => 'Шифрование базы недоступно на этом устройстве';

  @override
  String get goal => 'Цель';

  @override
  String get goalCategoryDefault => 'Стратегия';

  @override
  String get healthDenied => 'Доступ к Health Connect не выдан';

  @override
  String get healthNoAccess =>
      'Нет доступа к Health Connect — подключите заново';

  @override
  String get healthReadFailed => 'Не удалось прочитать данные Health Connect';

  @override
  String get healthRequestFailed =>
      'Не удалось открыть запрос разрешений. Проверьте, что Health Connect установлен';

  @override
  String hoursAgo(Object p0) {
    return '$p0ч назад';
  }

  @override
  String hoursShort(Object p0) {
    return '$p0 ч';
  }

  @override
  String get justNow => 'Только что';

  @override
  String get kg => 'кг';

  @override
  String kgValue(Object p0) {
    return '$p0 кг';
  }

  @override
  String get kindAction => 'Действие';

  @override
  String get kindChange => 'Изменение';

  @override
  String get kindDecision => 'Решение';

  @override
  String get kindEventLabel => 'Событие';

  @override
  String get kindMilestone => 'Веха';

  @override
  String get kindObservation => 'Наблюдение';

  @override
  String get kindReview => 'Обзор';

  @override
  String get kindTransactionLabel => 'Операция';

  @override
  String get linkNoSharedEvents => 'событий, связанных с обоими, нет';

  @override
  String get linkProcessServesGoal => 'процесс указан для этой цели';

  @override
  String linkSharedEvents(Object p0) {
    return 'событий, связанных с обоими: $p0';
  }

  @override
  String get lockAuthFailed =>
      'Не удалось подтвердить личность. Попробуйте ещё раз.';

  @override
  String get lockConfirmDisable => 'Подтвердите, чтобы отключить блокировку';

  @override
  String get lockConfirmEnable => 'Подтвердите, чтобы включить блокировку';

  @override
  String get lockNoScreenLock =>
      'На устройстве не настроена защита экрана — блокировка приложения отключена.';

  @override
  String get lockSetupFirst =>
      'Сначала настройте на устройстве биометрию или PIN/пароль экрана.';

  @override
  String get lockTooManyAttempts =>
      'Слишком много попыток. Подождите или разблокируйте телефон другим способом.';

  @override
  String get lockUnlockReason => 'Разблокируйте Catenna';

  @override
  String logCpAdded(Object p0) {
    return 'Чекпоинт добавлен: «$p0»';
  }

  @override
  String logCpDone(Object p0) {
    return 'Чекпоинт выполнен: «$p0»';
  }

  @override
  String logCpRemoved(Object p0) {
    return 'Чекпоинт удалён: «$p0»';
  }

  @override
  String logCpUndone(Object p0) {
    return 'Чекпоинт снова не выполнен: «$p0»';
  }

  @override
  String get logGoalAchieved => 'Цель достигнута';

  @override
  String logGoalCategory(Object p0, Object p1) {
    return 'Категория: $p0 → $p1';
  }

  @override
  String get logGoalClosed => 'Цель закрыта';

  @override
  String logGoalClosedWhy(Object p0) {
    return 'Цель закрыта: $p0';
  }

  @override
  String logGoalDeadline(Object p0, Object p1) {
    return 'Срок: $p0 → $p1';
  }

  @override
  String logGoalPlan(Object p0, Object p1) {
    return 'План ресурсов: $p0 → $p1';
  }

  @override
  String get logGoalReopened => 'Цель снова открыта';

  @override
  String get logGoalSet => 'Цель поставлена';

  @override
  String get logGoalUndone =>
      'Цель снова не выполнена (изменились чекпоинты или исправлены данные)';

  @override
  String logGoalWording(Object p0, Object p1) {
    return 'Формулировка: «$p0» → «$p1»';
  }

  @override
  String mdChronicleTitle(Object p0) {
    return '# Хроника$p0';
  }

  @override
  String mdExported(Object p0) {
    return 'Выгружено из Catenna $p0. Только записанные факты; «нет данных» не означает ноль.';
  }

  @override
  String mdNetWorth(Object p0) {
    return 'капитал $p0';
  }

  @override
  String mdOpenProcesses(Object p0) {
    return '---\nИдут процессы: $p0.';
  }

  @override
  String mdSleep(Object p0) {
    return 'сон $p0 мин';
  }

  @override
  String mdSteps(Object p0) {
    return 'шаги $p0';
  }

  @override
  String memOneRm(Object p0, Object p1, Object p2) {
    return '1RM, $p0: $p1 → сейчас $p2 кг';
  }

  @override
  String memProcessStarted(Object p0) {
    return 'Начат процесс «$p0»';
  }

  @override
  String memSteps(Object p0) {
    return 'Шаги в тот день: $p0';
  }

  @override
  String memWeight(Object p0, Object p1) {
    return 'Вес $p0 → сейчас $p1';
  }

  @override
  String get metricDayRating => 'Оценка дня (1–5)';

  @override
  String get metricEnergy => 'Энергия в событиях (1–5)';

  @override
  String get metricKcal => 'Активные ккал за день';

  @override
  String get metricProcessEvents => 'События процесса';

  @override
  String get metricProtein => 'Белок за день';

  @override
  String get metricSleep => 'Сон за ночь';

  @override
  String get metricSteps => 'Шаги за день';

  @override
  String get metricWeight => 'Вес';

  @override
  String milestoneGoalAchieved(Object p0) {
    return 'Достигнута цель: $p0';
  }

  @override
  String get muscleAbs => 'Пресс и Кор';

  @override
  String get muscleBiceps => 'Бицепс';

  @override
  String get muscleCalves => 'Икроножные';

  @override
  String get muscleChest => 'Грудные мышцы';

  @override
  String get muscleDelts => 'Дельтовидные';

  @override
  String get muscleForearms => 'Предплечья';

  @override
  String get muscleGlutes => 'Ягодичные';

  @override
  String get muscleHamstrings => 'Бицепс бедра';

  @override
  String get muscleLats => 'Широчайшие спины';

  @override
  String get muscleQuads => 'Квадрицепсы';

  @override
  String get muscleTraps => 'Трапеции';

  @override
  String get muscleTriceps => 'Трицепс';

  @override
  String get netWorth => 'Капитал';

  @override
  String get noData => 'нет данных';

  @override
  String get noDeadline => 'без срока';

  @override
  String get nodeChest => 'Грудь';

  @override
  String get notTrainedYet => 'Не тренировалась';

  @override
  String noteCategory(Object p0) {
    return 'Категория: $p0';
  }

  @override
  String noteMonthOnly(Object p0) {
    return 'Дата: известен только месяц ($p0)';
  }

  @override
  String get operationInProgress => 'Операция уже выполняется';

  @override
  String overdueByDays(int p0) {
    return 'просрочен на $p0 дн.';
  }

  @override
  String get perMonth => 'в месяц';

  @override
  String get perWeek => 'в неделю';

  @override
  String get period30 => '30 дней';

  @override
  String get period7 => '7 дней';

  @override
  String get period90 => '90 дней';

  @override
  String get periodYear => 'Год';

  @override
  String get phraseCompleted => 'завершён:';

  @override
  String get phrasePaused => 'на паузе:';

  @override
  String get phraseResumed => 'возобновлён';

  @override
  String get phraseStopped => 'прекращён:';

  @override
  String get planNotSet => 'не задан';

  @override
  String get process => 'Процесс';

  @override
  String get protein => 'Белок';

  @override
  String ratingDays(Object p0, Object p1) {
    return '$p0 — $p1 дн.';
  }

  @override
  String get rejAmount => 'не распознана сумма';

  @override
  String rejDate(Object p0) {
    return 'не распознана дата «$p0»';
  }

  @override
  String get rejFuture => 'дата в будущем';

  @override
  String get rejZero => 'нулевая сумма';

  @override
  String remBillOverdue(Object p0) {
    return 'Срок оплаты прошёл$p0';
  }

  @override
  String remBillToday(Object p0) {
    return 'Сегодня срок оплаты$p0';
  }

  @override
  String remBillTomorrow(Object p0) {
    return 'Завтра срок оплаты$p0';
  }

  @override
  String get remCheckinBody =>
      'Оценка дня — одно нажатие, метки и строка — по желанию';

  @override
  String get remCheckinTitle => 'Как прошёл день?';

  @override
  String get remReviewBody => 'Факты за 7 дней и три вопроса — пара минут';

  @override
  String get resetFailed => 'Не удалось сбросить хранилище';

  @override
  String get resetUnavailable => 'Сброс хранилища недоступен';

  @override
  String reviewEventTitle(Object p0, Object p1, Object p2, Object p3) {
    return 'Обзор недели $p0.$p1–$p2.$p3';
  }

  @override
  String get reviewQ1 => 'Что получилось?';

  @override
  String get reviewQ2 => 'Что мешало?';

  @override
  String get reviewQ3 => 'Что меняю на следующей неделе?';

  @override
  String rhythmNow(Object p0, Object p1, Object p2) {
    return '$p0 $p1 из $p2';
  }

  @override
  String get secBills => 'Счета к оплате';

  @override
  String get secBillsHint => 'Материальное и «Сегодня»: ближайшие платежи';

  @override
  String get secCheckinHint => '«Сегодня»: вечерний вопрос «Как прошёл день?»';

  @override
  String get secExperiments => 'Эксперименты';

  @override
  String get secExperimentsHint => 'Разум и «Сегодня»';

  @override
  String get secGraph => 'Граф связей';

  @override
  String get secOnThisDay => '«В этот день»';

  @override
  String get secOnThisDayHint => '«Сегодня»: что было год или месяц назад';

  @override
  String get secReviewHint => '«Сегодня»: напоминание раз в 7 дней';

  @override
  String get secSalary => 'Рост зарплаты';

  @override
  String get secSalaryHint => 'Материальное: график и точки зарплаты';

  @override
  String get secSteps => 'Шаги и активность';

  @override
  String get secStepsHint => '«Сегодня»: плитка шагов';

  @override
  String get secTasks => 'Задачи';

  @override
  String get secTasksHint => '«Сегодня»: задачи на день';

  @override
  String get secWeight => 'Вес и ИМТ';

  @override
  String get secWeightHint => 'Тело: вес, ИМТ, цель по весу';

  @override
  String get secWorkouts => 'Тренировки';

  @override
  String get secWorkoutsHint =>
      'Тело: карта мышц, журнал подходов, сравнение метрик; «Сегодня»: восстановление';

  @override
  String setLabel(Object p0, Object p1) {
    return '$p0кг × $p1';
  }

  @override
  String get statusActive => 'Идёт';

  @override
  String get statusCompleted => 'Завершён';

  @override
  String get statusPaused => 'На паузе';

  @override
  String get statusStopped => 'Прекращён';

  @override
  String get steps => 'Шаги';

  @override
  String get storageCheckFailed =>
      'Проверка базы после шифрования не завершилась — изменения не сохраняются. Перезапустите приложение; если не поможет — восстановите данные из копии (Настройки).';

  @override
  String get storageTooNew =>
      'Данные записаны более новой версией приложения — обновите его. Изменения не сохраняются.';

  @override
  String get storageUnavailable =>
      'Хранилище недоступно — изменения не сохраняются, чтобы не затереть данные. Перезапустите приложение.';

  @override
  String get storageUnavailableShort =>
      'Хранилище недоступно — изменения не сохраняются.';

  @override
  String get task => 'Задача';

  @override
  String get taskCancelledShort => 'отменена';

  @override
  String get taskDoneShort => 'сделано';

  @override
  String get thisMonth => 'в этом месяце';

  @override
  String get thisWeek => 'на этой неделе';

  @override
  String timesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n раза',
      many: '$n раз',
      few: '$n раза',
      one: '$n раз',
    );
    return '$_temp0';
  }

  @override
  String versionBuild(Object p0, Object p1) {
    return '$p0 (сборка $p1)';
  }

  @override
  String wasAmount(Object p0, Object p1) {
    return 'сумма $p0$p1';
  }

  @override
  String wasCategory(Object p0) {
    return 'категория «$p0»';
  }

  @override
  String wasDate(Object p0) {
    return 'дата $p0';
  }

  @override
  String get wasInNetWorth => 'в капитале';

  @override
  String get wasNoNote => 'без заметки';

  @override
  String wasNote(Object p0) {
    return 'заметка «$p0»';
  }

  @override
  String get wasOutOfNetWorth => 'вне капитала';

  @override
  String wasPrefix(Object p0) {
    return 'Было: $p0';
  }

  @override
  String get weekReview => 'Обзор недели';

  @override
  String workoutEventNote(Object p0, Object p1) {
    return 'Подходов: $p0 · объём $p1 кг (из журнала тренировок)';
  }

  @override
  String workoutEventTitle(Object p0) {
    return 'Тренировка: $p0';
  }
}
