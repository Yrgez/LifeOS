// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get aboutCaps => 'О ПРИЛОЖЕНИИ';

  @override
  String get account => 'Счёт';

  @override
  String accountDeleteMsg(Object? p0, Object? p1, Object? p2) {
    return 'Счёт «$p0» и история его остатков ($p1) будут удалены навсегда.$p2';
  }

  @override
  String get accountDeleteQ => 'Удалить счёт?';

  @override
  String get accountKindsHint => 'Вклад, брокер, карта, наличные';

  @override
  String get accountNew => 'Новый счёт';

  @override
  String get accountsEmpty =>
      'Добавьте счета — капитал будет считаться по их остаткам, с датой каждого.';

  @override
  String get actions => 'Действия';

  @override
  String get activeAndPausedCaps => 'ИДУТ И НА ПАУЗЕ';

  @override
  String get activeCaloriesKcal => 'Активные калории (ккал)';

  @override
  String get activitySummary => 'Сводка активности дня';

  @override
  String get add => 'Добавить';

  @override
  String get addLower => 'добавить';

  @override
  String get addSet => '+ Подход';

  @override
  String get after => 'ПОСЛЕ';

  @override
  String get afterBackground => 'После ухода в фон';

  @override
  String afterStarts(Object? p0) {
    return 'ПОСЛЕ\nначнётся $p0';
  }

  @override
  String get afterWeeklyReview => 'по итогам обзора недели';

  @override
  String get all => 'Все';

  @override
  String allMilestones(Object? p0) {
    return 'Все вехи ($p0)';
  }

  @override
  String get allOnGraph => 'Все процессы и цели уже на графе';

  @override
  String allProcesses(Object? p0) {
    return 'Все процессы ($p0)';
  }

  @override
  String get allTasks => 'Все задачи';

  @override
  String get allow => 'Разрешить';

  @override
  String get allowNotificationsHint =>
      'Если Android не спросит сам, откроются его настройки уведомлений для Catenna';

  @override
  String get almostDone => 'Почти готово';

  @override
  String get almostDoneBody =>
      'Подключите Health Connect, чтобы шаги и калории подтягивались сами, и выберите, с чего начать.';

  @override
  String alreadyLoaded(Object? p0) {
    return 'Уже загружены раньше — пропускаются: $p0';
  }

  @override
  String amountCur(Object? p0) {
    return 'Сумма, $p0';
  }

  @override
  String andAllVersions(Object? p0) {
    return ' и все его версии ($p0)';
  }

  @override
  String andMore(Object? p0) {
    return '…и ещё $p0';
  }

  @override
  String get appLock => 'Блокировка приложения';

  @override
  String get appLockOffHint => 'Запрашивать биометрию или PIN при открытии';

  @override
  String get appLockOnHint =>
      'Биометрия или PIN при запуске, возврате и перед выгрузкой данных';

  @override
  String get apply => 'Применить';

  @override
  String approxDays(Object? p0) {
    return '≈ $p0 дн.';
  }

  @override
  String approxHours(Object? p0) {
    return '≈ $p0 ч';
  }

  @override
  String approxMinutes(Object? p0) {
    return '~$p0 мин';
  }

  @override
  String get archive => 'В архив';

  @override
  String get archivedShort => 'в архиве';

  @override
  String get archivedSuffix => ' · в архиве';

  @override
  String get arrangeInCircle => 'Расставить по кругу';

  @override
  String atTime(Object? p0) {
    return 'в $p0';
  }

  @override
  String get attFocused => 'В фокусе';

  @override
  String get attScattered => 'Урывками';

  @override
  String attentionLine(Object? p0, Object? p1, Object? p2) {
    return 'Внимание: в фокусе $p0 · урывками $p1$p2';
  }

  @override
  String attentionMarked(Object? p0, Object? p1) {
    return ' (отмечено в $p0 из $p1 со временем)';
  }

  @override
  String get authFailedShort => 'Не удалось подтвердить личность';

  @override
  String autoBackupIntro(Object? p0) {
    return 'Данные хранятся только на телефоне. Автокопия раз в выбранный срок кладёт зашифрованную копию в папку, которую вы укажете. Облачная подойдёт, если её показывает системный выбор папки. Хранятся последние $p0 копий.';
  }

  @override
  String get autoByMetric => 'отмечается сам по метрике';

  @override
  String get autoCanBeEmpty => 'Для автоматического можно оставить пустым';

  @override
  String get autoIncome => 'Авто: доход в месяц ≥';

  @override
  String get autoNetWorth => 'Авто: капитал ≥';

  @override
  String get autoOneRm => 'Авто: расчётный 1RM ≥';

  @override
  String get back => 'Назад';

  @override
  String get back2 => 'Сзади';

  @override
  String get backLower => 'сзади';

  @override
  String get backingUp => 'Резервная копия…';

  @override
  String get backupBadHeader => 'Повреждён заголовок копии';

  @override
  String get backupCaps => 'РЕЗЕРВНАЯ КОПИЯ';

  @override
  String get backupDestination => 'Куда';

  @override
  String get backupEncrypted => 'Копия зашифрована';

  @override
  String get backupExport => 'Экспорт резервной копии';

  @override
  String get backupExportHint => 'Файлом или в буфер обмена, с паролем или без';

  @override
  String get backupFailed => 'Автокопия не получилась';

  @override
  String backupFileSaved(Object? p0) {
    return 'Копия «$p0» сохранена';
  }

  @override
  String backupFileSavedEncrypted(Object? p0) {
    return 'Зашифрованная копия «$p0» сохранена. Не забудьте пароль — восстановить его нельзя';
  }

  @override
  String get backupFolder => 'Папка для копий';

  @override
  String get backupImport => 'Импорт резервной копии';

  @override
  String backupNoFolderAccess(Object? p0) {
    return 'нет доступа к папке «$p0» — выберите её заново';
  }

  @override
  String get backupNoPassword => 'пароль копий не найден — задайте его заново';

  @override
  String get backupNotConfirmed =>
      'Копия записана, но папка не подтвердила её целиком — прежние копии сохранены. Проверьте папку и свободное место.';

  @override
  String get backupNotEncrypted => 'Это не зашифрованная копия Catenna';

  @override
  String backupNotWritten(Object? p0) {
    return 'Копия не записана: $p0';
  }

  @override
  String get backupNow => 'Сделать копию сейчас';

  @override
  String get backupOtherVersion => 'Копия создана другой версией приложения';

  @override
  String get backupPartialData =>
      'данные прочитаны не полностью — копия не делается, прежние копии сохранены';

  @override
  String get backupPassword => 'Пароль резервных копий';

  @override
  String get backupPasswordShort => 'Пароль копий';

  @override
  String get backupReadFailed =>
      'Не удалось прочитать копию — данные не изменены';

  @override
  String get backupSaveFailed => 'Не удалось сохранить файл копии';

  @override
  String get backupToClipboard => 'В буфер обмена';

  @override
  String get backupToFile => 'Файлом (рекомендуется)';

  @override
  String get backupTooBigForClipboard =>
      'Копия не помещается в буфер обмена — сохраните её файлом';

  @override
  String backupWriteFailed(Object? p0) {
    return 'копия не записана: $p0';
  }

  @override
  String backupWritten(Object? p0) {
    return 'Копия записана: $p0';
  }

  @override
  String get backupWrongPassword => 'Неверный пароль или копия повреждена';

  @override
  String get backupsFolderDefault => 'копии';

  @override
  String get balanceCaps => 'БАЛАНС';

  @override
  String balanceNowCur(Object? p0) {
    return 'Остаток сейчас, $p0';
  }

  @override
  String get barLengthTime => 'Длина полосы — указанное время.';

  @override
  String get before => 'ДО';

  @override
  String get bestHighest => 'наибольший';

  @override
  String get bestMonth => 'лучший месяц';

  @override
  String get bestRecord => 'рекорд';

  @override
  String bestVolumeDay(Object? p0, Object? p1) {
    return '  •  лучший день по объёму: $p0 кг ($p1)';
  }

  @override
  String get bill => 'Счёт к оплате';

  @override
  String get billAmountHelp => 'Пусто — сумма каждый раз разная';

  @override
  String get billDeadlines => 'Сроки счетов';

  @override
  String billDeleteMsg(Object? p0) {
    return '«$p0» и история его оплат будут удалены. Операции расхода останутся в журнале. Чтобы просто перестать платить — «В архив».';
  }

  @override
  String get billDeleteQ => 'Удалить счёт?';

  @override
  String get billMonthly => 'каждый месяц';

  @override
  String get billNew => 'Новый счёт к оплате';

  @override
  String get billNextDue => 'Ближайший срок';

  @override
  String get billNotSaved => 'Счёт не сохранён: проверьте данные';

  @override
  String get billOnce => 'разово';

  @override
  String billPaidLine(Object? p0, Object? p1, Object? p2) {
    return '$p0: срок $p1 оплачен$p2';
  }

  @override
  String billPaidTxSuffix(Object? p0) {
    return ' · операция $p0';
  }

  @override
  String get billPayAmountHelp => 'Пусто — отметить оплату без операции';

  @override
  String billPayment(Object? p0) {
    return 'Оплата: $p0';
  }

  @override
  String get billTitleHelp => 'Например, интернет, аренда, страховка';

  @override
  String billTxNote(Object? p0) {
    return 'Счёт: $p0';
  }

  @override
  String get billUndoLastPayment => 'Отменить последнюю оплату';

  @override
  String get billUndoPayment => 'Отменить оплату';

  @override
  String get billUndoPaymentMsg =>
      'Запись об оплате и созданная ею операция будут удалены.';

  @override
  String get billUndoPaymentQ => 'Отменить последнюю оплату?';

  @override
  String get billYearly => 'каждый год';

  @override
  String get billsEmpty =>
      'Счетов нет. Добавьте то, что платится регулярно: интернет, аренду, страховку, подписки.';

  @override
  String get billsHint =>
      'Интернет, аренда, страховка — срок и сумма перед глазами';

  @override
  String get bmi => 'ИМТ';

  @override
  String get bmiCaveat => 'Не учитывает мышцы и жир — грубый ориентир';

  @override
  String bmiLine(Object? p0, Object? p1) {
    return '$p0 · рост $p1 см';
  }

  @override
  String bmiMeasuredOn(Object? p0) {
    return 'Вес от $p0';
  }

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
  String get bodySectionsHidden =>
      'Разделы «Вес и ИМТ» и «Тренировки» скрыты. Включить — в настройках, «Разделы». События и процессы тела по-прежнему в «Событиях» и Хронике.';

  @override
  String get bodySubtitle => 'Вес, восстановление, тренировки';

  @override
  String get buildDev => 'сборка для разработки';

  @override
  String get buildFromProcesses => 'Собрать из процессов и целей';

  @override
  String get byDays => 'дням';

  @override
  String get byDimensionCaps => 'ПО ИЗМЕРЕНИЯМ';

  @override
  String get byPlan => 'по плану';

  @override
  String get byProcessCaps => 'ПО ПРОЦЕССАМ';

  @override
  String get byWeeks => 'неделям';

  @override
  String get calories => 'Калории';

  @override
  String get canBeEmpty => 'Можно оставить пустым';

  @override
  String get cancel => 'Отмена';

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
  String get catTransferIn => 'Перевод себе: пришло';

  @override
  String get catTransferOut => 'Перевод себе: ушло';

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
  String get categoriesAndRules => 'Категории и правила';

  @override
  String get category => 'Категория';

  @override
  String get categoryDeleted => 'категория удалена';

  @override
  String get categoryEllipsis => 'Категория…';

  @override
  String get categoryExists => 'Не сохранено: такая категория уже есть';

  @override
  String get categoryFixLater =>
      'Категорию каждой операции можно поправить потом в журнале операций.';

  @override
  String categoryLine(Object? p0, Object? p1, Object? p2) {
    return '$p0 · операций $p1$p2';
  }

  @override
  String get categoryNew => 'Новая категория';

  @override
  String get catennaLocked => 'Приложение заблокировано';

  @override
  String chainLeadsTo(Object? p0, Object? p1, Object? p2) {
    return 'По цепочке связей ведёт к $p0: $p1$p2';
  }

  @override
  String get changeNetWorth => 'Менять капитал';

  @override
  String get changeNetWorthHint =>
      'Обычно выключено: в указанном капитале прошлые траты уже учтены';

  @override
  String chartSummary(
      Object? p0, Object? p1, Object? p2, Object? p3, Object? p4) {
    return 'точек: $p0; первое $p1, последнее $p2, наименьшее $p3, наибольшее $p4';
  }

  @override
  String get checkIn => 'Отметка дня';

  @override
  String checkinEditsSuffix(Object? p0, Object? p1) {
    return ' · правок: $p0, последняя $p1';
  }

  @override
  String get checkinNotSaved => 'Отметка не сохранена: проверьте метки и дату';

  @override
  String get checkinNoteHint => 'Одна строка о дне — необязательно';

  @override
  String checkinRecorded(Object? p0, Object? p1, Object? p2) {
    return 'Записано $p0 $p1$p2. Правка сохранится новой версией.';
  }

  @override
  String get checkinScaleHint => '1 — тяжёлый, 3 — обычный, 5 — отличный';

  @override
  String checkinsOf(Object? p0, Object? p1) {
    return 'Отметки дня · $p0 из $p1';
  }

  @override
  String get checkpointAdd => 'Добавить чекпоинт';

  @override
  String get checkpointDelete => 'Удалить чекпоинт';

  @override
  String get checkpointNew => 'Новый чекпоинт';

  @override
  String get checkpoints => 'Чекпоинты';

  @override
  String checkpointsOf(Object? p0, Object? p1) {
    return 'чекпоинтов $p0 из $p1';
  }

  @override
  String get chooseDateAmount => 'Выберите колонку даты и суммы.';

  @override
  String get chooseFile => 'Выбрать файл';

  @override
  String get chooseFolderAndPassword =>
      'Сначала выберите папку и задайте пароль';

  @override
  String get chosen => 'выбрана';

  @override
  String chronGoal(Object? p0) {
    return 'Цель «$p0»';
  }

  @override
  String get chronProcessStarted => 'Начат процесс';

  @override
  String chronProcessStatus(Object? p0) {
    return 'Процесс $p0';
  }

  @override
  String get chronicle => 'Хроника';

  @override
  String get chronicleEmpty =>
      'Хроника пока пуста. Она складывается сама: из событий, процессов, целей и состояния каждого дня.';

  @override
  String get chronicleMarkdown => 'Хроника (Markdown)';

  @override
  String get chronicleMarkdownHint => 'Текст: месяцы, дни, события и заметки';

  @override
  String get cleanStart => 'Чистый старт';

  @override
  String get cleanStartBody =>
      'Всё начнётся с нуля — вы заполните только то, что нужно.';

  @override
  String get clear => 'Очистить';

  @override
  String get clipboardEmpty =>
      'Буфер обмена пуст: скопируйте текст выписки (CSV)';

  @override
  String get close => 'Закрыть';

  @override
  String closedGoals(Object? p0) {
    return 'Закрытые цели ($p0)';
  }

  @override
  String closedOn(Object? p0) {
    return 'закрыта $p0';
  }

  @override
  String get columnAmountSigned => 'Сумма (±)';

  @override
  String get columnDate => 'Дата';

  @override
  String get columnDescription => 'Описание';

  @override
  String get columnIncoming => 'Поступление';

  @override
  String columnN(Object? p0) {
    return 'колонка $p0';
  }

  @override
  String get columnOutgoing => 'Списание';

  @override
  String get columnsCaps => 'КОЛОНКИ';

  @override
  String get columnsRecognized =>
      'Распознаны по названиям — поправьте, если нужно.';

  @override
  String get complete => 'Завершить';

  @override
  String get conclusionHint => 'Что заметили? Продолжите, бросите, поменяете?';

  @override
  String get conclusionSaved => 'Вывод сохранён';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get confirmIdentity => 'Подтвердите личность, чтобы продолжить';

  @override
  String get connect => 'Соединить';

  @override
  String get connectAction => 'Подключить';

  @override
  String get continueAction => 'Продолжить';

  @override
  String copiedToClipboard(Object? p0) {
    return '$p0 — в буфере обмена. Вставьте в файл или таблицу';
  }

  @override
  String copyFailed(Object? p0) {
    return 'Не удалось скопировать $p0 в буфер обмена';
  }

  @override
  String get copyFromClipboard => 'Восстановить из буфера обмена';

  @override
  String get copyFromClipboardHint =>
      'Обычная или зашифрованная; заменяет все данные';

  @override
  String get correctNewVersion => 'Исправить (новая версия)';

  @override
  String get countInNetWorth => 'Учитывать в капитале';

  @override
  String countedEventsCaps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n СОБЫТИЯ',
      many: '$n СОБЫТИЙ',
      few: '$n СОБЫТИЯ',
      one: '$n СОБЫТИЕ',
    );
    return 'УЧТЕНО: $_temp0';
  }

  @override
  String cpIncome(Object? p0) {
    return 'Доход ≥ $p0 / мес';
  }

  @override
  String cpNetWorth(Object? p0) {
    return 'Капитал ≥ $p0';
  }

  @override
  String cpOneRm(Object? p0, Object? p1) {
    return 'Расчётный 1RM «$p0» ≥ $p1 кг';
  }

  @override
  String get create => 'Создать';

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
  String get csvTransfer => 'перевод';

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
  String get currency => 'Валюта';

  @override
  String currencyChanged(Object? p0) {
    return 'Обозначение сменилось на $p0. Суммы не пересчитываются — курс приложению неизвестен.';
  }

  @override
  String currencyLine(Object? p0, Object? p1) {
    return '$p0 — $p1 (только обозначение)';
  }

  @override
  String get daily => 'ежедневно';

  @override
  String get dailyGoals => 'Цели на день';

  @override
  String get dailyGoalsBody =>
      'Цель по шагам видна на главном экране, цель по белку — в «Здоровье дня». Можно не указывать.';

  @override
  String get dailyGoalsCaps => 'ЦЕЛИ НА ДЕНЬ';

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
  String damagedProblem(Object? p0) {
    return 'Повреждены: $p0. Изменения не сохраняются, чтобы не затереть настоящие данные. Восстановите их из резервной копии (Настройки).';
  }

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
  String get dataCaps => 'ДАННЫЕ';

  @override
  String get dataFormat => 'Формат данных';

  @override
  String dataFormatLine(Object? p0) {
    return 'JSON v$p0 • хранилище SQLite';
  }

  @override
  String get dataOnlyHere =>
      'Данные только на этом телефоне. Настройте автокопию — это пара минут';

  @override
  String get dataReset => 'Данные сброшены';

  @override
  String get dateDayFirst => 'день, месяц (31/12)';

  @override
  String get dateMonthFirst => 'месяц, день (12/31)';

  @override
  String get dateOrder => 'Порядок в дате';

  @override
  String get dataRestored => 'Данные восстановлены';

  @override
  String get dateEllipsis => 'Дата…';

  @override
  String get datesCaption => 'СРОКИ';

  @override
  String get dayChecked => 'День отмечен';

  @override
  String get dayHealth => 'Здоровье дня';

  @override
  String dayOfDays(Object? p0, Object? p1) {
    return 'день $p0 из $p1';
  }

  @override
  String get dayOfMonth => 'Число месяца (1–31)';

  @override
  String dayRatingLine(Object? p0, Object? p1, Object? p2) {
    return '$p0: $p1 из $p2';
  }

  @override
  String dayRatingOf(Object? p0, Object? p1) {
    return 'оценка $p0 из $p1';
  }

  @override
  String get days28 => 'ДНИ С ПОДХОДАМИ ЗА 28 ДНЕЙ';

  @override
  String get days2Ago => '2 дня назад';

  @override
  String get days3Ago => '3 дня назад';

  @override
  String get days4Ago => '4 дня назад';

  @override
  String get days5Ago => '5 дней назад';

  @override
  String get days6Ago => '6 дней назад';

  @override
  String get days7Short => '7 дн.';

  @override
  String daysAgo(int p0) {
    return '$p0 дн. назад';
  }

  @override
  String daysAgoParen(int p0) {
    return ' ($p0 дн. назад)';
  }

  @override
  String daysLeftDate(int p0, Object? p1) {
    return 'Осталось $p0 дн. • $p1';
  }

  @override
  String daysRated(Object? p0, Object? p1) {
    return 'дней с оценкой: $p0 из $p1';
  }

  @override
  String daysWithData(Object? p0, Object? p1) {
    return 'дней с данными: $p0 из $p1';
  }

  @override
  String daysWithEvents(Object? p0, Object? p1) {
    return 'дней с событиями: $p0 из $p1';
  }

  @override
  String get dbEncrypted => 'База данных зашифрована';

  @override
  String deadlineOn(Object? p0) {
    return 'Срок: $p0';
  }

  @override
  String get deadlineToday => 'Срок — сегодня';

  @override
  String get debtMinusHint => 'Долг — со знаком минус';

  @override
  String get decrypt => 'Снять шифрование';

  @override
  String get decryptAndReplace => 'Расшифровать и заменить данные';

  @override
  String get decryptDbMsg =>
      'Данные снова будут храниться на устройстве в обычном виде. Операция займёт несколько секунд.';

  @override
  String get decryptDbQ => 'Снять шифрование?';

  @override
  String get decrypting => 'Снятие шифрования…';

  @override
  String get decryptingProgress => 'Расшифровка…';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteAndStartOver => 'Удалить и начать заново';

  @override
  String get deleteForever => 'Удалить навсегда';

  @override
  String get deleteForeverQ => 'Удалить навсегда?';

  @override
  String get demoCp1 => 'Пройти аудит навыков и System Design';

  @override
  String get demoCp2 => 'Грейд Lead / Head (зарплата 380 000 ₽)';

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
  String get demoCp8 => 'Финиш полумарафона (21,1 км)';

  @override
  String get demoGoal1 => 'Карьерный левел-ап: доход 500 000 ₽ / мес';

  @override
  String get demoGoal1Cat => 'Карьера и финансы';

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
  String get demoSet1 => '14 кг × 15';

  @override
  String get demoSet10 => '120 кг × 8';

  @override
  String get demoSet11 => 'Шраги 90 кг × 12';

  @override
  String get demoSet12 => 'Подтягивания +20 кг × 6';

  @override
  String get demoSet13 => 'Французский жим 45 кг × 8';

  @override
  String get demoSet14 => 'Мостик 140 кг × 10';

  @override
  String get demoSet15 => 'Мёртвая тяга 120 кг × 8';

  @override
  String get demoSet16 => 'Подъёмы 100 кг × 15';

  @override
  String get demoSet2 => '16 кг × 12';

  @override
  String get demoSet3 => '80 кг × 12';

  @override
  String get demoSet4 => '100 кг × 6';

  @override
  String get demoSet5 => 'Скручивания +15 кг × 20';

  @override
  String get demoSet6 => '35 кг × 10';

  @override
  String get demoSet7 => '40 кг × 8';

  @override
  String get demoSet8 => 'Хват 40 кг × 40 с';

  @override
  String get demoSet9 => '100 кг × 10';

  @override
  String get demoUserName => 'Александр';

  @override
  String get description => 'Описание';

  @override
  String get detailsContext => 'Подробности, контекст';

  @override
  String get diagnosticLog => 'Журнал диагностики';

  @override
  String diagnosticLogHint(Object? p0, Object? p1, Object? p2) {
    return 'Записей: $p0 · отклонений $p1 · сбоев $p2';
  }

  @override
  String get dimBody => 'Тело';

  @override
  String get dimMaterial => 'Материальное';

  @override
  String get dimMind => 'Разум';

  @override
  String get dimensions => 'Измерения';

  @override
  String get dimensionsCaps => 'ИЗМЕРЕНИЯ';

  @override
  String get dimensionsDefault =>
      'Измерения (по умолчанию — от процесса или цели)';

  @override
  String directViaProcesses(Object? p0, Object? p1) {
    return ' (напрямую $p0, через процессы $p1)';
  }

  @override
  String get disableAutoBackup => 'Отключить автокопию';

  @override
  String get disableAutoBackupMsg =>
      'Приложение забудет папку и пароль копий. Уже сделанные копии останутся в папке.';

  @override
  String get disableAutoBackupQ => 'Отключить автокопию?';

  @override
  String get disableSync => 'Отключить синхронизацию';

  @override
  String doesNotFit(Object? p0) {
    return 'Не помещается в журнал: свободно $p0';
  }

  @override
  String get done => 'Сделано';

  @override
  String doneOn(Object? p0) {
    return 'выполнено $p0';
  }

  @override
  String get doneThisWeekCaps => 'СДЕЛАНО ЗА НЕДЕЛЮ';

  @override
  String dueInDays(int p0) {
    return 'через $p0 дн.';
  }

  @override
  String get dueToday => 'сегодня';

  @override
  String get dueTomorrow => 'завтра';

  @override
  String duplicatesN(Object? p0) {
    return 'повторов $p0';
  }

  @override
  String get eachOnNewLine => 'Каждый с новой строки';

  @override
  String get eachPointDay => 'Каждая точка — один день с данными';

  @override
  String earlierMonths(int p0) {
    return 'Ранее (ещё месяцев: $p0)';
  }

  @override
  String get edgeConflicts => 'Мешает';

  @override
  String get edgeRelated => 'Связаны';

  @override
  String get edgeSupports => 'Помогает';

  @override
  String get edit => 'Изменить';

  @override
  String get editDescription => 'Изменить описание';

  @override
  String get editNetWorthIncome => 'Изменить капитал и доход';

  @override
  String editedOn(Object? p0) {
    return 'изменена $p0';
  }

  @override
  String editsList(Object? p0) {
    return 'Правки:\n$p0';
  }

  @override
  String get emptyNoDeadline => 'Пусто — без срока';

  @override
  String get emptyNoLimit => 'Пусто — без лимита';

  @override
  String get emptyNotSet => 'Пусто — не задано';

  @override
  String get emptyNotSpecified => 'Пусто — не указан';

  @override
  String get emptyNoGoal => 'Пусто — без цели';

  @override
  String get encChangeFailed =>
      'Не удалось изменить шифрование. Данные не изменены.';

  @override
  String get encChangeFailedShort => 'Не удалось изменить шифрование';

  @override
  String get encUnavailable => 'Шифрование базы недоступно на этом устройстве';

  @override
  String get encrypt => 'Зашифровать';

  @override
  String get encryptAlsoMsg =>
      'Блокировка закрывает экран приложения, но не сами данные: тот, кто доберётся до файлов телефона (root, извлечение памяти), прочитает базу. Шифрование защищает и от этого. Ключ хранится только в этом телефоне — если он потеряется, данные восстановятся лишь из резервной копии, поэтому включите автокопию. Займёт несколько секунд.';

  @override
  String get encryptAlsoQ => 'Зашифровать и сами данные?';

  @override
  String get encryptBackupFailed => 'Не удалось зашифровать копию';

  @override
  String get encryptDb => 'Шифровать базу данных';

  @override
  String get encryptDbMsg =>
      'Данные на устройстве будут зашифрованы ключом из защищённого хранилища (Android Keystore). Если очистить данные приложения или перенести их на другой телефон без резервной копии, зашифрованные данные будет невозможно восстановить. Сначала сделайте экспорт копии. Операция займёт несколько секунд.';

  @override
  String get encryptDbQ => 'Зашифровать базу данных?';

  @override
  String get encryptOffHint => 'Выключено: данные хранятся в обычном виде';

  @override
  String get encryptOnHint => 'Включено: данные на устройстве зашифрованы';

  @override
  String get encryptWithPassword => 'Зашифровать паролем (рекомендуется)';

  @override
  String get encryptedBackupCopied =>
      'Зашифрованная копия скопирована. Не забудьте пароль — восстановить его нельзя';

  @override
  String get encrypting => 'Шифрование данных…';

  @override
  String get encryptingBackup => 'Шифрование копии…';

  @override
  String get encryptionRemoved => 'Шифрование снято';

  @override
  String get endToday => 'Завершить сегодня';

  @override
  String endedOn(Object? p0) {
    return 'завершён $p0';
  }

  @override
  String get energyHelp =>
      'Энергия — ваша оценка, сколько сил ушло (1 — почти не ушло, 5 — всё)';

  @override
  String energyLine(Object? p0) {
    return 'Энергия: $p0';
  }

  @override
  String energyOf(Object? p0, Object? p1) {
    return 'Энергия $p0 из $p1';
  }

  @override
  String energyValue(Object? p0) {
    return 'энергия $p0/5';
  }

  @override
  String energyCount(Object? p0, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n события',
      many: '$n событий',
      few: '$n события',
      one: '$n событие',
    );
    return '$_temp0 на $p0';
  }

  @override
  String energyLower(Object? p0) {
    return 'энергия: $p0';
  }

  @override
  String get enterHeight => 'Укажите рост';

  @override
  String get enterManually => 'Ввести вручную';

  @override
  String get entityDeleted =>
      'Этой записи больше нет — узел хранит последнее название';

  @override
  String entityEventsResources(Object? p0) {
    return '$p0: события и ресурсы';
  }

  @override
  String get errorShort => 'ошибка';

  @override
  String get est1rm => 'Расчётный 1RM';

  @override
  String est1rmCaps(Object? p0) {
    return 'РАСЧЁТНЫЙ 1RM • $p0';
  }

  @override
  String est1rmChart(Object? p0) {
    return 'Расчётный 1RM, кг: $p0';
  }

  @override
  String est1rmLine(Object? p0, Object? p1) {
    return 'расч. 1RM $p0 · $p1';
  }

  @override
  String get exportNotRead =>
      'Данные не прочитаны — файл вышел бы пустым. Перезапустите приложение.';

  @override
  String get exportPartialAction => 'Сохранить неполный файл';

  @override
  String get exportPartialMsg =>
      'Часть записей повреждена, в файле их не будет. Прежние полные копии не удаляйте.';

  @override
  String get exportPartialQ => 'Данные прочитаны не полностью';

  @override
  String get lockConfirmReplace =>
      'Подтвердите, чтобы заменить или стереть данные';

  @override
  String get lockNotSaved =>
      'Настройка не сохранена. Проверьте свободное место и повторите.';

  @override
  String get no => 'Нет';

  @override
  String progressionLine(Object? p0, Object? p1, Object? p2, Object? p3) {
    return '$p0 → $p1: $p2 → $p3';
  }

  @override
  String get event => 'Событие';

  @override
  String eventDeleteMsg(Object? p0, Object? p1) {
    return 'Событие «$p0»$p1 будет удалено без возможности восстановления. Чтобы просто убрать его из текущей картины, используйте «Отменить».';
  }

  @override
  String get eventKind => 'Вид события';

  @override
  String get eventNew => 'Новое событие';

  @override
  String get eventNewVersion => 'Новая версия события';

  @override
  String get eventNotRecorded => 'Не удалось записать событие';

  @override
  String get eventNotSaved => 'Событие не сохранено: проверьте данные';

  @override
  String get eventSaved => 'Событие зафиксировано';

  @override
  String get eventVoided => 'Событие отменено и осталось в истории';

  @override
  String get events => 'События';

  @override
  String get eventsAndEnergy => 'События и энергия';

  @override
  String eventsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n события',
      many: '$n событий',
      few: '$n события',
      one: '$n событие',
    );
    return '$_temp0';
  }

  @override
  String get eventsEmpty =>
      'Событий пока нет. Фиксируйте то, что происходит: тренировку, занятие, покупку, решение — так складывается объективная история вашего пути.';

  @override
  String get eventsFull =>
      'Журнал событий заполнен — новые события не принимаются';

  @override
  String processDots(Object? p0) {
    return 'Дни с событиями: $p0';
  }

  @override
  String inTotal(Object? p0) {
    return 'всего: $p0';
  }

  @override
  String get everything => 'Всё';

  @override
  String expectation(Object? p0) {
    return 'Ожидание: $p0';
  }

  @override
  String get experimentTodayLater =>
      'Сегодняшний день ещё идёт — он войдёт в сравнение завтра.';

  @override
  String get expense => 'Расход';

  @override
  String get expenseCaps => 'РАСХОД';

  @override
  String get expenseCategory => 'Категория расхода';

  @override
  String get expenseCategoryPl => 'Категория расходов';

  @override
  String get expenseShort => 'расход';

  @override
  String get expensesFromLogCaps => 'РАСХОДЫ ПО ЖУРНАЛУ ОПЕРАЦИЙ';

  @override
  String expensesPerMonthCur(Object? p0) {
    return 'Расходы в месяц, $p0';
  }

  @override
  String forMonth(Object? p0) {
    return 'за $p0';
  }

  @override
  String expensesWithCount(Object? p0, Object? p1) {
    return '$p0 · операций: $p1';
  }

  @override
  String get experiment => 'Эксперимент';

  @override
  String get experimentChange => 'Что меняю';

  @override
  String get experimentChangeHint => 'Например: без экрана после 22:00';

  @override
  String experimentCompareHelp(int n, Object? p0) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дня',
      many: '$n дней',
      few: '$n дня',
      one: '$n день',
    );
    return 'Сравнение: $_temp0 до $p0 и столько же с этой даты. Показатель и даты потом не меняются — так сравнение нельзя незаметно подогнать.';
  }

  @override
  String get experimentDeleteMsg =>
      'Данные показателя останутся в журналах — удаляется только сам эксперимент.';

  @override
  String get experimentDeleteQ => 'Удалить эксперимент?';

  @override
  String get experimentExpect => 'Чего жду (необязательно)';

  @override
  String get experimentExpectHint => 'Например: буду спать дольше';

  @override
  String get experimentNew => 'Новый эксперимент';

  @override
  String get experimentNotSaved => 'Эксперимент не сохранён: проверьте данные';

  @override
  String experimentStageLine(Object? p0) {
    return 'Эксперимент · $p0';
  }

  @override
  String get experimentsEmpty => 'Экспериментов пока нет';

  @override
  String get experimentsIntro =>
      'Поменяйте что-то одно и посмотрите, что стало с показателем: период «до» и «после» рядом. Это наблюдение, а не доказательство — выводы делаете вы.';

  @override
  String get exportAction => 'Экспортировать';

  @override
  String get exportCheckins => 'Отметки дня (CSV)';

  @override
  String get exportCheckinsHint => 'Оценка, метки, заметка; все версии';

  @override
  String get exportDays => 'Дни (CSV)';

  @override
  String get exportDaysHint => 'Шаги, сон, белок, капитал по дням';

  @override
  String get exportEvents => 'События (CSV)';

  @override
  String get exportEventsHint => 'Все версии и отменённые — с пометками';

  @override
  String get exportSets => 'Подходы (CSV)';

  @override
  String get exportSetsHint => 'Журнал тренировок с расчётным 1RM';

  @override
  String get exportTransactions => 'Операции (CSV)';

  @override
  String get exportTransactionsHint => 'Доходы и расходы';

  @override
  String get exportWeight => 'Вес (CSV)';

  @override
  String get exportWeightHint => 'Замеры с источником';

  @override
  String factsEvents(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n события',
      many: '$n событий',
      few: '$n события',
      one: '$n событие',
    );
    return 'Факты · $_temp0';
  }

  @override
  String failedWith(Object? p0) {
    return 'Не получилось: $p0';
  }

  @override
  String figureChooseMuscle(Object? p0) {
    return 'Фигура, $p0: выберите мышцу';
  }

  @override
  String get fileOpenFailed =>
      'Не удалось открыть файл. Попробуйте ещё раз или вставьте текст из буфера';

  @override
  String get fileOpenFailedShort => 'Не удалось открыть файл';

  @override
  String fileSaveFailed(Object? p0) {
    return 'Не удалось сохранить файл «$p0»';
  }

  @override
  String fileSaved(Object? p0, Object? p1) {
    return '$p0 — файл «$p1» сохранён';
  }

  @override
  String get fileTooBig =>
      'Файл больше 5 МБ — выгрузите выписку за меньший период';

  @override
  String get fileTooBigForBackup => 'Файл слишком большой для резервной копии';

  @override
  String get finishedCaps => 'ЗАВЕРШЁННЫЕ И ПРЕКРАЩЁННЫЕ';

  @override
  String firstNShown(Object? p0) {
    return ' (показаны первые $p0)';
  }

  @override
  String get folderChoiceFailed =>
      'Не удалось выбрать папку. Причина — в журнале диагностики';

  @override
  String get forDate => 'На дату…';

  @override
  String get forToday => 'На сегодня';

  @override
  String get forTomorrow => 'На завтра';

  @override
  String get forgetFolderAndPassword => 'Забыть папку и пароль';

  @override
  String get format => 'Формат';

  @override
  String foundN(Object? p0, Object? p1) {
    return 'Найдено: $p0$p1';
  }

  @override
  String get frequentNoRuleCaps => 'ЧАСТЫЕ ОПИСАНИЯ БЕЗ ПРАВИЛА';

  @override
  String get friday => 'Пятница';

  @override
  String get from => 'Откуда';

  @override
  String get fromClipboard => 'из буфера обмена';

  @override
  String fromLog(Object? p0) {
    return 'По журналу: $p0';
  }

  @override
  String get fromStatement => 'из выписки';

  @override
  String fromTo(Object? p0, Object? p1) {
    return 'от $p0 до $p1';
  }

  @override
  String get front => 'Спереди';

  @override
  String get frontLower => 'спереди';

  @override
  String get goToEvents => 'К событиям';

  @override
  String get goal => 'Цель';

  @override
  String get goalCategoryDefault => 'Стратегия';

  @override
  String get goalClose => 'Закрыть цель';

  @override
  String get goalDeleteForeverQ => 'Удалить цель навсегда?';

  @override
  String goalDeleteMsg(Object? p0) {
    return 'Цель «$p0» и журнал её изменений будут удалены. События останутся (с пометкой «цель удалена»). Чтобы просто перестать её вести, выберите «Закрыть цель».';
  }

  @override
  String get goalDeleted => 'цель удалена';

  @override
  String get goalEdit => 'Изменить цель';

  @override
  String get goalEditDeadline => 'Изменить цель / срок';

  @override
  String goalEvents(Object? p0) {
    return 'События цели ($p0)';
  }

  @override
  String get goalNew => 'Новая цель';

  @override
  String get goalPlan => 'План ресурсов цели';

  @override
  String goalSource(Object? p0, Object? p1) {
    return 'Цель $p0 · $p1';
  }

  @override
  String goalTitle(Object? p0) {
    return 'Цель: $p0';
  }

  @override
  String goalValue(Object? p0) {
    return 'Цель: $p0';
  }

  @override
  String get goalWording => 'Формулировка цели';

  @override
  String get goals => 'Цели';

  @override
  String gramsCompact(Object? p0) {
    return '$p0 г';
  }

  @override
  String get gramsPerDay => 'Граммов в день';

  @override
  String gramsValue(Object? p0) {
    return '$p0 г';
  }

  @override
  String get graphEmpty =>
      'Граф пуст. Его можно собрать из ваших процессов и целей — связи «процесс → цель» берутся из того, что вы уже указали.';

  @override
  String get graphLegend =>
      'Зелёная стрелка — помогает, красный пунктир — мешает, серая линия — связаны; толщина — сила. Щипок — масштаб.';

  @override
  String get healthAndroidOnly => 'Доступен на Android. Сейчас — ручной ввод.';

  @override
  String get healthCaps => 'ЗДОРОВЬЕ';

  @override
  String get healthConnect => 'Подключить Health Connect';

  @override
  String get healthConnected => 'Health Connect подключён';

  @override
  String get healthDenied => 'Доступ к Health Connect не выдан';

  @override
  String get healthNoAccess =>
      'Нет доступа к Health Connect — подключите заново';

  @override
  String get healthOnAndroid =>
      'Health Connect доступен на Android — подключить можно позже в настройках.';

  @override
  String get healthReadFailed => 'Не удалось прочитать данные Health Connect';

  @override
  String get healthRequestFailed =>
      'Не удалось открыть запрос разрешений. Проверьте, что Health Connect установлен';

  @override
  String healthSyncedAt(Object? p0) {
    return 'Health Connect • синхр. $p0';
  }

  @override
  String get healthUnsupported =>
      'Health Connect недоступен на этом устройстве';

  @override
  String get healthUpdated => 'Данные Health Connect обновлены';

  @override
  String get healthWaitingSync => 'Health Connect • ожидание синхронизации';

  @override
  String get height => 'Рост';

  @override
  String get heightCm => 'Рост, см';

  @override
  String get hideContent => 'Скрывать содержимое';

  @override
  String get hideContentHint =>
      'В списке недавних приложений; на Android — и на скриншотах';

  @override
  String get hindersPrefix => 'мешает: ';

  @override
  String hoursAgo(Object? p0) {
    return '$p0 ч назад';
  }

  @override
  String hoursMinutes(Object? p0, Object? p1) {
    return '$p0 ч$p1';
  }

  @override
  String get howOften => 'Как часто';

  @override
  String get howToAddressYou => 'Как к вам обращаться?';

  @override
  String get howToAddressYouTitle => 'Как к вам обращаться';

  @override
  String get howToStart => 'С ЧЕГО НАЧАТЬ';

  @override
  String get howWasYesterday => 'Как прошёл вчерашний день?';

  @override
  String get icon => 'Значок';

  @override
  String get iconBeauty => 'Уход';

  @override
  String get iconBooks => 'Книги';

  @override
  String get iconCafe => 'Кафе';

  @override
  String get iconGifts => 'Подарки';

  @override
  String get iconKids => 'Дети';

  @override
  String get iconPets => 'Животные';

  @override
  String get iconPhone => 'Связь';

  @override
  String get iconSport => 'Спорт';

  @override
  String get iconStudy => 'Учёба';

  @override
  String get iconTag => 'Метка';

  @override
  String get iconTravel => 'Поездки';

  @override
  String get iconWork => 'Работа';

  @override
  String get importBankStatement => 'Импорт выписки банка (CSV)';

  @override
  String get importBankStatementHint =>
      'Операции из выписки — в журнал, без повторов; импорт можно отменить';

  @override
  String get importFailed => 'Импорт не выполнен: проверьте колонки и название';

  @override
  String importLine(Object? p0, Object? p1) {
    return '$p0 · добавлено $p1';
  }

  @override
  String importN(Object? p0) {
    return 'Импортировать $p0';
  }

  @override
  String get importName => 'Название импорта';

  @override
  String get importNameHint => 'Банк, месяц';

  @override
  String inOutLine(Object? p0, Object? p1) {
    return 'поступления $p0 · списания $p1';
  }

  @override
  String get inProcessCaps => 'В ПРОЦЕССЕ';

  @override
  String get inYourWords => 'Своими словами';

  @override
  String get income => 'Доход';

  @override
  String get incomeCaps => 'ДОХОД';

  @override
  String incomePerMonthCur(Object? p0) {
    return 'Доход в месяц, $p0';
  }

  @override
  String get incomeShort => 'доход';

  @override
  String get incoming => 'Поступления';

  @override
  String investedAllTime(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n СОБЫТИЯ',
      many: '$n СОБЫТИЙ',
      few: '$n СОБЫТИЯ',
      one: '$n СОБЫТИЕ',
    );
    return 'ВЛОЖЕНО ЗА ВСЁ ВРЕМЯ: $_temp0';
  }

  @override
  String investedLine(int n, Object? p0) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n СОБЫТИЯ',
      many: '$n СОБЫТИЙ',
      few: '$n СОБЫТИЯ',
      one: '$n СОБЫТИЕ',
    );
    return 'ВЛОЖЕНО: $_temp0$p0';
  }

  @override
  String get journalEmpty =>
      'Пока нет записей.\nНажмите «+ Подход», чтобы начать журнал.';

  @override
  String get justNow => 'Только что';

  @override
  String kcalValue(Object? p0) {
    return '$p0 ккал';
  }

  @override
  String get keep => 'Оставить';

  @override
  String get kg => 'кг';

  @override
  String kgValue(Object? p0) {
    return '$p0 кг';
  }

  @override
  String oneRmApprox(Object? p0) {
    return '≈ $p0 кг';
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
  String labelDeleted(Object? p0) {
    return '$p0 (удалено)';
  }

  @override
  String get language => 'Язык';

  @override
  String get languageHint =>
      'Уже записанные тексты (журналы целей, правок) остаются на языке записи';

  @override
  String last7DaysEvents(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n СОБЫТИЯ',
      many: '$n СОБЫТИЙ',
      few: '$n СОБЫТИЯ',
      one: '$n СОБЫТИЕ',
    );
    return 'ЗА 7 ДНЕЙ · $_temp0';
  }

  @override
  String summariesNotCounted(Object? p0) {
    return 'Обзоры и вехи приложения, в число не входят: $p0';
  }

  @override
  String last7Sets(int n, Object? p0) {
    return 'За 7 дней: $n подх. · $p0 кг';
  }

  @override
  String lastAccountNote(Object? p0) {
    return ' Это последний счёт: капитал снова будет указан вручную — $p0.';
  }

  @override
  String lastMonthOngoing(Object? p0) {
    return '$p0: месяц ещё идёт';
  }

  @override
  String get lastAccountUnknown =>
      ' Это последний счёт: капитал станет не указан.';

  @override
  String lastBackup(Object? p0) {
    return 'Последняя — $p0';
  }

  @override
  String lastBackupLine(Object? p0, Object? p1, Object? p2) {
    return 'Последняя копия: $p0 $p1$p2';
  }

  @override
  String lastPaid(Object? p0) {
    return 'последняя оплата $p0';
  }

  @override
  String lastSuffix(Object? p0) {
    return ' · последнее $p0';
  }

  @override
  String lastTime(Object? p0) {
    return 'В прошлый раз · $p0';
  }

  @override
  String lastWeekKg(Object? p0) {
    return 'прошлая: $p0 кг';
  }

  @override
  String get lastWeekNoSets => 'прошлая: нет подходов';

  @override
  String get leadsToGoalsCaps => 'ВЕДЁТ К ЦЕЛЯМ';

  @override
  String leftValue(Object? p0) {
    return 'ещё $p0';
  }

  @override
  String get lifeSphere => 'Сфера жизни';

  @override
  String limitPerMonth(Object? p0) {
    return 'Лимит в месяц, $p0';
  }

  @override
  String get limits => 'Лимиты';

  @override
  String limitsExceeded(Object? p0) {
    return 'Превышено лимитов: $p0';
  }

  @override
  String get link => 'Связать';

  @override
  String get linkConflictsOpt => 'Откуда → мешает → куда';

  @override
  String get linkDelete => 'Удалить связь';

  @override
  String get linkDeleteQ => 'Удалить связь?';

  @override
  String get linkNoSharedEvents => 'событий, связанных с обоими, нет';

  @override
  String get linkNodes => 'Связать узлы графа';

  @override
  String get linkNodesShort => 'Связать узлы';

  @override
  String get linkProcessServesGoal => 'процесс указан для этой цели';

  @override
  String get linkRelatedOpt => 'Связаны (без направления)';

  @override
  String linkSharedEvents(Object? p0) {
    return 'событий, связанных с обоими: $p0';
  }

  @override
  String get linkStrength => 'Сила связи';

  @override
  String get linkStrengthCaps => 'СИЛА СВЯЗИ';

  @override
  String get linkSupportsOpt => 'Откуда → помогает → куда';

  @override
  String get linkToProcessOrGoalShort => 'Связь с процессом или целью';

  @override
  String get linkType => 'Тип связи';

  @override
  String get linkTypeCaps => 'ТИП СВЯЗИ';

  @override
  String linksCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n связи',
      many: '$n связей',
      few: '$n связи',
      one: '$n связь',
    );
    return '$_temp0';
  }

  @override
  String get loadSampleData => 'Загрузить примеры данных';

  @override
  String get loadSampleDataHint => 'Заменяет все ваши записи';

  @override
  String get loadSampleDataMsg =>
      'Все ваши записи будут удалены и заменены примерами: события, процессы, задачи, отметки дня, вес, тренировки, операции, счета, цели и граф. Имя, цели дня и подключение Health Connect сохранятся. Если нужны ваши текущие данные — сначала сделайте экспорт.';

  @override
  String get loadSampleDataQ => 'Загрузить примеры данных?';

  @override
  String get lockAfter => 'Блокировать';

  @override
  String get lockAfter1m => 'Через 1 минуту';

  @override
  String get lockAfter30s => 'Через 30 секунд';

  @override
  String get lockAfter5m => 'Через 5 минут';

  @override
  String get lockApp => 'Блокировать приложение';

  @override
  String get lockAuthFailed =>
      'Не удалось подтвердить личность. Попробуйте ещё раз.';

  @override
  String get lockConfirmDisable => 'Подтвердите, чтобы отключить блокировку';

  @override
  String get lockConfirmEnable => 'Подтвердите, чтобы включить блокировку';

  @override
  String get lockConfirmExport => 'Подтвердите, чтобы выгрузить данные';

  @override
  String get lockConfirmProtection =>
      'Подтвердите, чтобы изменить защиту данных';

  @override
  String get lockDisabled => 'Блокировка отключена';

  @override
  String get lockEnabled => 'Блокировка включена';

  @override
  String get lockImmediately => 'Сразу при выходе из приложения';

  @override
  String get lockNoScreenLock =>
      'На устройстве не настроена защита экрана — блокировка приложения отключена.';

  @override
  String get lockNow => 'Заблокировать сейчас';

  @override
  String get lockNowHint => 'Закрыть приложение до подтверждения личности';

  @override
  String get lockSetupFirst =>
      'Сначала настройте на устройстве биометрию или PIN/пароль экрана.';

  @override
  String get lockTooManyAttempts =>
      'Слишком много попыток. Подождите или разблокируйте телефон другим способом.';

  @override
  String get lockUnlockReason => 'Разблокируйте Catenna';

  @override
  String get logActionsHint =>
      'По-английски, без личных данных: время, события, id и счётчики. Хранится на телефоне и переживает перезапуск.';

  @override
  String get logClear => 'Очистить журнал';

  @override
  String get logCleared => 'Журнал диагностики очищен';

  @override
  String logCpAdded(Object? p0) {
    return 'Чекпоинт добавлен: «$p0»';
  }

  @override
  String logCpDone(Object? p0) {
    return 'Чекпоинт выполнен: «$p0»';
  }

  @override
  String logCpRemoved(Object? p0) {
    return 'Чекпоинт удалён: «$p0»';
  }

  @override
  String logCpUndone(Object? p0) {
    return 'Чекпоинт снова не выполнен: «$p0»';
  }

  @override
  String get logGoalAchieved => 'Цель достигнута';

  @override
  String logGoalCategory(Object? p0, Object? p1) {
    return 'Категория: $p0 → $p1';
  }

  @override
  String get logGoalClosed => 'Цель закрыта';

  @override
  String logGoalClosedWhy(Object? p0) {
    return 'Цель закрыта: $p0';
  }

  @override
  String logGoalDeadline(Object? p0, Object? p1) {
    return 'Срок: $p0 → $p1';
  }

  @override
  String logGoalPlan(Object? p0, Object? p1) {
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
  String logGoalWording(Object? p0, Object? p1) {
    return 'Формулировка: «$p0» → «$p1»';
  }

  @override
  String get logSaveFile => 'Сохранить файлом';

  @override
  String get logSet => 'Записать подход';

  @override
  String get mainCurrency => 'Основная валюта';

  @override
  String get manualEntryAndroid =>
      'Ручной ввод (Health Connect доступен на Android)';

  @override
  String get manualEntryConnect => 'Ручной ввод • Health Connect не подключён';

  @override
  String get manualShort => 'вручную';

  @override
  String get manually => 'Вручную';

  @override
  String get materialSubtitle => 'Капитал, доход, финансы';

  @override
  String mdChronicleTitle(Object? p0) {
    return '# Хроника$p0';
  }

  @override
  String mdExported(Object? p0) {
    return 'Выгружено из Catenna $p0. Только записанные факты; «нет данных» не означает ноль.';
  }

  @override
  String mdNetWorth(Object? p0) {
    return 'капитал $p0';
  }

  @override
  String get netWorthFixAction => 'Исправить прошлый день';

  @override
  String get netWorthFixTitle => 'Капитал прошедшего дня';

  @override
  String get netWorthFixHelp =>
      'Сначала — день с наибольшим капиталом: на него опираются цели. Исправляется только указанный день, прежнее значение останется в Хронике.';

  @override
  String netWorthFixed(Object? p0) {
    return ' (исправлено, было $p0)';
  }

  @override
  String mdOpenProcesses(Object? p0) {
    return '---\nИдут процессы: $p0.';
  }

  @override
  String mdSleep(Object? p0) {
    return 'сон $p0 мин';
  }

  @override
  String mdSteps(Object? p0) {
    return 'шаги $p0';
  }

  @override
  String measuredOn(Object? p0) {
    return 'Замер $p0';
  }

  @override
  String weightSince(Object? p0, Object? p1, Object? p2) {
    return 'с $p0: $p1$p2';
  }

  @override
  String weightRange(int n, Object? p0, Object? p1) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n замера',
      many: '$n замеров',
      few: '$n замера',
      one: '$n замер',
    );
    return '$_temp0: $p0–$p1';
  }

  @override
  String get measurement => 'Замер';

  @override
  String get measurementDelete => 'Удалить замер';

  @override
  String get measurementDeleted => 'Замер удалён';

  @override
  String get medianByDay => 'медиана по дням';

  @override
  String memOneRm(Object? p0, Object? p1, Object? p2) {
    return 'Рекорд 1RM, $p0: был $p1, теперь $p2';
  }

  @override
  String memProcessStarted(Object? p0) {
    return 'Начат процесс «$p0»';
  }

  @override
  String memSteps(Object? p0) {
    return 'Шаги в тот день: $p0';
  }

  @override
  String memWeight(Object? p0, Object? p1, Object? p2, Object? p3) {
    return 'Вес: $p0 ($p1) → $p2 ($p3)';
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
  String get metricUnavailable => 'метрика недоступна';

  @override
  String get metricNoIncome => 'в операциях ещё нет полного месяца с доходом';

  @override
  String get metricNoNetWorth => 'капитал не указан';

  @override
  String get metricWeight => 'Вес';

  @override
  String milestoneGoalAchieved(Object? p0) {
    return 'Достигнута цель: $p0';
  }

  @override
  String get milestoneNew => 'Новая веха';

  @override
  String get milestoneSaved => 'Веха зафиксирована';

  @override
  String get milestones => 'Вехи';

  @override
  String get milestonesEditHint => 'Править и отменять — в журнале вех';

  @override
  String get milestonesEmpty =>
      'Вех пока нет. Веха — событие-результат: «пробежал 10 км», «закрыл кредит». Достигнутые цели записываются сами.';

  @override
  String get mindSubtitle => 'Цели, вехи, связи';

  @override
  String minutesSuffix(Object? p0) {
    return ' $p0 мин';
  }

  @override
  String minutesValue(Object? p0) {
    return '$p0 мин';
  }

  @override
  String get monday => 'Понедельник';

  @override
  String get money => 'Деньги';

  @override
  String moneyCur(Object? p0) {
    return 'Деньги, $p0';
  }

  @override
  String moneyLine(Object? p0) {
    return 'Деньги: $p0';
  }

  @override
  String get moneyOptional => 'Деньги (по желанию)';

  @override
  String get moneyOptionalBody =>
      'Стартовые цифры для вкладки «Материальное». Можно пропустить и заполнить позже — суммы нигде не отправляются.';

  @override
  String get monthAgo => 'Месяц назад';

  @override
  String monthIncomeExpense(Object? p0, Object? p1, Object? p2) {
    return '$p0 — доход $p1, расход $p2';
  }

  @override
  String get monthly => 'ежемесячно';

  @override
  String get monthlyLimit => 'Лимит на месяц';

  @override
  String get monthOngoing => 'месяц ещё идёт';

  @override
  String moreN(Object? p0) {
    return 'Ещё $p0';
  }

  @override
  String get morePlan => ' — больше плана';

  @override
  String get multiDimNote =>
      'Событие нескольких измерений учтено в каждом из них, поэтому по измерениям суммы больше общего итога.';

  @override
  String get muscle => 'Мышца';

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
  String get muscleGroup => 'Мышечная группа';

  @override
  String get muscleGroups => 'Группы мышц';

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
  String get muscles => 'Мышцы';

  @override
  String get name => 'Название';

  @override
  String get needFolderAndPassword => 'Нужны папка и пароль';

  @override
  String get needWeight => 'Нужен замер веса';

  @override
  String get netWorth => 'Капитал';

  @override
  String get netWorthByAccounts => 'Чистый капитал · по счетам';

  @override
  String netWorthCur(Object? p0) {
    return 'Чистый капитал, $p0';
  }

  @override
  String get netWorthUnknown => 'Чистый капитал · не указан';

  @override
  String get netWorthManual => 'Чистый капитал · указан вручную';

  @override
  String get netWorthManualMoved =>
      'Чистый капитал · указан вручную, с учётом операций';

  @override
  String get netWorthManualHelp =>
      'Если счетов нет; со счетами считается по их остаткам';

  @override
  String newRecord(Object? p0) {
    return 'Новый рекорд! Расчётный 1RM: $p0';
  }

  @override
  String newTxN(Object? p0) {
    return 'Новых операций: $p0';
  }

  @override
  String get next => 'Далее';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String nextReminder(Object? p0, Object? p1, Object? p2) {
    return 'Ближайшее: $p0 $p1 — $p2';
  }

  @override
  String noBackupDays(int p0) {
    return 'Резервной копии нет $p0 дн.';
  }

  @override
  String get noBackupYet => 'Резервной копии ещё нет';

  @override
  String get noBackupsYet => 'Копий ещё не было';

  @override
  String get noChangeDecisions => 'Решений о переменах не записано.';

  @override
  String get noCheckpoints => 'Чекпоинтов нет — добавьте через меню ⋮';

  @override
  String get noData => 'нет данных';

  @override
  String get noDate => 'без даты';

  @override
  String get noDateCap => 'Без даты';

  @override
  String get noDateCaps => 'БЕЗ ДАТЫ';

  @override
  String get noDeadline => 'без срока';

  @override
  String get noEncryptionReadable =>
      'Без шифрования — читается любым приложением';

  @override
  String get noEventsInPeriodCaps => 'ЗА ПЕРИОД СОБЫТИЙ НЕТ';

  @override
  String get noEventsThisWeek => 'За неделю событий не записано.';

  @override
  String get noEventsWeek => 'за неделю событий нет';

  @override
  String get noExpensesInPeriod => 'Операций расхода за период нет';

  @override
  String get noFolderAccess => 'Нет доступа к папке — выберите её заново';

  @override
  String get noGoal => 'Без цели';

  @override
  String get noIncome => 'нет дохода';

  @override
  String get noJustTracking => 'Нет, только учёт';

  @override
  String get noLinks => 'Связей нет';

  @override
  String get noLinksCap => 'Без связей';

  @override
  String get noMeasurements => 'Замеров нет';

  @override
  String get noPayments14 => 'В ближайшие 14 дней платежей нет';

  @override
  String get noProcess => 'Без процесса';

  @override
  String get noProcessEvents =>
      'События периода не отнесены ни к одному процессу.';

  @override
  String get noProcesses => 'Процессов нет';

  @override
  String get noProcessesYet => 'Процессов пока нет';

  @override
  String get noSets7 => 'За последние 7 дней подходов нет';

  @override
  String get noSpendingThisMonth => 'В этом месяце расходов и лимитов нет';

  @override
  String get noTasks => 'Задач нет';

  @override
  String get noTasksForToday => 'На сегодня задач нет';

  @override
  String get noTasksToday => 'Задач на сегодня нет';

  @override
  String get noWorkoutsYetLower => 'тренировок пока нет';

  @override
  String get notSavedCheckFields => 'Не сохранено: проверьте поля.';

  @override
  String get noTransactions => 'нет операций';

  @override
  String get noTxThisMonth =>
      'В этом месяце операций нет.\nНажмите «+ Операция», чтобы добавить.';

  @override
  String get nodeAdd => 'Добавить узел';

  @override
  String get nodeAddManually => 'Добавить узел вручную';

  @override
  String get nodeChest => 'Грудь';

  @override
  String get nodeCreate => 'Создать узел графа';

  @override
  String get nodeDelete => 'Удалить узел';

  @override
  String nodeDeleteMsg(Object? p0) {
    return '«$p0» и его связи исчезнут с графа. Процессы, цели и журналы не затрагиваются.';
  }

  @override
  String get nodeDeleteQ => 'Удалить узел?';

  @override
  String get nodeEdit => 'Изменить узел';

  @override
  String get nodeName => 'Название узла';

  @override
  String nodesAdded(Object? p0, Object? p1) {
    return 'Добавлено узлов: $p0, связей «процесс → цель»: $p1';
  }

  @override
  String get nodesAlreadyLinked =>
      'Эти узлы уже связаны — выберите связь на графе и измените её';

  @override
  String get nodesStay => 'Узлы останутся на графе.';

  @override
  String get notCatennaBackup => 'Это не файл резервной копии Catenna';

  @override
  String get notChosen => 'Не выбрана';

  @override
  String get notLinked => 'Не связан';

  @override
  String get notSet => 'не задано';

  @override
  String get notSpecified => 'не указано';

  @override
  String get notTextCsv =>
      'Это не текстовый CSV (например, Excel). Сохраните выписку в банке как CSV';

  @override
  String get notTrainedYet => 'Не тренировалась';

  @override
  String get note => 'Заметка';

  @override
  String get noteCaption => 'ЗАМЕТКА';

  @override
  String noteCategory(Object? p0) {
    return 'Категория: $p0';
  }

  @override
  String noteMonthOnly(Object? p0) {
    return 'Дата: известен только месяц ($p0)';
  }

  @override
  String get nothingFound => 'Ничего не нашлось';

  @override
  String get notificationsDenied => 'Уведомления запрещены';

  @override
  String ofCount(Object? p0, Object? p1) {
    return '$p0 из $p1';
  }

  @override
  String get onAppOpen => 'При открытии приложения';

  @override
  String get operationInProgress => 'Операция уже выполняется';

  @override
  String get optional => 'Необязательно';

  @override
  String get orPasteFromClipboard => 'Или вставить текст из буфера';

  @override
  String get outOfNetWorth => 'вне капитала';

  @override
  String get outOfNetWorthSuffix => ' • вне капитала';

  @override
  String get outgoing => 'Списания';

  @override
  String get outsideProcesses => 'Вне процессов';

  @override
  String overdueByDays(int p0) {
    return 'просрочен на $p0 дн.';
  }

  @override
  String overdueByDaysDate(int p0, Object? p1) {
    return 'Просрочено на $p0 дн. • $p1';
  }

  @override
  String get ownCategoriesEmpty =>
      'Встроенных категорий не хватает? Добавьте свои: «Образование», «Дети», «Животные».';

  @override
  String get paid => 'Оплачено';

  @override
  String get paidShort => 'оплачен';

  @override
  String get password => 'Пароль';

  @override
  String get passwordNotSet => 'Не задан — без него копия не делается';

  @override
  String get passwordRejected =>
      'Не подходит: нужно от 12 символов, но не одни цифры, повторы или частое слово';

  @override
  String get passwordRule => 'От 12 символов; лучше 4 случайных слова';

  @override
  String get passwordSaved =>
      'Пароль сохранён. Запишите его: на новом телефоне без него копию не открыть';

  @override
  String get passwordSet => 'Задан · хранится в защищённом хранилище телефона';

  @override
  String get pasteBackup => 'Вставьте копию';

  @override
  String get pause => 'На паузу';

  @override
  String get pauseLower => 'пауза';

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
  String get permissionStays => 'Разрешение в системе останется';

  @override
  String get personName => 'Имя';

  @override
  String get phraseCompleted => 'завершён:';

  @override
  String get phrasePaused => 'на паузе:';

  @override
  String get phraseResumed => 'возобновлён';

  @override
  String get phraseStopped => 'прекращён:';

  @override
  String get plainBackupCopied =>
      'Копия скопирована в буфер обмена (без шифрования)';

  @override
  String get plainOrEncrypted => 'Обычную или зашифрованную';

  @override
  String get planAndNetWorth => 'План и капитал';

  @override
  String get planHint => 'План: ориентир, факт — по журналу операций';

  @override
  String get planNotSet => 'не задан';

  @override
  String planRow(Object? p0, Object? p1, Object? p2, Object? p3) {
    return '$p0: $p1 из $p2 по плану$p3';
  }

  @override
  String planValue(Object? p0) {
    return 'план $p0';
  }

  @override
  String get pointDelete => 'Удалить точку';

  @override
  String get pointDeleted => 'Точка удалена';

  @override
  String get position => 'Должность';

  @override
  String postponedN(Object? p0) {
    return 'переносилась: $p0';
  }

  @override
  String get prevMonth => 'Предыдущий месяц';

  @override
  String get previewCaps => 'ПРЕДПРОСМОТР';

  @override
  String get previousImportsCaps => 'ПРЕЖНИЕ ИМПОРТЫ';

  @override
  String previousPeriod(Object? p0, Object? p1) {
    return 'Предыдущие $p0: $p1';
  }

  @override
  String get previousVersionStays => 'Прежняя версия останется в истории.';

  @override
  String get process => 'Процесс';

  @override
  String get processDeleteForeverQ => 'Удалить процесс навсегда?';

  @override
  String processDeleteMsg(Object? p0) {
    return 'Процесс «$p0» и журнал его статусов будут удалены. События останутся в журнале (с пометкой «процесс удалён»). Чтобы просто закрыть процесс, выберите статус «Завершён» или «Прекращён».';
  }

  @override
  String get processDeleted => 'процесс удалён';

  @override
  String get processDescHint =>
      'Зачем этот процесс и что считается результатом';

  @override
  String get processIntro =>
      'Длительное направление усилий: «Изучение Java», «Набор массы», «Ремонт». Что в него вложено, считается по событиям.';

  @override
  String get processNew => 'Новый процесс';

  @override
  String get processNotSaved => 'Процесс не сохранён: проверьте данные';

  @override
  String processSinceLine(Object? p0, Object? p1, Object? p2) {
    return '$p0 · событий: $p1$p2';
  }

  @override
  String processTitle(Object? p0) {
    return 'Процесс: $p0';
  }

  @override
  String get processes => 'Процессы';

  @override
  String get processesEmpty =>
      'Процессов пока нет. Процесс — длительное направление: изучение языка, тренировочный цикл, накопление на цель. Отмечайте события процесса — и будет видно, сколько в него вложено.';

  @override
  String processesList(Object? p0) {
    return 'Процессы: $p0';
  }

  @override
  String get profileCaps => 'ПРОФИЛЬ';

  @override
  String get protein => 'Белок';

  @override
  String get proteinG => 'Белок, г';

  @override
  String get proteinGParen => 'Белок (г)';

  @override
  String get proteinGoalTitle => 'Цель по белку на день';

  @override
  String proteinGrams(Object? p0) {
    return 'белок $p0 г';
  }

  @override
  String get proteinPerDay => 'Белка в день, г';

  @override
  String get proteinToday => 'Белок за день';

  @override
  String get quietDays => 'Дни без записей';

  @override
  String ratingDays(Object? p0, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дня',
      many: '$n дней',
      few: '$n дня',
      one: '$n день',
    );
    return '$_temp0 на $p0';
  }

  @override
  String ratingOf(Object? p0, Object? p1) {
    return 'Оценка $p0 из $p1';
  }

  @override
  String ratingsLine(Object? p0) {
    return 'Оценки: $p0';
  }

  @override
  String ratingsOfEvents(Object? p0, Object? p1) {
    return 'с оценкой: $p0 из $p1';
  }

  @override
  String get record => 'Записать';

  @override
  String get recordAction => 'Зафиксировать';

  @override
  String recordWithNote(Object? p0, Object? p1) {
    return 'Рекорд: $p0$p1\nОценка по формуле из веса и повторов, точнее она до 10 повторов; подходы всех упражнений на эту мышцу считаются вместе.';
  }

  @override
  String recordedOn(Object? p0) {
    return 'записано $p0';
  }

  @override
  String recordedHoursOf(Object? p0, Object? p1) {
    return 'Записано $p0 из $p1 ч, прошедших с начала периода. Остальное время не отмечено — это не «потеря», а просто не записано.';
  }

  @override
  String get recovered => 'Восстановлено';

  @override
  String recoveredGroups(Object? p0, Object? p1) {
    return '$p0 из $p1 тренированных · оценка';
  }

  @override
  String get recoveredLower => 'восстановлена';

  @override
  String get recoveryTooltip =>
      'Оценка по типовому времени восстановления группы мышц после последней тренировки. Нагрузка не учитывается: после большого объёма восстановление дольше';

  @override
  String get recurringDelete =>
      'Удалить правило (созданные операции останутся)';

  @override
  String get recurringEmpty =>
      'Правил нет. Создайте правило (аренда, подписка, зарплата) — операция будет появляться сама каждый месяц.';

  @override
  String get recurringHelp =>
      'Нажмите на правило, чтобы изменить. Изменения касаются будущих операций — созданные не меняются.';

  @override
  String recurringLine(Object? p0, Object? p1, Object? p2, Object? p3) {
    return 'каждое $p0-е • $p1$p2$p3';
  }

  @override
  String get recurringMark => '↻ повтор';

  @override
  String get recurringTitle => 'Повторяющиеся операции';

  @override
  String get recurringTx => 'Повторяющаяся операция';

  @override
  String get redoOnboarding => 'Пройти знакомство заново';

  @override
  String get redoOnboardingHint => 'Имя, цели, деньги — данные не удаляются';

  @override
  String get rejAmount => 'не распознана сумма';

  @override
  String rejCurrency(Object? p0, Object? p1) {
    return 'валюта $p0, а в приложении $p1';
  }

  @override
  String rejDate(Object? p0) {
    return 'не распознана дата «$p0»';
  }

  @override
  String rejDeclined(Object? p0) {
    return 'не выполнена банком («$p0»)';
  }

  @override
  String rejDirection(Object? p0) {
    return 'не понятно, приход или расход: «$p0»';
  }

  @override
  String get rejFuture => 'дата в будущем';

  @override
  String get rejZero => 'нулевая сумма';

  @override
  String rejectedN(Object? p0) {
    return 'пропущено $p0';
  }

  @override
  String remBillOverdue(Object? p0) {
    return 'Срок оплаты прошёл$p0';
  }

  @override
  String remBillToday(Object? p0) {
    return 'Сегодня срок оплаты$p0';
  }

  @override
  String remBillTomorrow(Object? p0) {
    return 'Завтра срок оплаты$p0';
  }

  @override
  String remBillsDueTodayN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n счёта к оплате сегодня',
      many: '$n счетов к оплате сегодня',
      few: '$n счёта к оплате сегодня',
      one: '$n счёт к оплате сегодня',
    );
    return '$_temp0';
  }

  @override
  String remBillsDueTomorrowN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n счёта к оплате завтра',
      many: '$n счетов к оплате завтра',
      few: '$n счёта к оплате завтра',
      one: '$n счёт к оплате завтра',
    );
    return '$_temp0';
  }

  @override
  String get remBillsNeutralBody => 'Подробности — в приложении';

  @override
  String remBillsOverdueN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n счёта просрочены',
      many: '$n счетов просрочено',
      few: '$n счёта просрочены',
      one: '$n счёт просрочен',
    );
    return '$_temp0';
  }

  @override
  String get remBillsWhen => 'накануне и в день оплаты';

  @override
  String get remCheckinBody =>
      'Оценка дня — одно нажатие, метки и строка — по желанию';

  @override
  String get remCheckinTitle => 'Как прошёл день?';

  @override
  String get remCheckinWhen => 'вечером, если день не отмечен';

  @override
  String get remReviewBody => 'Факты за 7 дней и три вопроса — пара минут';

  @override
  String get remReviewWhen => 'когда пора';

  @override
  String get remember => 'Запомнить';

  @override
  String get remindersCaps => 'НАПОМИНАНИЯ';

  @override
  String get remindersIntro =>
      'Приглашения, а не оценки: о том, что уже сделано, не напомним. Всё работает на телефоне, без сети.';

  @override
  String get reopen => 'Открыть снова';

  @override
  String get repeat => 'Повтор';

  @override
  String get repeatDone => 'Записано такое же событие сегодня';

  @override
  String get repeatFailed => 'Не удалось повторить событие';

  @override
  String get repeatPassword => 'Повторите пароль';

  @override
  String get repeatToday => 'Повторить сегодня';

  @override
  String get replace => 'Заменить';

  @override
  String get reps => 'Повторы';

  @override
  String get reset => 'Сбросить';

  @override
  String get resetAllData => 'Сбросить все данные';

  @override
  String get resetFailed => 'Не удалось сбросить хранилище';

  @override
  String get resetStorage => 'Сбросить хранилище';

  @override
  String get resetStorageField =>
      'Хранилище нельзя открыть. Будут удалены база данных и ключ, восстановить данные можно только из резервной копии. Введите СБРОС';

  @override
  String get resetStorageHint =>
      'Если ключ утерян или база повреждена: удалить базу и начать заново';

  @override
  String get resetUnavailable => 'Сброс хранилища недоступен';

  @override
  String get resetWord => 'СБРОС';

  @override
  String get resetZoom => 'Сбросить масштаб';

  @override
  String get resettingStorage => 'Сброс хранилища…';

  @override
  String get resourcePlan => 'План ресурсов';

  @override
  String get resources => 'Ресурсы';

  @override
  String get resources7None => '7 дней · событий нет';

  @override
  String resources7Time(Object? p0, Object? p1) {
    return '7 дней · время указано в $p0 из $p1';
  }

  @override
  String get resourcesEmptyBody =>
      'Ресурсы считаются по событиям: отмечайте в них время, деньги и энергию — и здесь будет видно, куда они уходят.';

  @override
  String get resourcesOptionalCaps => 'РЕСУРСЫ (НЕОБЯЗАТЕЛЬНО)';

  @override
  String get restore => 'Вернуть';

  @override
  String get restoreFromFile => 'Восстановить из файла';

  @override
  String get restoreFromFileHint =>
      'Копия Catenna (в том числе автокопия); заменяет все данные';

  @override
  String restoreFromQ(Object? p0) {
    return 'Восстановить из «$p0»?';
  }

  @override
  String get restoreReplaces =>
      'Текущие данные будут заменены данными из копии.';

  @override
  String get resume => 'Возобновить';

  @override
  String reviewEventTitle(Object? p0, Object? p1, Object? p2, Object? p3) {
    return 'Обзор недели $p0.$p1–$p2.$p3';
  }

  @override
  String get reviewNothingToSave =>
      'Нечего сохранять: ответьте хотя бы на один вопрос или примите решение по процессу';

  @override
  String get reviewQ1 => 'Что получилось?';

  @override
  String get reviewQ2 => 'Что мешало?';

  @override
  String get reviewQ3 => 'Что меняю на следующей неделе?';

  @override
  String get reviewSaved => 'Обзор сохранён — он в хронике';

  @override
  String rhythmCaps(Object? p0) {
    return 'РИТМ: $p0';
  }

  @override
  String get rhythmHelp =>
      'Раз — день с событием процесса. Пропуск не обнуляет прошлое: каждая неделя считается сама по себе.';

  @override
  String rhythmNow(Object? p0, Object? p1, Object? p2) {
    return '$p0 $p1 из $p2';
  }

  @override
  String get partialPeriod => 'период неполный';

  @override
  String get rhythmOptionalCaps => 'РИТМ (НЕОБЯЗАТЕЛЬНО)';

  @override
  String rowReason(Object? p0, Object? p1) {
    return 'строка $p0: $p1';
  }

  @override
  String rowsNotRecognized(Object? p0) {
    return 'Пропущено строк: $p0';
  }

  @override
  String get ruleDelete => 'Удалить правило';

  @override
  String get ruleEdit => 'Изменить правило';

  @override
  String ruleFor(Object? p0) {
    return 'Правило для «$p0»';
  }

  @override
  String get ruleNotSaved => 'Правило не сохранено';

  @override
  String get ruleTitle => 'Правило выписки';

  @override
  String rulesApplied(Object? p0) {
    return 'Изменено операций: $p0';
  }

  @override
  String rulesApplyMsg(Object? p0) {
    return 'Категория изменится у операций из выписки, которые сейчас в «Прочем»: $p0. Операции, где категорию вы выбрали сами, не меняются.';
  }

  @override
  String get rulesApplyQ => 'Применить правила?';

  @override
  String rulesApplyToLoaded(Object? p0) {
    return 'Применить к загруженным: $p0';
  }

  @override
  String get rulesHelp =>
      'При импорте выписки описание сверяется с правилами по порядку: первое подходящее задаёт категорию. Не подошло ни одно — операция идёт в категорию по умолчанию.';

  @override
  String rulesWillSort(Object? p0, Object? p1) {
    return 'По вашим правилам разберётся $p0 из $p1; остальные — в выбранные выше категории.';
  }

  @override
  String salaryChart(Object? p0) {
    return 'График зарплаты: $p0';
  }

  @override
  String get salaryPointEdit => 'Изменить точку графика зарплаты';

  @override
  String get salaryPointNew => 'Новая точка графика зарплаты';

  @override
  String get sampleData => 'Примеры данных';

  @override
  String get sampleDataBody =>
      'Заполним журнал, цели, граф и операции примерами — удобно, чтобы осмотреться. Убрать их потом можно только сбросом всех данных в настройках — вместе с вашими записями.';

  @override
  String get sampleDataLoaded => 'Загружены примеры данных';

  @override
  String get saturday => 'Суббота';

  @override
  String get save => 'Сохранить';

  @override
  String get saveConclusion => 'Сохранить вывод';

  @override
  String get saveFailing =>
      'Изменения пока не сохранены: запись не удалась. Повторяю автоматически — проверьте свободное место на телефоне.';

  @override
  String get saveReview => 'Сохранить обзор';

  @override
  String get saveVersion => 'Сохранить версию';

  @override
  String savingsPercent(Object? p0) {
    return 'сбережения $p0%';
  }

  @override
  String savingsRateLine(Object? p0, Object? p1) {
    return 'Норма сбережений $p0: $p1%';
  }

  @override
  String scheduledFor(Object? p0) {
    return 'назначена на $p0';
  }

  @override
  String get search => 'Поиск';

  @override
  String get searchHelp =>
      'Ищутся слова в событиях и их заметках, операциях, отметках дня и метках, процессах, целях и счетах. Несколько слов — должны встретиться все. Число ищет ещё и суммы.';

  @override
  String get searchRecords => 'Поиск по записям';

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
      'Тело: карта мышц, журнал подходов; «Сегодня»: восстановление';

  @override
  String secondsShort(Object? p0) {
    return '$p0 с';
  }

  @override
  String get sectionsCaps => 'РАЗДЕЛЫ';

  @override
  String get sectionsHelp =>
      'Скройте то, чем не пользуетесь. Данные не удаляются: они остаются в Хронике, экспорте и копии.';

  @override
  String get securityCaps => 'БЕЗОПАСНОСТЬ';

  @override
  String get separateSource =>
      'Отдельный источник: деньги в событиях и операции финансов не складываются друг с другом.';

  @override
  String get servesGoalsCaps => 'СЛУЖИТ ЦЕЛЯМ';

  @override
  String get setDelete => 'Удалить подход';

  @override
  String get setDeleted => 'Подход удалён';

  @override
  String setFor(Object? p0) {
    return 'Подход: $p0';
  }

  @override
  String get setHistoryCaps => 'ИСТОРИЯ ПОДХОДОВ';

  @override
  String setLabel(Object? p0, Object? p1) {
    return '$p0 кг × $p1';
  }

  @override
  String setLogged(Object? p0) {
    return 'Подход записан • 1RM $p0';
  }

  @override
  String setRow(Object? p0, Object? p1, Object? p2, Object? p3) {
    return '$p0 кг × $p1  •  объём $p2  •  1RM $p3';
  }

  @override
  String get setWord => 'Подход';

  @override
  String get sets7 => 'ПОДХОДЫ ЗА 7 ДНЕЙ';

  @override
  String get setsFull =>
      'Журнал подходов заполнен — новые подходы не принимаются';

  @override
  String setsKgLine(int n, Object? p0) {
    return '$n подх. • $p0 кг';
  }

  @override
  String setsNotInChronicle(int n, Object? p0) {
    return '$n подх. · $p0 кг — ещё не в хронике';
  }

  @override
  String get settings => 'Настройки';

  @override
  String get setupBiometricsFirst =>
      'Сначала настройте на устройстве биометрию или PIN';

  @override
  String showMore(Object? p0) {
    return 'Показать ещё ($p0)';
  }

  @override
  String sinceDate(Object? p0) {
    return 'с $p0';
  }

  @override
  String sixMonthChart(Object? p0) {
    return 'Доход и расход за 6 месяцев: $p0';
  }

  @override
  String get sixMonthTrend => 'ДИНАМИКА ЗА 6 МЕСЯЦЕВ';

  @override
  String get skip => 'Пропустить';

  @override
  String sleepLastNight(Object? p0) {
    return 'Сон прошлой ночью: $p0 · Health Connect';
  }

  @override
  String sleepValue(Object? p0) {
    return 'сон $p0';
  }

  @override
  String snapshotOn(Object? p0) {
    return 'снимок $p0';
  }

  @override
  String sourceLine(Object? p0) {
    return 'Источник: $p0';
  }

  @override
  String get sourceAuto => 'приложение, из ваших записей';

  @override
  String specifiedIn(Object? p0) {
    return ' (указано в $p0)';
  }

  @override
  String specifiedInParen(Object? p0, Object? p1, Object? p2) {
    return '$p0 (указано в $p1 из $p2)';
  }

  @override
  String get spending => 'Траты';

  @override
  String get spendingByCategory => 'РАСХОДЫ ПО КАТЕГОРИЯМ';

  @override
  String get sphereGym => 'Тело · тренировки';

  @override
  String get sphereHealth => 'Тело · здоровье, отдых';

  @override
  String get sphereMind => 'Разум · смыслы, цели';

  @override
  String get sphereWealth => 'Материальное · деньги, капитал';

  @override
  String get start => 'Начать';

  @override
  String get startCaps => 'НАЧАЛО';

  @override
  String get startFromScratch => 'Начать с чистого листа';

  @override
  String startOn(Object? p0) {
    return 'Начало $p0';
  }

  @override
  String get startProcessHint =>
      'Начните процесс: изучение, тренировочный цикл, накопление';

  @override
  String startsOn(Object? p0) {
    return 'начнётся $p0';
  }

  @override
  String get statementExample =>
      'Дата; Сумма; Описание\n18.11.2026; -450,00; Кофейня';

  @override
  String get statementImport => 'Импорт выписки';

  @override
  String get statementImportCsv => 'Импорт выписки (CSV)';

  @override
  String get statementImportIntro =>
      'Выгрузите выписку из банка в CSV и выберите файл. Уже загруженные раньше операции не повторятся. Файл читается только на телефоне.';

  @override
  String statementName(Object? p0) {
    return 'Выписка $p0';
  }

  @override
  String get statusActive => 'Идёт';

  @override
  String get statusCompleted => 'Завершён';

  @override
  String statusLine(Object? p0) {
    return 'Статус: $p0';
  }

  @override
  String get statusLogCaps => 'ЖУРНАЛ СТАТУСОВ';

  @override
  String get statusPaused => 'На паузе';

  @override
  String get statusStopped => 'Прекращён';

  @override
  String get steps => 'Шаги';

  @override
  String get stepsGoalTitle => 'Цель по шагам на день';

  @override
  String get stepsPerDay => 'Шагов в день';

  @override
  String get stepsWeekCaps => 'ДИНАМИКА ШАГОВ ЗА НЕДЕЛЮ';

  @override
  String get todayOngoing => 'сегодня ещё идёт';

  @override
  String get weekOngoing => 'последняя неделя ещё идёт';

  @override
  String stepsWeekChart(Object? p0) {
    return 'Шаги за неделю: $p0';
  }

  @override
  String get stop => 'Прекратить';

  @override
  String get storageCheckFailed =>
      'Проверка базы после шифрования не завершилась — изменения не сохраняются. Перезапустите приложение; если не поможет — сбросьте хранилище и восстановите данные из копии (Настройки).';

  @override
  String get storageRecreated => 'Хранилище создано заново';

  @override
  String get storageTooNew =>
      'Данные записаны более новой версией приложения — обновите его. Изменения не сохраняются.';

  @override
  String get storageUnavailable =>
      'Хранилище недоступно — изменения не сохраняются, чтобы не затереть данные. Перезапустите приложение.';

  @override
  String get storageUnavailableCaps => 'ХРАНИЛИЩЕ НЕДОСТУПНО';

  @override
  String get storageUnavailableShort =>
      'Хранилище недоступно — изменения не сохраняются.';

  @override
  String get strengthMedium => 'Средняя';

  @override
  String get strengthStrong => 'Сильная';

  @override
  String get strengthWeak => 'Слабая';

  @override
  String get sunday => 'Воскресенье';

  @override
  String get sync => 'Синхронизировать';

  @override
  String get syncFailed => 'Не удалось синхронизировать';

  @override
  String get syncInProgress => 'Синхронизация уже идёт';

  @override
  String get syncShort => 'Синхр.';

  @override
  String get tabToday => 'Сегодня';

  @override
  String get tagAdd => 'Добавить метку';

  @override
  String get tagNew => 'Новая метка';

  @override
  String get tagsAndNote => 'Метки и заметка';

  @override
  String get tagsCaption => 'МЕТКИ';

  @override
  String get tagsHelp =>
      'Что было в этот день: «кофе после обеда», «прогулка», «плохо спал»';

  @override
  String tagsLine(Object? p0) {
    return 'Метки: $p0';
  }

  @override
  String get tapAgainToClear => 'нажмите ещё раз, чтобы снять цель';

  @override
  String get tapToRecord => 'Нажмите, чтобы записать';

  @override
  String get task => 'Задача';

  @override
  String get taskCancel => 'Отменить задачу';

  @override
  String taskCancelMsg(Object? p0) {
    return '«$p0» уйдёт из списков. Задача и её история сохранятся.';
  }

  @override
  String get taskCancelQ => 'Отменить задачу?';

  @override
  String get taskCancelledShort => 'отменена';

  @override
  String get taskDoneRecorded => 'Сделано — событие записано в журнал';

  @override
  String get taskDoneShort => 'сделано';

  @override
  String get taskMarkFailed => 'Не получилось отметить задачу';

  @override
  String get taskNew => 'Новая задача';

  @override
  String get taskNotSaved => 'Задача не сохранена: проверьте данные';

  @override
  String tasksCount(Object? p0) {
    return 'Задачи · $p0';
  }

  @override
  String get tasksIntro =>
      'Задача — намерение. «Сделано» записывает событие в журнал: с него считаются время, процессы и цели.';

  @override
  String tasksToday(Object? p0) {
    return 'Задачи на сегодня · $p0';
  }

  @override
  String get thisMonth => 'в этом месяце';

  @override
  String get thisMonthShort => 'этот';

  @override
  String get thisWeek => 'на этой неделе';

  @override
  String get thisWeekShort => 'эта';

  @override
  String get thursday => 'Четверг';

  @override
  String get time => 'Время';

  @override
  String get timeHours => 'Время, часов';

  @override
  String timeLine(Object? p0) {
    return 'Время: $p0';
  }

  @override
  String get timeMin => 'Время, мин';

  @override
  String timeWithSpec(Object? p0, Object? p1) {
    return 'время $p0$p1';
  }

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
  String get to => 'Куда';

  @override
  String get toEvents => 'В события';

  @override
  String get todayCaps => 'СЕГОДНЯ';

  @override
  String get tomorrowCap => 'Завтра';

  @override
  String tooBigForClipboard(Object? p0) {
    return '$p0 не помещается в буфер обмена, а сохранение файлом здесь недоступно';
  }

  @override
  String tooFewDays(Object? p0) {
    return 'Меньше $p0 дней с данными в периоде — по таким числам сравнивать рано.';
  }

  @override
  String get tooManyAttemptsShort =>
      'Слишком много попыток. Подождите и повторите';

  @override
  String totalN(Object? p0) {
    return 'всего: $p0';
  }

  @override
  String totalValue(Object? p0) {
    return 'всего $p0';
  }

  @override
  String touches(Object? p0) {
    return 'Затрагивает: $p0';
  }

  @override
  String get transactionsCaps => 'ОПЕРАЦИИ';

  @override
  String get tuesday => 'Вторник';

  @override
  String get turnOff => 'Отключить';

  @override
  String get txAccounting => 'Учёт операций';

  @override
  String get txAccountingHint =>
      'Доходы и расходы по категориям, динамика по месяцам';

  @override
  String get txAdded => 'Операция добавлена';

  @override
  String txAddedN(Object? p0) {
    return 'Добавлено операций: $p0';
  }

  @override
  String get txChanged => 'Операция изменена';

  @override
  String get txDeleted => 'Операция удалена';

  @override
  String get txEdit => 'Изменить операцию';

  @override
  String get txJournalFull =>
      'Журнал операций заполнен — новые операции не принимаются';

  @override
  String get txMarkedAsEvent =>
      'Операция отмечена событием — оно в журнале событий';

  @override
  String get txNew => 'Новая операция';

  @override
  String txRemovedN(Object? p0) {
    return 'Удалено операций: $p0';
  }

  @override
  String get type => 'Тип';

  @override
  String get typeResetToConfirm => 'Введите СБРОС для подтверждения';

  @override
  String get unarchive => 'Вернуть из архива';

  @override
  String get undo => 'Отменить';

  @override
  String get undoImport => 'Отменить импорт';

  @override
  String undoImportMsg(Object? p0, Object? p1) {
    return 'Операции импорта «$p0» ($p1) будут удалены из журнала. Запись о самом импорте останется.';
  }

  @override
  String get undoImportQ => 'Отменить импорт?';

  @override
  String undoneOn(Object? p0) {
    return 'отменён $p0';
  }

  @override
  String get unlock => 'Разблокировать';

  @override
  String get update => 'Обновить';

  @override
  String get usualMinutes => 'Обычно длится, мин';

  @override
  String get usualMinutesHelp =>
      'Необязательно. Подставится в запись события — время можно изменить. Учитывается только то, что записано.';

  @override
  String valuesByDay(Object? p0) {
    return 'Значения по дням. $p0';
  }

  @override
  String get version => 'Версия';

  @override
  String versionBuild(Object? p0, Object? p1) {
    return '$p0 (сборка $p1)';
  }

  @override
  String versionLine(Object? p0, Object? p1, Object? p2) {
    return 'событие: $p0 · записано: $p1$p2';
  }

  @override
  String get aboutRecord => 'О записи';

  @override
  String get versionNotSaved => 'Не удалось сохранить новую версию';

  @override
  String get versionSaved => 'Сохранена новая версия';

  @override
  String versionsSuffix(Object? p0) {
    return ' · версий: $p0';
  }

  @override
  String get voidAction => 'Отменить';

  @override
  String get voidedShort => 'отменено';

  @override
  String voidedSuffix(Object? p0) {
    return ' · отменено $p0';
  }

  @override
  String get volume7 => 'ОБЪЁМ ЗА 7 ДНЕЙ';

  @override
  String get volumeCaps => 'ОБЪЁМ НАГРУЗКИ (вес × повторы, кг)';

  @override
  String volumeChart(Object? p0, Object? p1) {
    return 'Объём нагрузки по $p0, кг: $p1';
  }

  @override
  String get volumeSplit7 => 'РАСПРЕДЕЛЕНИЕ ОБЪЁМА ЗА 7 ДНЕЙ';

  @override
  String wasAmount(Object? p0, Object? p1) {
    return 'сумма $p0$p1';
  }

  @override
  String wasCategory(Object? p0) {
    return 'категория «$p0»';
  }

  @override
  String wasDate(Object? p0) {
    return 'дата $p0';
  }

  @override
  String get wasInNetWorth => 'в капитале';

  @override
  String get wasNoNote => 'без заметки';

  @override
  String wasNote(Object? p0) {
    return 'заметка «$p0»';
  }

  @override
  String get wasOutOfNetWorth => 'вне капитала';

  @override
  String wasPrefix(Object? p0) {
    return 'Было: $p0';
  }

  @override
  String get wednesday => 'Среда';

  @override
  String weekBefore(Object? p0) {
    return 'Неделей раньше: $p0';
  }

  @override
  String get weekReview => 'Обзор недели';

  @override
  String get weekly => 'еженедельно';

  @override
  String get weeks8Short => '8 нед.';

  @override
  String weightChart(Object? p0) {
    return 'Вес, последние замеры, кг: $p0';
  }

  @override
  String get weightGoal => 'Цель по весу';

  @override
  String get weightKg => 'Вес, кг';

  @override
  String get weightMeasurement => 'Замер веса';

  @override
  String get weightMeasurements => 'Замеры веса';

  @override
  String get welcome => 'Добро пожаловать в Catenna';

  @override
  String get welcomeBody =>
      'Одно место для тела, денег, целей и связей между ними. Все данные хранятся на вашем устройстве. Знакомство займёт минуту — всё можно изменить позже в настройках.';

  @override
  String get whatHappened => 'Что произошло?';

  @override
  String get whatToDo => 'Что сделать';

  @override
  String get whatToTrack => 'ЗА ЧЕМ СЛЕДИТЬ';

  @override
  String get when => 'Когда';

  @override
  String get whenCaps => 'КОГДА';

  @override
  String get why => 'Почему';

  @override
  String get whyCloseHelp =>
      'Необязательно: достигнута, не актуальна, оставлена…';

  @override
  String withoutLinks(Object? p0) {
    return 'без связей: $p0';
  }

  @override
  String workoutEventNote(Object? p0, Object? p1) {
    return 'Подходов: $p0 · объём $p1 кг (из журнала тренировок)';
  }

  @override
  String workoutEventTitle(Object? p0) {
    return 'Тренировка: $p0';
  }

  @override
  String get workoutLog => 'Журнал тренировок';

  @override
  String get workoutLogHint => 'История подходов, прогрессия и объём';

  @override
  String get workoutRecorded => 'Тренировка записана событием';

  @override
  String workoutRecovery(Object? p0, Object? p1) {
    return 'Тренировка $p0 · $p1 (оценка)';
  }

  @override
  String get workoutToday => 'Тренировка сегодня';

  @override
  String get writeBackupToFolder => 'Записать копию в папку';

  @override
  String get yearAgo => 'Год назад';

  @override
  String get yearPeriod => 'Год / Период';

  @override
  String get yes => 'Да';

  @override
  String get yesterday => 'Вчера';

  @override
  String youDecided(Object? p0) {
    return 'Вы решили: $p0';
  }

  @override
  String get yourConclusion => 'ВАШ ВЫВОД';

  @override
  String get fillIn => 'Заполните поле';

  @override
  String numberNeeded(Object? p0) {
    return 'Нужно число, например $p0';
  }

  @override
  String rangeAllowed(Object? p0, Object? p1) {
    return 'Допустимо от $p0 до $p1';
  }

  @override
  String get discardQ => 'Закрыть без сохранения?';

  @override
  String get discardMsg => 'Введённое пропадёт.';

  @override
  String logCpRestored(Object? p0) {
    return 'Чекпоинт возвращён: «$p0»';
  }

  @override
  String textTooShort(Object? p0) {
    return 'Не короче $p0 знаков';
  }

  @override
  String textTooLong(Object? p0, Object? p1) {
    return 'Не длиннее $p0 знаков, сейчас $p1';
  }

  @override
  String get billNotPaid => 'Не отмечено: этот срок уже оплачен';

  @override
  String get date => 'Дата';

  @override
  String get rule => 'Правило';

  @override
  String get recurringDeleted => 'Правило удалено, созданные операции остались';

  @override
  String get txToEvent => 'Отметить событием';

  @override
  String get netWorthNotRecorded => 'В этот день капитал не записан';

  @override
  String salaryCur(Object? p0) {
    return 'Зарплата, $p0';
  }

  @override
  String get salaryEmpty =>
      'Точек пока нет. Добавьте год и зарплату — здесь появится график.';

  @override
  String get ruleDeleted => 'Правило удалено';

  @override
  String get ruleText => 'Текст в описании';

  @override
  String get ruleTextHelp =>
      'Операции, в описании которых он есть, получат эту категорию. Например, «Пятёрочка»';

  @override
  String get caloriesActive => 'активные';

  @override
  String get weightGoalHelp => 'Пометка для себя: на расчёты не влияет';

  @override
  String get linkNeedsTwoNodes => 'Для связи нужны хотя бы два узла';

  @override
  String get linkSameNode => 'Выберите два разных узла';

  @override
  String get passwordsDiffer => 'Пароли не совпадают';

  @override
  String get notCatennaBackupText =>
      'Это не копия Catenna: вставьте текст целиком';

  @override
  String get restoreFromClipboardQ => 'Восстановить из вставленной копии?';

  @override
  String get confirmation => 'Подтверждение';

  @override
  String get resetAdvice =>
      'Сначала сохраните копию: без неё стёртое не вернуть.';

  @override
  String get targetKg => 'Цель, кг';

  @override
  String targetCur(Object? p0) {
    return 'Цель, $p0';
  }

  @override
  String get deadline => 'Срок';

  @override
  String get checkpointDeleted => 'Чекпоинт удалён';

  @override
  String get chooseDimension => 'Выберите хотя бы одно измерение';

  @override
  String get chooseProcess => 'Выберите процесс';

  @override
  String get milestone => 'Веха';

  @override
  String get approxOptional => 'Примерно, необязательно';

  @override
  String get graphNothingToBuild =>
      'Процессов и целей пока нет. Добавьте их или создайте узел вручную.';

  @override
  String get recordNew => 'Записать';

  @override
  String tasksNoDate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ещё $n без даты',
      many: 'ещё $n без даты',
      few: 'ещё $n без даты',
      one: 'ещё $n без даты',
    );
    return '$_temp0';
  }

  @override
  String tagsLimit(Object? p0) {
    return 'Не больше $p0 меток на день';
  }

  @override
  String get checkinNothing =>
      'Нечего сохранять: поставьте оценку, добавьте метку или заметку';

  @override
  String get duration => 'Длительность';

  @override
  String get experimentEnded => 'Эксперимент завершён';

  @override
  String get ownCategoriesTitle => 'Свои категории';

  @override
  String get rulesTitle => 'Правила выписки';

  @override
  String get salaryPoint => 'Точка';

  @override
  String get openExport => 'Экспорт для чтения';

  @override
  String get openExportHint =>
      'Хроника, события, операции и другое — для Excel или текстового редактора; это не резервная копия';

  @override
  String get goalsEmpty =>
      'Целей пока нет. Цель — результат, к которому ведут ваши события и процессы.';

  @override
  String nodesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n узла',
      many: '$n узлов',
      few: '$n узла',
      one: '$n узел',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дня',
      many: '$n дней',
      few: '$n дня',
      one: '$n день',
    );
    return '$_temp0';
  }

  @override
  String get arrangedInCircle => 'Узлы расставлены по кругу';
}
