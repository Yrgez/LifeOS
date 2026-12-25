// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get aboutCaps => 'ABOUT';

  @override
  String get account => 'Account';

  @override
  String accountDeleteMsg(Object? p0, Object? p1, Object? p2) {
    return 'The account “$p0” and its balance history ($p1) will be deleted forever.$p2';
  }

  @override
  String get accountDeleteQ => 'Delete the account?';

  @override
  String get accountKindsHint => 'Deposit, broker, card, cash';

  @override
  String get accountNew => 'New account';

  @override
  String get accountsEmpty =>
      'Add accounts — net worth will be the sum of their balances, each with its date.';

  @override
  String get actions => 'Actions';

  @override
  String get activeAndPausedCaps => 'ONGOING AND PAUSED';

  @override
  String get activeCaloriesKcal => 'Active calories (kcal)';

  @override
  String get activitySummary => 'Today\'s activity summary';

  @override
  String get add => 'Add';

  @override
  String get addLower => 'add';

  @override
  String get addSet => '+ Set';

  @override
  String get after => 'AFTER';

  @override
  String get afterBackground => 'After going to the background';

  @override
  String afterStarts(Object? p0) {
    return 'AFTER\nstarts $p0';
  }

  @override
  String get afterWeeklyReview => 'after the weekly review';

  @override
  String get all => 'All';

  @override
  String allMilestones(Object? p0) {
    return 'All milestones ($p0)';
  }

  @override
  String get allOnGraph => 'All processes and goals are already on the graph';

  @override
  String allProcesses(Object? p0) {
    return 'All processes ($p0)';
  }

  @override
  String get allTasks => 'All tasks';

  @override
  String get allow => 'Allow';

  @override
  String get allowNotificationsHint =>
      'If Android does not ask, its notification settings for Catenna will open';

  @override
  String get almostDone => 'Almost done';

  @override
  String get almostDoneBody =>
      'Connect Health Connect so that steps and calories come in automatically, and choose how to start.';

  @override
  String alreadyLoaded(Object? p0) {
    return 'Already loaded earlier — skipped: $p0';
  }

  @override
  String amountCur(Object? p0) {
    return 'Amount, $p0';
  }

  @override
  String andAllVersions(Object? p0) {
    return ' and all its versions ($p0)';
  }

  @override
  String andMore(Object? p0) {
    return '…and $p0 more';
  }

  @override
  String get appLock => 'App lock';

  @override
  String get appLockOffHint => 'Ask for biometrics or PIN on opening';

  @override
  String get appLockOnHint =>
      'Biometrics or PIN on launch, on return and before exporting data';

  @override
  String get apply => 'Apply';

  @override
  String approxDays(Object? p0) {
    return '≈ $p0 d';
  }

  @override
  String approxHours(Object? p0) {
    return '≈ $p0 h';
  }

  @override
  String approxMinutes(Object? p0) {
    return '~$p0 min';
  }

  @override
  String get archive => 'Archive';

  @override
  String get archivedShort => 'archived';

  @override
  String get archivedSuffix => ' · archived';

  @override
  String get arrangeInCircle => 'Arrange in a circle';

  @override
  String atTime(Object? p0) {
    return 'at $p0';
  }

  @override
  String get attFocused => 'Focused';

  @override
  String get attScattered => 'Scattered';

  @override
  String attentionLine(Object? p0, Object? p1, Object? p2) {
    return 'Attention: focused $p0 · scattered $p1$p2';
  }

  @override
  String attentionMarked(Object? p0, Object? p1) {
    return ' (marked in $p0 of $p1 with time)';
  }

  @override
  String get authFailedShort => 'Could not confirm it is you';

  @override
  String autoBackupIntro(Object? p0) {
    return 'The data is stored only on the phone. Automatic backup puts an encrypted copy into a folder you choose, at the interval you choose. A cloud folder works if the system folder picker shows it. The last $p0 backups are kept.';
  }

  @override
  String get autoByMetric => 'checked automatically by the metric';

  @override
  String get autoCanBeEmpty => 'Can be left empty for an automatic one';

  @override
  String get autoIncome => 'Auto: monthly income ≥';

  @override
  String get autoNetWorth => 'Auto: net worth ≥';

  @override
  String get autoOneRm => 'Auto: estimated 1RM ≥';

  @override
  String get back => 'Back';

  @override
  String get back2 => 'Back';

  @override
  String get backLower => 'back';

  @override
  String get backingUp => 'Backing up…';

  @override
  String get backupBadHeader => 'The backup header is damaged';

  @override
  String get backupCaps => 'BACKUP';

  @override
  String get backupDestination => 'Where to';

  @override
  String get backupEncrypted => 'The backup is encrypted';

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupExportHint =>
      'To a file or the clipboard, with or without a password';

  @override
  String get backupFailed => 'Automatic backup failed';

  @override
  String backupFileSaved(Object? p0) {
    return 'Backup “$p0” saved';
  }

  @override
  String backupFileSavedEncrypted(Object? p0) {
    return 'Encrypted backup “$p0” saved. Do not forget the password — it cannot be recovered';
  }

  @override
  String get backupFolder => 'Backup folder';

  @override
  String get backupImport => 'Import backup';

  @override
  String backupNoFolderAccess(Object? p0) {
    return 'no access to the folder “$p0” — choose it again';
  }

  @override
  String get backupNoPassword => 'backup password not found — set it again';

  @override
  String get backupNotConfirmed =>
      'The backup was written, but the folder did not confirm it in full — previous backups are kept. Check the folder and free space.';

  @override
  String get backupNotEncrypted => 'This is not an encrypted Catenna backup';

  @override
  String backupNotWritten(Object? p0) {
    return 'Backup not written: $p0';
  }

  @override
  String get backupNow => 'Back up now';

  @override
  String get backupOtherVersion =>
      'The backup was created by another version of the app';

  @override
  String get backupPartialData =>
      'the data was not read completely — no backup made, earlier backups are kept';

  @override
  String get backupPassword => 'Backup password';

  @override
  String get backupPasswordShort => 'Backup password';

  @override
  String get backupReadFailed =>
      'Could not read the backup — the data was not changed';

  @override
  String get backupSaveFailed => 'Could not save the backup file';

  @override
  String get backupToClipboard => 'To the clipboard';

  @override
  String get backupToFile => 'To a file (recommended)';

  @override
  String get backupTooBigForClipboard =>
      'The backup does not fit in the clipboard — save it to a file';

  @override
  String backupWriteFailed(Object? p0) {
    return 'backup not written: $p0';
  }

  @override
  String backupWritten(Object? p0) {
    return 'Backup written: $p0';
  }

  @override
  String get backupWrongPassword => 'Wrong password or the backup is damaged';

  @override
  String get backupsFolderDefault => 'backups';

  @override
  String get balanceCaps => 'BALANCE';

  @override
  String balanceNowCur(Object? p0) {
    return 'Balance now, $p0';
  }

  @override
  String get barLengthTime => 'Bar length shows the recorded time.';

  @override
  String get before => 'BEFORE';

  @override
  String get bestHighest => 'highest';

  @override
  String get bestMonth => 'best month';

  @override
  String get bestRecord => 'record';

  @override
  String bestVolumeDay(Object? p0, Object? p1) {
    return ' •  best day by volume: $p0 kg ($p1)';
  }

  @override
  String get bill => 'Bill';

  @override
  String get billAmountHelp => 'Empty — the amount differs each time';

  @override
  String get billDeadlines => 'Bill due dates';

  @override
  String billDeleteMsg(Object? p0) {
    return '“$p0” and its payment history will be deleted. The expense transactions stay in the log. To simply stop paying it — “Archive”.';
  }

  @override
  String get billDeleteQ => 'Delete the bill?';

  @override
  String get billMonthly => 'every month';

  @override
  String get billNew => 'New bill';

  @override
  String get billNextDue => 'Next due date';

  @override
  String get billNotSaved => 'Bill not saved: check the data';

  @override
  String get billOnce => 'once';

  @override
  String billPaidLine(Object? p0, Object? p1, Object? p2) {
    return '$p0: due $p1 paid$p2';
  }

  @override
  String billPaidTxSuffix(Object? p0) {
    return ' · transaction $p0';
  }

  @override
  String get billPayAmountHelp => 'Empty — mark as paid without a transaction';

  @override
  String billPayment(Object? p0) {
    return 'Payment: $p0';
  }

  @override
  String get billTitleHelp => 'For example, internet, rent, insurance';

  @override
  String billTxNote(Object? p0) {
    return 'Bill: $p0';
  }

  @override
  String get billUndoLastPayment => 'Undo last payment';

  @override
  String get billUndoPayment => 'Undo payment';

  @override
  String get billUndoPaymentMsg =>
      'The payment record and the transaction it created will be deleted.';

  @override
  String get billUndoPaymentQ => 'Undo the last payment?';

  @override
  String get billYearly => 'every year';

  @override
  String get billsEmpty =>
      'No bills. Add what you pay regularly: internet, rent, insurance, subscriptions.';

  @override
  String get billsHint =>
      'Internet, rent, insurance — due date and amount in front of you';

  @override
  String get bmi => 'BMI';

  @override
  String get bmiCaveat =>
      'Does not account for muscle and fat — a rough guideline';

  @override
  String bmiLine(Object? p0, Object? p1) {
    return '$p0 · height $p1 cm';
  }

  @override
  String bmiMeasuredOn(Object? p0) {
    return 'Weight measured $p0';
  }

  @override
  String get bmiNormal => 'normal';

  @override
  String get bmiObese => 'obese';

  @override
  String get bmiOver => 'overweight';

  @override
  String get bmiUnder => 'underweight';

  @override
  String get bodyGoalGain => 'Gain';

  @override
  String get bodyGoalLose => 'Lose weight';

  @override
  String get bodyGoalMaintain => 'Maintain';

  @override
  String get bodySectionsHidden =>
      'The “Weight & BMI” and “Workouts” sections are hidden. Turn them on in Settings, “Sections”. Body events and processes are still in “Events” and the Chronicle.';

  @override
  String get bodySubtitle => 'Weight, recovery, workouts';

  @override
  String get buildDev => 'development build';

  @override
  String get buildFromProcesses => 'Build from processes and goals';

  @override
  String get byDays => 'day';

  @override
  String get byDimensionCaps => 'BY DIMENSION';

  @override
  String get byPlan => 'by plan';

  @override
  String get byProcessCaps => 'BY PROCESS';

  @override
  String get byWeeks => 'week';

  @override
  String get calories => 'Calories';

  @override
  String get canBeEmpty => 'Can be left empty';

  @override
  String get cancel => 'Cancel';

  @override
  String get catFood => 'Food';

  @override
  String get catFun => 'Entertainment';

  @override
  String get catHealth => 'Health';

  @override
  String get catHousing => 'Housing';

  @override
  String get catInvest => 'Interest & investments';

  @override
  String get catOther => 'Other';

  @override
  String get catTransferIn => 'Transfer to self: in';

  @override
  String get catTransferOut => 'Transfer to self: out';

  @override
  String get catSalary => 'Salary';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catSideIncome => 'Side income';

  @override
  String get catSubscriptions => 'Subscriptions';

  @override
  String get catTransport => 'Transport';

  @override
  String get categoriesAndRules => 'Categories and rules';

  @override
  String get category => 'Category';

  @override
  String get categoryDeleted => 'category deleted';

  @override
  String get categoryEllipsis => 'Category…';

  @override
  String get categoryExists => 'Not saved: this category already exists';

  @override
  String get categoryFixLater =>
      'The category of each transaction can be corrected later in the transaction log.';

  @override
  String categoryLine(Object? p0, Object? p1, Object? p2) {
    return '$p0 · transactions $p1$p2';
  }

  @override
  String get categoryNew => 'New category';

  @override
  String get catennaLocked => 'The app is locked';

  @override
  String chainLeadsTo(Object? p0, Object? p1, Object? p2) {
    return 'Through the chain of links it leads to $p0: $p1$p2';
  }

  @override
  String get changeNetWorth => 'Change net worth';

  @override
  String get changeNetWorthHint =>
      'Usually off: past spending is already reflected in the net worth you entered';

  @override
  String chartSummary(
      Object? p0, Object? p1, Object? p2, Object? p3, Object? p4) {
    return 'points: $p0; first $p1, last $p2, lowest $p3, highest $p4';
  }

  @override
  String get checkIn => 'Day check-in';

  @override
  String checkinEditsSuffix(Object? p0, Object? p1) {
    return ' · edits: $p0, last $p1';
  }

  @override
  String get checkinNotSaved =>
      'Check-in not saved: check the tags and the date';

  @override
  String get checkinNoteHint => 'One line about the day — optional';

  @override
  String checkinRecorded(Object? p0, Object? p1, Object? p2) {
    return 'Recorded $p0 $p1$p2. An edit is saved as a new version.';
  }

  @override
  String get checkinScaleHint => '1 — hard, 3 — ordinary, 5 — great';

  @override
  String checkinsOf(Object? p0, Object? p1) {
    return 'Day check-ins · $p0 of $p1';
  }

  @override
  String get checkpointAdd => 'Add checkpoint';

  @override
  String get checkpointDelete => 'Delete checkpoint';

  @override
  String get checkpointNew => 'New checkpoint';

  @override
  String get checkpoints => 'Checkpoints';

  @override
  String checkpointsOf(Object? p0, Object? p1) {
    return 'checkpoints $p0 of $p1';
  }

  @override
  String get chooseDateAmount => 'Choose the date and amount columns.';

  @override
  String get chooseFile => 'Choose a file';

  @override
  String get chooseFolderAndPassword =>
      'First choose a folder and set a password';

  @override
  String get chosen => 'chosen';

  @override
  String chronGoal(Object? p0) {
    return 'Goal “$p0”';
  }

  @override
  String get chronProcessStarted => 'Process started';

  @override
  String chronProcessStatus(Object? p0) {
    return 'Process $p0';
  }

  @override
  String get chronicle => 'Chronicle';

  @override
  String get chronicleEmpty =>
      'The chronicle is empty for now. It builds itself: from events, processes, goals and the state of each day.';

  @override
  String get chronicleMarkdown => 'Chronicle (Markdown)';

  @override
  String get chronicleMarkdownHint => 'Text: months, days, events and notes';

  @override
  String get cleanStart => 'Clean start';

  @override
  String get cleanStartBody =>
      'Everything starts from zero — you fill in only what you need.';

  @override
  String get clear => 'Clear';

  @override
  String get clipboardEmpty =>
      'The clipboard is empty: copy the statement text (CSV)';

  @override
  String get close => 'Close';

  @override
  String closedGoals(Object? p0) {
    return 'Closed goals ($p0)';
  }

  @override
  String closedOn(Object? p0) {
    return 'closed $p0';
  }

  @override
  String get columnAmountSigned => 'Amount (±)';

  @override
  String get columnDate => 'Date';

  @override
  String get columnDescription => 'Description';

  @override
  String get columnIncoming => 'Incoming';

  @override
  String columnN(Object? p0) {
    return 'column $p0';
  }

  @override
  String get columnOutgoing => 'Outgoing';

  @override
  String get columnsCaps => 'COLUMNS';

  @override
  String get columnsRecognized =>
      'Recognized by their names — correct them if needed.';

  @override
  String get complete => 'Complete';

  @override
  String get conclusionHint =>
      'What did you notice? Keep going, drop it, change it?';

  @override
  String get conclusionSaved => 'Conclusion saved';

  @override
  String get confirm => 'Confirm';

  @override
  String get confirmIdentity => 'Confirm your identity to continue';

  @override
  String get connect => 'Connect';

  @override
  String get connectAction => 'Connect';

  @override
  String get continueAction => 'Continue';

  @override
  String copiedToClipboard(Object? p0) {
    return '$p0 — in the clipboard. Paste it into a file or a spreadsheet';
  }

  @override
  String copyFailed(Object? p0) {
    return 'Could not copy $p0 to the clipboard';
  }

  @override
  String get copyFromClipboard => 'Restore from clipboard';

  @override
  String get copyFromClipboardHint => 'Plain or encrypted; replaces all data';

  @override
  String get correctNewVersion => 'Correct (new version)';

  @override
  String get countInNetWorth => 'Count in net worth';

  @override
  String countedEventsCaps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n EVENTS',
      one: '1 EVENT',
    );
    return 'COUNTED: $_temp0';
  }

  @override
  String cpIncome(Object? p0) {
    return 'Income ≥ $p0 / month';
  }

  @override
  String cpNetWorth(Object? p0) {
    return 'Net worth ≥ $p0';
  }

  @override
  String cpOneRm(Object? p0, Object? p1) {
    return 'Estimated 1RM “$p0” ≥ $p1 kg';
  }

  @override
  String get create => 'Create';

  @override
  String get csvActiveKcal => 'active kcal';

  @override
  String get csvActivitySource => 'activity source';

  @override
  String get csvAmount => 'amount';

  @override
  String get csvAttention => 'attention';

  @override
  String get csvCategory => 'category';

  @override
  String get csvDay => 'day';

  @override
  String get csvDimensions => 'dimensions';

  @override
  String get csvEnergy => 'energy';

  @override
  String get csvEst1rm => 'estimated 1RM';

  @override
  String get csvExpense => 'expense';

  @override
  String get csvGoals => 'goals';

  @override
  String get csvGraphNodes => 'graph nodes';

  @override
  String get csvImport => 'import';

  @override
  String get csvInNetWorth => 'in net worth';

  @override
  String get csvIncome => 'income';

  @override
  String get csvKind => 'kind';

  @override
  String get csvManual => 'manual';

  @override
  String get csvMinutes => 'minutes';

  @override
  String get csvMoney => 'money';

  @override
  String get csvMuscleGroup => 'muscle group';

  @override
  String get csvNetWorth => 'net worth';

  @override
  String get csvNo => 'no';

  @override
  String get csvNote => 'note';

  @override
  String get csvProcesses => 'processes';

  @override
  String get csvProteinG => 'protein g';

  @override
  String get csvRating => 'rating';

  @override
  String get csvRecorded => 'recorded';

  @override
  String get csvRecurring => 'recurring';

  @override
  String get csvReps => 'reps';

  @override
  String get csvSleepMin => 'sleep min';

  @override
  String get csvSource => 'source';

  @override
  String get csvSteps => 'steps';

  @override
  String get csvSupersedes => 'supersedes';

  @override
  String get csvTransfer => 'transfer';

  @override
  String get csvTags => 'tags';

  @override
  String get csvTitle => 'title';

  @override
  String get csvType => 'type';

  @override
  String get csvVoided => 'voided';

  @override
  String get csvWeightKg => 'weight kg';

  @override
  String get csvWhen => 'when';

  @override
  String get csvYes => 'yes';

  @override
  String get currency => 'Currency';

  @override
  String currencyChanged(Object? p0) {
    return 'The symbol changed to $p0. Amounts are not converted — the app does not know the exchange rate.';
  }

  @override
  String currencyLine(Object? p0, Object? p1) {
    return '$p0 — $p1 (symbol only)';
  }

  @override
  String get daily => 'daily';

  @override
  String get dailyGoals => 'Daily goals';

  @override
  String get dailyGoalsBody =>
      'The steps goal is shown on the main screen, the protein goal in “Today’s health”. Both are optional.';

  @override
  String get dailyGoalsCaps => 'DAILY GOALS';

  @override
  String get damagedAccounts => 'accounts';

  @override
  String get damagedBills => 'bills to pay';

  @override
  String get damagedCategories => 'categories';

  @override
  String get damagedCheckins => 'day check-ins';

  @override
  String get damagedDays => 'days';

  @override
  String get damagedEvents => 'events';

  @override
  String get damagedExperiments => 'experiments';

  @override
  String get damagedGoals => 'goals';

  @override
  String get damagedGraph => 'graph';

  @override
  String get damagedImportRules => 'statement rules';

  @override
  String damagedProblem(Object? p0) {
    return 'Damaged: $p0. Changes are not saved so that the real data is not overwritten. Restore it from a backup (Settings).';
  }

  @override
  String get damagedProcesses => 'processes';

  @override
  String get damagedRecurring => 'recurring transactions';

  @override
  String get damagedSets => 'sets';

  @override
  String get damagedSettings => 'settings';

  @override
  String get damagedTasks => 'tasks';

  @override
  String get damagedTransactions => 'transactions';

  @override
  String get damagedWeight => 'weight';

  @override
  String get dataCaps => 'DATA';

  @override
  String get dataFormat => 'Data format';

  @override
  String dataFormatLine(Object? p0) {
    return 'JSON v$p0 • SQLite storage';
  }

  @override
  String get dataOnlyHere =>
      'The data is only on this phone. Set up automatic backup — it takes a couple of minutes';

  @override
  String get dataReset => 'Data reset';

  @override
  String get dateDayFirst => 'day, month (31/12)';

  @override
  String get dateMonthFirst => 'month, day (12/31)';

  @override
  String get dateOrder => 'Date order';

  @override
  String get dataRestored => 'Data restored';

  @override
  String get dateEllipsis => 'Date…';

  @override
  String get datesCaption => 'DATES';

  @override
  String get dayChecked => 'Day checked in';

  @override
  String get dayHealth => 'Today\'s health';

  @override
  String dayOfDays(Object? p0, Object? p1) {
    return 'day $p0 of $p1';
  }

  @override
  String get dayOfMonth => 'Day of month (1–31)';

  @override
  String dayRatingLine(Object? p0, Object? p1, Object? p2) {
    return '$p0: $p1 of $p2';
  }

  @override
  String dayRatingOf(Object? p0, Object? p1) {
    return 'rating $p0 of $p1';
  }

  @override
  String get days28 => 'DAYS WITH SETS, LAST 28';

  @override
  String get days2Ago => '2 days ago';

  @override
  String get days3Ago => '3 days ago';

  @override
  String get days4Ago => '4 days ago';

  @override
  String get days5Ago => '5 days ago';

  @override
  String get days6Ago => '6 days ago';

  @override
  String get days7Short => '7 d';

  @override
  String daysAgo(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgoParen(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 days ago',
      one: '1 day ago',
    );
    return ' ($_temp0)';
  }

  @override
  String daysLeftDate(int p0, Object? p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 days left',
      one: '1 day left',
    );
    return '$_temp0 • $p1';
  }

  @override
  String daysRated(Object? p0, Object? p1) {
    return 'days rated: $p0 of $p1';
  }

  @override
  String daysWithData(Object? p0, Object? p1) {
    return 'days with data: $p0 of $p1';
  }

  @override
  String daysWithEvents(Object? p0, Object? p1) {
    return 'days with events: $p0 of $p1';
  }

  @override
  String get dbEncrypted => 'Database encrypted';

  @override
  String deadlineOn(Object? p0) {
    return 'Deadline: $p0';
  }

  @override
  String get deadlineToday => 'Due today';

  @override
  String get debtMinusHint => 'Debt — with a minus sign';

  @override
  String get decrypt => 'Remove encryption';

  @override
  String get decryptAndReplace => 'Decrypt and replace the data';

  @override
  String get decryptDbMsg =>
      'The data will again be stored on the device unencrypted. This takes a few seconds.';

  @override
  String get decryptDbQ => 'Remove encryption?';

  @override
  String get decrypting => 'Removing encryption…';

  @override
  String get decryptingProgress => 'Decrypting…';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAndStartOver => 'Delete and start over';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get deleteForeverQ => 'Delete forever?';

  @override
  String get demoCp1 => 'Skills audit and system design';

  @override
  String get demoCp2 => 'Lead / Head grade (salary 380,000)';

  @override
  String get demoCp3 => 'Launch a second income stream (consulting)';

  @override
  String get demoCp4 => 'An offer of 500k+ with bonuses';

  @override
  String get demoCp5 => 'Bench 90 kg for 5 reps';

  @override
  String get demoCp6 => 'Run 10 km without stopping';

  @override
  String get demoCp7 => 'Bench 100 kg for 1 rep';

  @override
  String get demoCp8 => 'Finish a half marathon (21.1 km)';

  @override
  String get demoGoal1 => 'Career level-up: income 500,000 a month';

  @override
  String get demoGoal1Cat => 'Career & finance';

  @override
  String get demoGoal2 => 'Sport: 100 kg bench press and a half marathon';

  @override
  String get demoGoal2Cat => 'Sport & body';

  @override
  String get demoNodeBench => 'Goal: bench 100';

  @override
  String get demoNodeCushion => 'Safety cushion 1M';

  @override
  String get demoNodeGoal500 => 'Goal: 500k';

  @override
  String get demoNodeSleep => 'Sleep / rest';

  @override
  String get demoSet1 => '14 kg × 15';

  @override
  String get demoSet10 => '120 kg × 8';

  @override
  String get demoSet11 => 'Shrugs 90 kg × 12';

  @override
  String get demoSet12 => 'Pull-ups +20 kg × 6';

  @override
  String get demoSet13 => 'French press 45 kg × 8';

  @override
  String get demoSet14 => 'Bridge 140 kg × 10';

  @override
  String get demoSet15 => 'Deadlift 120 kg × 8';

  @override
  String get demoSet16 => 'Raises 100 kg × 15';

  @override
  String get demoSet2 => '16 kg × 12';

  @override
  String get demoSet3 => '80 kg × 12';

  @override
  String get demoSet4 => '100 kg × 6';

  @override
  String get demoSet5 => 'Crunches +15 kg × 20';

  @override
  String get demoSet6 => '35 kg × 10';

  @override
  String get demoSet7 => '40 kg × 8';

  @override
  String get demoSet8 => 'Grip 40 kg × 40 s';

  @override
  String get demoSet9 => '100 kg × 10';

  @override
  String get demoUserName => 'Alex';

  @override
  String get description => 'Description';

  @override
  String get detailsContext => 'Details, context';

  @override
  String get diagnosticLog => 'Diagnostic log';

  @override
  String diagnosticLogHint(Object? p0, Object? p1, Object? p2) {
    return 'Entries: $p0 · deviations $p1 · failures $p2';
  }

  @override
  String get dimBody => 'Body';

  @override
  String get dimMaterial => 'Material';

  @override
  String get dimMind => 'Mind';

  @override
  String get dimensions => 'Dimensions';

  @override
  String get dimensionsCaps => 'DIMENSIONS';

  @override
  String get dimensionsDefault =>
      'Dimensions (by default — from the process or goal)';

  @override
  String directViaProcesses(Object? p0, Object? p1) {
    return ' (directly $p0, via processes $p1)';
  }

  @override
  String get disableAutoBackup => 'Turn off automatic backup';

  @override
  String get disableAutoBackupMsg =>
      'The app will forget the folder and the backup password. Backups already made stay in the folder.';

  @override
  String get disableAutoBackupQ => 'Turn off automatic backup?';

  @override
  String get disableSync => 'Turn off sync';

  @override
  String doesNotFit(Object? p0) {
    return 'Does not fit in the log: $p0 free';
  }

  @override
  String get done => 'Done';

  @override
  String doneOn(Object? p0) {
    return 'done $p0';
  }

  @override
  String get doneThisWeekCaps => 'DONE THIS WEEK';

  @override
  String dueInDays(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: 'in $p0 days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get dueToday => 'today';

  @override
  String get dueTomorrow => 'tomorrow';

  @override
  String duplicatesN(Object? p0) {
    return 'duplicates $p0';
  }

  @override
  String get eachOnNewLine => 'Each on a new line';

  @override
  String get eachPointDay => 'Each point is one day with data';

  @override
  String earlierMonths(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: '$p0 more months',
      one: '1 more month',
    );
    return 'Earlier ($_temp0)';
  }

  @override
  String get edgeConflicts => 'Hinders';

  @override
  String get edgeRelated => 'Related';

  @override
  String get edgeSupports => 'Helps';

  @override
  String get edit => 'Edit';

  @override
  String get editDescription => 'Edit description';

  @override
  String get editNetWorthIncome => 'Edit net worth and income';

  @override
  String editedOn(Object? p0) {
    return 'edited $p0';
  }

  @override
  String editsList(Object? p0) {
    return 'Edits:\n$p0';
  }

  @override
  String get emptyNoDeadline => 'Empty — no deadline';

  @override
  String get emptyNoLimit => 'Empty — no limit';

  @override
  String get emptyNotSet => 'Empty — not set';

  @override
  String get emptyNotSpecified => 'Empty — not specified';

  @override
  String get emptyNoGoal => 'Empty — no goal';

  @override
  String get encChangeFailed =>
      'Could not change encryption. The data was not changed.';

  @override
  String get encChangeFailedShort => 'Could not change encryption';

  @override
  String get encUnavailable =>
      'Database encryption is not available on this device';

  @override
  String get encrypt => 'Encrypt';

  @override
  String get encryptAlsoMsg =>
      'The lock closes the app screen, not the data itself: whoever gets at the phone files (root, memory extraction) can read the database. Encryption protects against that as well. The key lives only on this phone — if it is lost, the data can be restored only from a backup, so turn on automatic backups. This takes a few seconds.';

  @override
  String get encryptAlsoQ => 'Encrypt the data too?';

  @override
  String get encryptBackupFailed => 'Could not encrypt the backup';

  @override
  String get encryptDb => 'Encrypt the database';

  @override
  String get encryptDbMsg =>
      'The data on the device will be encrypted with a key from secure storage (Android Keystore). If you clear the app data or move it to another phone without a backup, the encrypted data cannot be recovered. Export a backup first. This takes a few seconds.';

  @override
  String get encryptDbQ => 'Encrypt the database?';

  @override
  String get encryptOffHint => 'Off: the data is stored unencrypted';

  @override
  String get encryptOnHint => 'On: the data on the device is encrypted';

  @override
  String get encryptWithPassword => 'Encrypt with a password (recommended)';

  @override
  String get encryptedBackupCopied =>
      'Encrypted backup copied. Do not forget the password — it cannot be recovered';

  @override
  String get encrypting => 'Encrypting data…';

  @override
  String get encryptingBackup => 'Encrypting the backup…';

  @override
  String get encryptionRemoved => 'Encryption removed';

  @override
  String get endToday => 'End today';

  @override
  String endedOn(Object? p0) {
    return 'ended $p0';
  }

  @override
  String get energyHelp =>
      'Energy — your estimate of how much effort it took (1 — almost none, 5 — everything)';

  @override
  String energyLine(Object? p0) {
    return 'Energy: $p0';
  }

  @override
  String energyOf(Object? p0, Object? p1) {
    return 'Energy $p0 of $p1';
  }

  @override
  String energyValue(Object? p0) {
    return 'energy $p0/5';
  }

  @override
  String energyCount(Object? p0, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n events',
      one: '1 event',
    );
    return '$_temp0 at $p0';
  }

  @override
  String energyLower(Object? p0) {
    return 'energy: $p0';
  }

  @override
  String get enterHeight => 'Enter your height';

  @override
  String get enterManually => 'Enter manually';

  @override
  String get entityDeleted =>
      'This entry no longer exists — the node keeps its last name';

  @override
  String entityEventsResources(Object? p0) {
    return '$p0: events and resources';
  }

  @override
  String get errorShort => 'error';

  @override
  String get est1rm => 'Estimated 1RM';

  @override
  String est1rmCaps(Object? p0) {
    return 'ESTIMATED 1RM • $p0';
  }

  @override
  String est1rmChart(Object? p0) {
    return 'Estimated 1RM, kg: $p0';
  }

  @override
  String est1rmLine(Object? p0, Object? p1) {
    return 'est. 1RM $p0 · $p1';
  }

  @override
  String get exportNotRead =>
      'Your data was not read, so the file would be empty. Restart the app.';

  @override
  String get exportPartialAction => 'Save the incomplete file';

  @override
  String get exportPartialMsg =>
      'Some records are damaged and will not be in the file. Keep your earlier full backups.';

  @override
  String get exportPartialQ => 'Your data was read only in part';

  @override
  String get lockConfirmReplace => 'Confirm to replace or erase your data';

  @override
  String get lockNotSaved =>
      'The setting was not saved. Check the free space and try again.';

  @override
  String get no => 'No';

  @override
  String progressionLine(Object? p0, Object? p1, Object? p2, Object? p3) {
    return '$p0 → $p1: $p2 → $p3';
  }

  @override
  String get event => 'Event';

  @override
  String eventDeleteMsg(Object? p0, Object? p1) {
    return 'The event “$p0”$p1 will be deleted permanently. To simply remove it from the current picture, use “Void”.';
  }

  @override
  String get eventKind => 'Event kind';

  @override
  String get eventNew => 'New event';

  @override
  String get eventNewVersion => 'New version of the event';

  @override
  String get eventNotRecorded => 'Could not record the event';

  @override
  String get eventNotSaved => 'Event not saved: check the data';

  @override
  String get eventSaved => 'Event recorded';

  @override
  String get eventVoided => 'Event voided and kept in history';

  @override
  String get events => 'Events';

  @override
  String get eventsAndEnergy => 'Events and energy';

  @override
  String eventsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String get eventsEmpty =>
      'No events yet. Record what happens: a workout, a class, a purchase, a decision — this is how the objective history of your path builds up.';

  @override
  String get eventsFull =>
      'The event log is full — new events are not accepted';

  @override
  String processDots(Object? p0) {
    return 'Days with events: $p0';
  }

  @override
  String inTotal(Object? p0) {
    return 'in total: $p0';
  }

  @override
  String get everything => 'Everything';

  @override
  String expectation(Object? p0) {
    return 'Expectation: $p0';
  }

  @override
  String get experimentTodayLater =>
      'Today is still in progress — it will be compared tomorrow.';

  @override
  String get expense => 'Expense';

  @override
  String get expenseCaps => 'EXPENSES';

  @override
  String get expenseCategory => 'Expense category';

  @override
  String get expenseCategoryPl => 'Expense category';

  @override
  String get expenseShort => 'expense';

  @override
  String get expensesFromLogCaps => 'EXPENSES FROM THE TRANSACTION LOG';

  @override
  String expensesPerMonthCur(Object? p0) {
    return 'Monthly expenses, $p0';
  }

  @override
  String forMonth(Object? p0) {
    return 'for $p0';
  }

  @override
  String expensesWithCount(Object? p0, Object? p1) {
    return '$p0 · transactions: $p1';
  }

  @override
  String get experiment => 'Experiment';

  @override
  String get experimentChange => 'What I’m changing';

  @override
  String get experimentChangeHint => 'For example: no screens after 22:00';

  @override
  String experimentCompareHelp(int n, Object? p0) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'Comparison: $_temp0 before $p0 and as many from that date. The metric and the dates cannot be changed later — so the comparison cannot be quietly adjusted.';
  }

  @override
  String get experimentDeleteMsg =>
      'The metric data stays in the logs — only the experiment itself is deleted.';

  @override
  String get experimentDeleteQ => 'Delete the experiment?';

  @override
  String get experimentExpect => 'What I expect (optional)';

  @override
  String get experimentExpectHint => 'For example: I will sleep longer';

  @override
  String get experimentNew => 'New experiment';

  @override
  String get experimentNotSaved => 'Experiment not saved: check the data';

  @override
  String experimentStageLine(Object? p0) {
    return 'Experiment · $p0';
  }

  @override
  String get experimentsEmpty => 'No experiments yet';

  @override
  String get experimentsIntro =>
      'Change one thing and see what happened to a metric: the “before” and “after” periods side by side. This is an observation, not proof — you draw the conclusions.';

  @override
  String get exportAction => 'Export';

  @override
  String get exportCheckins => 'Day check-ins (CSV)';

  @override
  String get exportCheckinsHint => 'Rating, tags, note; all versions';

  @override
  String get exportDays => 'Days (CSV)';

  @override
  String get exportDaysHint => 'Steps, sleep, protein, net worth by day';

  @override
  String get exportEvents => 'Events (CSV)';

  @override
  String get exportEventsHint => 'All versions, voided ones marked';

  @override
  String get exportSets => 'Sets (CSV)';

  @override
  String get exportSetsHint => 'Workout log with estimated 1RM';

  @override
  String get exportTransactions => 'Transactions (CSV)';

  @override
  String get exportTransactionsHint => 'Income and expenses';

  @override
  String get exportWeight => 'Weight (CSV)';

  @override
  String get exportWeightHint => 'Measurements with their source';

  @override
  String factsEvents(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n events',
      one: '1 event',
    );
    return 'Facts · $_temp0';
  }

  @override
  String failedWith(Object? p0) {
    return 'Failed: $p0';
  }

  @override
  String figureChooseMuscle(Object? p0) {
    return 'Figure, $p0: choose a muscle';
  }

  @override
  String get fileOpenFailed =>
      'Could not open the file. Try again or paste the text from the clipboard';

  @override
  String get fileOpenFailedShort => 'Could not open the file';

  @override
  String fileSaveFailed(Object? p0) {
    return 'Could not save the file “$p0”';
  }

  @override
  String fileSaved(Object? p0, Object? p1) {
    return '$p0 — file “$p1” saved';
  }

  @override
  String get fileTooBig =>
      'The file is larger than 5 MB — export the statement for a shorter period';

  @override
  String get fileTooBigForBackup => 'The file is too large for a backup';

  @override
  String get finishedCaps => 'COMPLETED AND STOPPED';

  @override
  String firstNShown(Object? p0) {
    return ' (first $p0 shown)';
  }

  @override
  String get folderChoiceFailed =>
      'Could not choose the folder. The reason is in the diagnostic log';

  @override
  String get forDate => 'For a date…';

  @override
  String get forToday => 'For today';

  @override
  String get forTomorrow => 'For tomorrow';

  @override
  String get forgetFolderAndPassword => 'Forget the folder and the password';

  @override
  String get format => 'Format';

  @override
  String foundN(Object? p0, Object? p1) {
    return 'Found: $p0$p1';
  }

  @override
  String get frequentNoRuleCaps => 'FREQUENT DESCRIPTIONS WITHOUT A RULE';

  @override
  String get friday => 'Friday';

  @override
  String get from => 'From';

  @override
  String get fromClipboard => 'from the clipboard';

  @override
  String fromLog(Object? p0) {
    return 'From the log: $p0';
  }

  @override
  String get fromStatement => 'from statement';

  @override
  String fromTo(Object? p0, Object? p1) {
    return 'from $p0 to $p1';
  }

  @override
  String get front => 'Front';

  @override
  String get frontLower => 'front';

  @override
  String get goToEvents => 'Go to events';

  @override
  String get goal => 'Goal';

  @override
  String get goalCategoryDefault => 'Strategy';

  @override
  String get goalClose => 'Close goal';

  @override
  String get goalDeleteForeverQ => 'Delete the goal forever?';

  @override
  String goalDeleteMsg(Object? p0) {
    return 'The goal “$p0” and its change log will be deleted. Events stay (marked “goal deleted”). To simply stop pursuing it, choose “Close goal”.';
  }

  @override
  String get goalDeleted => 'goal deleted';

  @override
  String get goalEdit => 'Edit goal';

  @override
  String get goalEditDeadline => 'Edit goal / deadline';

  @override
  String goalEvents(Object? p0) {
    return 'Goal events ($p0)';
  }

  @override
  String get goalNew => 'New goal';

  @override
  String get goalPlan => 'Goal resource plan';

  @override
  String goalSource(Object? p0, Object? p1) {
    return 'Goal $p0 · $p1';
  }

  @override
  String goalTitle(Object? p0) {
    return 'Goal: $p0';
  }

  @override
  String goalValue(Object? p0) {
    return 'Goal: $p0';
  }

  @override
  String get goalWording => 'Goal';

  @override
  String get goals => 'Goals';

  @override
  String gramsCompact(Object? p0) {
    return '$p0 g';
  }

  @override
  String get gramsPerDay => 'Grams per day';

  @override
  String gramsValue(Object? p0) {
    return '$p0 g';
  }

  @override
  String get graphEmpty =>
      'The graph is empty. It can be built from your processes and goals — the “process → goal” links come from what you have already set.';

  @override
  String get graphLegend =>
      'Green arrow — helps, red dashes — hinders, gray line — related; thickness — strength. Pinch to zoom.';

  @override
  String get healthAndroidOnly => 'Available on Android. Manual entry for now.';

  @override
  String get healthCaps => 'HEALTH';

  @override
  String get healthConnect => 'Connect Health Connect';

  @override
  String get healthConnected => 'Health Connect connected';

  @override
  String get healthDenied => 'Health Connect access was not granted';

  @override
  String get healthNoAccess => 'No access to Health Connect — connect it again';

  @override
  String get healthOnAndroid =>
      'Health Connect is available on Android — you can connect it later in Settings.';

  @override
  String get healthReadFailed => 'Could not read Health Connect data';

  @override
  String get healthRequestFailed =>
      'Could not open the permission request. Check that Health Connect is installed';

  @override
  String healthSyncedAt(Object? p0) {
    return 'Health Connect • synced $p0';
  }

  @override
  String get healthUnsupported =>
      'Health Connect is not available on this device';

  @override
  String get healthUpdated => 'Health Connect data updated';

  @override
  String get healthWaitingSync => 'Health Connect • waiting for sync';

  @override
  String get height => 'Height';

  @override
  String get heightCm => 'Height, cm';

  @override
  String get hideContent => 'Hide content';

  @override
  String get hideContentHint =>
      'In the recent apps list; on Android — on screenshots too';

  @override
  String get hindersPrefix => 'hinders: ';

  @override
  String hoursAgo(Object? p0) {
    return '$p0 h ago';
  }

  @override
  String hoursMinutes(Object? p0, Object? p1) {
    return '$p0 h$p1';
  }

  @override
  String get howOften => 'How often';

  @override
  String get howToAddressYou => 'What should we call you?';

  @override
  String get howToAddressYouTitle => 'What should we call you';

  @override
  String get howToStart => 'HOW TO START';

  @override
  String get howWasYesterday => 'How was yesterday?';

  @override
  String get icon => 'Icon';

  @override
  String get iconBeauty => 'Self-care';

  @override
  String get iconBooks => 'Books';

  @override
  String get iconCafe => 'Café';

  @override
  String get iconGifts => 'Gifts';

  @override
  String get iconKids => 'Kids';

  @override
  String get iconPets => 'Pets';

  @override
  String get iconPhone => 'Phone';

  @override
  String get iconSport => 'Sport';

  @override
  String get iconStudy => 'Study';

  @override
  String get iconTag => 'Tag';

  @override
  String get iconTravel => 'Travel';

  @override
  String get iconWork => 'Work';

  @override
  String get importBankStatement => 'Import bank statement (CSV)';

  @override
  String get importBankStatementHint =>
      'Statement transactions go to the log without duplicates; an import can be undone';

  @override
  String get importFailed => 'Import not done: check the columns and the name';

  @override
  String importLine(Object? p0, Object? p1) {
    return '$p0 · added $p1';
  }

  @override
  String importN(Object? p0) {
    return 'Import $p0';
  }

  @override
  String get importName => 'Import name';

  @override
  String get importNameHint => 'Bank, month';

  @override
  String inOutLine(Object? p0, Object? p1) {
    return 'incoming $p0 · outgoing $p1';
  }

  @override
  String get inProcessCaps => 'IN A PROCESS';

  @override
  String get inYourWords => 'In your own words';

  @override
  String get income => 'Income';

  @override
  String get incomeCaps => 'INCOME';

  @override
  String incomePerMonthCur(Object? p0) {
    return 'Monthly income, $p0';
  }

  @override
  String get incomeShort => 'income';

  @override
  String get incoming => 'Incoming';

  @override
  String investedAllTime(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n EVENTS',
      one: '1 EVENT',
    );
    return 'INVESTED OVER ALL TIME: $_temp0';
  }

  @override
  String investedLine(int n, Object? p0) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n EVENTS',
      one: '1 EVENT',
    );
    return 'INVESTED: $_temp0$p0';
  }

  @override
  String get journalEmpty => 'No entries yet.\nTap “+ Set” to start the log.';

  @override
  String get justNow => 'Just now';

  @override
  String kcalValue(Object? p0) {
    return '$p0 kcal';
  }

  @override
  String get keep => 'Keep';

  @override
  String get kg => 'kg';

  @override
  String kgValue(Object? p0) {
    return '$p0 kg';
  }

  @override
  String oneRmApprox(Object? p0) {
    return '≈ $p0 kg';
  }

  @override
  String get kindAction => 'Action';

  @override
  String get kindChange => 'Change';

  @override
  String get kindDecision => 'Decision';

  @override
  String get kindEventLabel => 'Event';

  @override
  String get kindMilestone => 'Milestone';

  @override
  String get kindObservation => 'Observation';

  @override
  String get kindReview => 'Review';

  @override
  String get kindTransactionLabel => 'Transaction';

  @override
  String labelDeleted(Object? p0) {
    return '$p0 (deleted)';
  }

  @override
  String get language => 'Language';

  @override
  String get languageHint =>
      'Already recorded texts (goal logs, edit history) stay in the language they were written in';

  @override
  String last7DaysEvents(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n EVENTS',
      one: '1 EVENT',
    );
    return 'LAST 7 DAYS · $_temp0';
  }

  @override
  String summariesNotCounted(Object? p0) {
    return 'Reviews and the app’s own milestones, not counted: $p0';
  }

  @override
  String last7Sets(int n, Object? p0) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sets',
      one: '1 set',
    );
    return 'Last 7 days: $_temp0 · $p0 kg';
  }

  @override
  String lastAccountNote(Object? p0) {
    return ' This is the last account: net worth will again be entered manually — $p0.';
  }

  @override
  String lastMonthOngoing(Object? p0) {
    return '$p0: the month is not over yet';
  }

  @override
  String get lastAccountUnknown =>
      ' This is the last account: net worth will no longer be specified.';

  @override
  String lastBackup(Object? p0) {
    return 'Last one — $p0';
  }

  @override
  String lastBackupLine(Object? p0, Object? p1, Object? p2) {
    return 'Last backup: $p0 $p1$p2';
  }

  @override
  String lastPaid(Object? p0) {
    return 'last paid $p0';
  }

  @override
  String lastSuffix(Object? p0) {
    return ' · last $p0';
  }

  @override
  String lastTime(Object? p0) {
    return 'Last time · $p0';
  }

  @override
  String lastWeekKg(Object? p0) {
    return 'last week: $p0 kg';
  }

  @override
  String get lastWeekNoSets => 'last week: no sets';

  @override
  String get leadsToGoalsCaps => 'LEADS TO GOALS';

  @override
  String leftValue(Object? p0) {
    return '$p0 left';
  }

  @override
  String get lifeSphere => 'Life area';

  @override
  String limitPerMonth(Object? p0) {
    return 'Limit per month, $p0';
  }

  @override
  String get limits => 'Limits';

  @override
  String limitsExceeded(Object? p0) {
    return 'Limits exceeded: $p0';
  }

  @override
  String get link => 'Link';

  @override
  String get linkConflictsOpt => 'From → hinders → to';

  @override
  String get linkDelete => 'Delete link';

  @override
  String get linkDeleteQ => 'Delete the link?';

  @override
  String get linkNoSharedEvents => 'no events linked to both';

  @override
  String get linkNodes => 'Link graph nodes';

  @override
  String get linkNodesShort => 'Link nodes';

  @override
  String get linkProcessServesGoal => 'the process is set for this goal';

  @override
  String get linkRelatedOpt => 'Related (no direction)';

  @override
  String linkSharedEvents(Object? p0) {
    return 'events linked to both: $p0';
  }

  @override
  String get linkStrength => 'Link strength';

  @override
  String get linkStrengthCaps => 'LINK STRENGTH';

  @override
  String get linkSupportsOpt => 'From → helps → to';

  @override
  String get linkToProcessOrGoalShort => 'Link to a process or goal';

  @override
  String get linkType => 'Link type';

  @override
  String get linkTypeCaps => 'LINK TYPE';

  @override
  String linksCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n links',
      one: '1 link',
    );
    return '$_temp0';
  }

  @override
  String get loadSampleData => 'Load sample data';

  @override
  String get loadSampleDataHint => 'Replaces all your records';

  @override
  String get loadSampleDataMsg =>
      'All your records will be deleted and replaced with examples: events, processes, tasks, daily check-ins, weight, workouts, transactions, accounts, goals and graph. Your name, daily goals and Health Connect connection stay. If you need your current data — export it first.';

  @override
  String get loadSampleDataQ => 'Load sample data?';

  @override
  String get lockAfter => 'Lock';

  @override
  String get lockAfter1m => 'After 1 minute';

  @override
  String get lockAfter30s => 'After 30 seconds';

  @override
  String get lockAfter5m => 'After 5 minutes';

  @override
  String get lockApp => 'Lock the app';

  @override
  String get lockAuthFailed => 'Could not confirm it is you. Try again.';

  @override
  String get lockConfirmDisable => 'Confirm to turn off the lock';

  @override
  String get lockConfirmEnable => 'Confirm to turn on the lock';

  @override
  String get lockConfirmExport => 'Confirm to export your data';

  @override
  String get lockConfirmProtection => 'Confirm to change data protection';

  @override
  String get lockDisabled => 'Lock turned off';

  @override
  String get lockEnabled => 'Lock turned on';

  @override
  String get lockImmediately => 'Immediately on leaving the app';

  @override
  String get lockNoScreenLock =>
      'No screen lock is set up on this device — app lock is turned off.';

  @override
  String get lockNow => 'Lock now';

  @override
  String get lockNowHint => 'Close the app until identity is confirmed';

  @override
  String get lockSetupFirst =>
      'First set up biometrics or a screen PIN/password on the device.';

  @override
  String get lockTooManyAttempts =>
      'Too many attempts. Wait or unlock the phone another way.';

  @override
  String get lockUnlockReason => 'Unlock Catenna';

  @override
  String get logActionsHint =>
      'In English, without personal data: times, events, ids and counts. Kept on the phone across restarts.';

  @override
  String get logClear => 'Clear the log';

  @override
  String get logCleared => 'Diagnostic log cleared';

  @override
  String logCpAdded(Object? p0) {
    return 'Checkpoint added: “$p0”';
  }

  @override
  String logCpDone(Object? p0) {
    return 'Checkpoint done: “$p0”';
  }

  @override
  String logCpRemoved(Object? p0) {
    return 'Checkpoint removed: “$p0”';
  }

  @override
  String logCpUndone(Object? p0) {
    return 'Checkpoint no longer done: “$p0”';
  }

  @override
  String get logGoalAchieved => 'Goal achieved';

  @override
  String logGoalCategory(Object? p0, Object? p1) {
    return 'Category: $p0 → $p1';
  }

  @override
  String get logGoalClosed => 'Goal closed';

  @override
  String logGoalClosedWhy(Object? p0) {
    return 'Goal closed: $p0';
  }

  @override
  String logGoalDeadline(Object? p0, Object? p1) {
    return 'Deadline: $p0 → $p1';
  }

  @override
  String logGoalPlan(Object? p0, Object? p1) {
    return 'Resource plan: $p0 → $p1';
  }

  @override
  String get logGoalReopened => 'Goal reopened';

  @override
  String get logGoalSet => 'Goal set';

  @override
  String get logGoalUndone =>
      'Goal no longer met (checkpoints changed or data was corrected)';

  @override
  String logGoalWording(Object? p0, Object? p1) {
    return 'Wording: “$p0” → “$p1”';
  }

  @override
  String get logSaveFile => 'Save as a file';

  @override
  String get logSet => 'Log a set';

  @override
  String get mainCurrency => 'Main currency';

  @override
  String get manualEntryAndroid =>
      'Manual entry (Health Connect is available on Android)';

  @override
  String get manualEntryConnect =>
      'Manual entry • Health Connect is not connected';

  @override
  String get manualShort => 'manual';

  @override
  String get manually => 'Manually';

  @override
  String get materialSubtitle => 'Net worth, income, finances';

  @override
  String mdChronicleTitle(Object? p0) {
    return '# Chronicle$p0';
  }

  @override
  String mdExported(Object? p0) {
    return 'Exported from Catenna on $p0. Recorded facts only; “no data” does not mean zero.';
  }

  @override
  String mdNetWorth(Object? p0) {
    return 'net worth $p0';
  }

  @override
  String get netWorthFixAction => 'Correct a past day';

  @override
  String get netWorthFixTitle => 'Net worth on a past day';

  @override
  String get netWorthFixHelp =>
      'Starts with the day of the highest net worth: goals rely on it. Only that day is corrected; the previous value stays in the Chronicle.';

  @override
  String netWorthFixed(Object? p0) {
    return ' (corrected, was $p0)';
  }

  @override
  String mdOpenProcesses(Object? p0) {
    return '---\nOngoing processes: $p0.';
  }

  @override
  String mdSleep(Object? p0) {
    return 'sleep $p0 min';
  }

  @override
  String mdSteps(Object? p0) {
    return 'steps $p0';
  }

  @override
  String measuredOn(Object? p0) {
    return 'Measured $p0';
  }

  @override
  String weightSince(Object? p0, Object? p1, Object? p2) {
    return 'since $p0: $p1$p2';
  }

  @override
  String weightRange(int n, Object? p0, Object? p1) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n measurements',
      one: '1 measurement',
    );
    return '$_temp0: $p0–$p1';
  }

  @override
  String get measurement => 'Measurement';

  @override
  String get measurementDelete => 'Delete measurement';

  @override
  String get measurementDeleted => 'Measurement deleted';

  @override
  String get medianByDay => 'median by day';

  @override
  String memOneRm(Object? p0, Object? p1, Object? p2) {
    return '1RM record, $p0: was $p1, now $p2';
  }

  @override
  String memProcessStarted(Object? p0) {
    return 'Process “$p0” started';
  }

  @override
  String memSteps(Object? p0) {
    return 'Steps that day: $p0';
  }

  @override
  String memWeight(Object? p0, Object? p1, Object? p2, Object? p3) {
    return 'Weight: $p0 ($p1) → $p2 ($p3)';
  }

  @override
  String get metricDayRating => 'Day rating (1–5)';

  @override
  String get metricEnergy => 'Energy in events (1–5)';

  @override
  String get metricKcal => 'Active kcal per day';

  @override
  String get metricProcessEvents => 'Process events';

  @override
  String get metricProtein => 'Protein per day';

  @override
  String get metricSleep => 'Sleep per night';

  @override
  String get metricSteps => 'Steps per day';

  @override
  String get metricUnavailable => 'metric unavailable';

  @override
  String get metricNoIncome =>
      'no full month with income in the transactions yet';

  @override
  String get metricNoNetWorth => 'net worth is not specified';

  @override
  String get metricWeight => 'Weight';

  @override
  String milestoneGoalAchieved(Object? p0) {
    return 'Goal achieved: $p0';
  }

  @override
  String get milestoneNew => 'New milestone';

  @override
  String get milestoneSaved => 'Milestone recorded';

  @override
  String get milestones => 'Milestones';

  @override
  String get milestonesEditHint => 'Edit and void them in the milestone log';

  @override
  String get milestonesEmpty =>
      'No milestones yet. A milestone is a result event: “ran 10 km”, “paid off the loan”. Achieved goals are recorded automatically.';

  @override
  String get mindSubtitle => 'Goals, milestones, links';

  @override
  String minutesSuffix(Object? p0) {
    return ' $p0 min';
  }

  @override
  String minutesValue(Object? p0) {
    return '$p0 min';
  }

  @override
  String get monday => 'Monday';

  @override
  String get money => 'Money';

  @override
  String moneyCur(Object? p0) {
    return 'Money, $p0';
  }

  @override
  String moneyLine(Object? p0) {
    return 'Money: $p0';
  }

  @override
  String get moneyOptional => 'Money (optional)';

  @override
  String get moneyOptionalBody =>
      'Starting figures for the “Material” tab. You can skip this and fill it in later — the amounts are never sent anywhere.';

  @override
  String get monthAgo => 'A month ago';

  @override
  String monthIncomeExpense(Object? p0, Object? p1, Object? p2) {
    return '$p0 — income $p1, expenses $p2';
  }

  @override
  String get monthly => 'monthly';

  @override
  String get monthlyLimit => 'Monthly limit';

  @override
  String get monthOngoing => 'the month is not over yet';

  @override
  String moreN(Object? p0) {
    return '$p0 more';
  }

  @override
  String get morePlan => ' — more than planned';

  @override
  String get multiDimNote =>
      'An event in several dimensions counts in each of them, so the totals by dimension exceed the overall total.';

  @override
  String get muscle => 'Muscle';

  @override
  String get muscleAbs => 'Abs & core';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleCalves => 'Calves';

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleDelts => 'Deltoids';

  @override
  String get muscleForearms => 'Forearms';

  @override
  String get muscleGlutes => 'Glutes';

  @override
  String get muscleGroup => 'Muscle group';

  @override
  String get muscleGroups => 'Muscle groups';

  @override
  String get muscleHamstrings => 'Hamstrings';

  @override
  String get muscleLats => 'Latissimus dorsi';

  @override
  String get muscleQuads => 'Quadriceps';

  @override
  String get muscleTraps => 'Trapezius';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscles => 'Muscles';

  @override
  String get name => 'Name';

  @override
  String get needFolderAndPassword => 'A folder and a password are needed';

  @override
  String get needWeight => 'A weight measurement is needed';

  @override
  String get netWorth => 'Net worth';

  @override
  String get netWorthByAccounts => 'Net worth · by accounts';

  @override
  String netWorthCur(Object? p0) {
    return 'Net worth, $p0';
  }

  @override
  String get netWorthUnknown => 'Net worth · not specified';

  @override
  String get netWorthManual => 'Net worth · entered manually';

  @override
  String get netWorthManualMoved =>
      'Net worth · entered manually, adjusted by transactions';

  @override
  String get netWorthManualHelp =>
      'If there are no accounts; with accounts it is the sum of their balances';

  @override
  String newRecord(Object? p0) {
    return 'New record! Estimated 1RM: $p0';
  }

  @override
  String newTxN(Object? p0) {
    return 'New transactions: $p0';
  }

  @override
  String get next => 'Next';

  @override
  String get nextMonth => 'Next month';

  @override
  String nextReminder(Object? p0, Object? p1, Object? p2) {
    return 'Next: $p0 $p1 — $p2';
  }

  @override
  String noBackupDays(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: 'No backup for $p0 days',
      one: 'No backup for 1 day',
    );
    return '$_temp0';
  }

  @override
  String get noBackupYet => 'No backup yet';

  @override
  String get noBackupsYet => 'No backups yet';

  @override
  String get noChangeDecisions => 'No decisions about changes were recorded.';

  @override
  String get noCheckpoints => 'No checkpoints — add one from the ⋮ menu';

  @override
  String get noData => 'no data';

  @override
  String get noDate => 'no date';

  @override
  String get noDateCap => 'No date';

  @override
  String get noDateCaps => 'NO DATE';

  @override
  String get noDeadline => 'no deadline';

  @override
  String get noEncryptionReadable => 'No encryption — readable by any app';

  @override
  String get noEventsInPeriodCaps => 'NO EVENTS IN THE PERIOD';

  @override
  String get noEventsThisWeek => 'No events recorded this week.';

  @override
  String get noEventsWeek => 'no events this week';

  @override
  String get noExpensesInPeriod => 'No expense transactions in the period';

  @override
  String get noFolderAccess => 'No access to the folder — choose it again';

  @override
  String get noGoal => 'No goal';

  @override
  String get noIncome => 'no income';

  @override
  String get noJustTracking => 'No, just tracking';

  @override
  String get noLinks => 'No links';

  @override
  String get noLinksCap => 'No links';

  @override
  String get noMeasurements => 'No measurements';

  @override
  String get noPayments14 => 'No payments in the next 14 days';

  @override
  String get noProcess => 'No process';

  @override
  String get noProcessEvents =>
      'The period\'s events are not assigned to any process.';

  @override
  String get noProcesses => 'No processes';

  @override
  String get noProcessesYet => 'No processes yet';

  @override
  String get noSets7 => 'No sets in the last 7 days';

  @override
  String get noSpendingThisMonth => 'No spending or limits this month';

  @override
  String get noTasks => 'No tasks';

  @override
  String get noTasksForToday => 'No tasks for today';

  @override
  String get noTasksToday => 'No tasks for today';

  @override
  String get noWorkoutsYetLower => 'no workouts yet';

  @override
  String get notSavedCheckFields => 'Not saved: check the fields.';

  @override
  String get noTransactions => 'no transactions';

  @override
  String get noTxThisMonth =>
      'No transactions this month.\nTap “+ Transaction” to add one.';

  @override
  String get nodeAdd => 'Add node';

  @override
  String get nodeAddManually => 'Add a node manually';

  @override
  String get nodeChest => 'Chest';

  @override
  String get nodeCreate => 'Create a graph node';

  @override
  String get nodeDelete => 'Delete node';

  @override
  String nodeDeleteMsg(Object? p0) {
    return '“$p0” and its links will disappear from the graph. Processes, goals and logs are not affected.';
  }

  @override
  String get nodeDeleteQ => 'Delete the node?';

  @override
  String get nodeEdit => 'Edit node';

  @override
  String get nodeName => 'Node name';

  @override
  String nodesAdded(Object? p0, Object? p1) {
    return 'Nodes added: $p0, “process → goal” links: $p1';
  }

  @override
  String get nodesAlreadyLinked =>
      'These nodes are already linked — select the link on the graph and change it';

  @override
  String get nodesStay => 'The nodes stay on the graph.';

  @override
  String get notCatennaBackup => 'This is not a Catenna backup file';

  @override
  String get notChosen => 'Not chosen';

  @override
  String get notLinked => 'Not linked';

  @override
  String get notSet => 'not set';

  @override
  String get notSpecified => 'not specified';

  @override
  String get notTextCsv =>
      'This is not a text CSV (for example, Excel). Save the statement in your bank as CSV';

  @override
  String get notTrainedYet => 'Not trained yet';

  @override
  String get note => 'Note';

  @override
  String get noteCaption => 'NOTE';

  @override
  String noteCategory(Object? p0) {
    return 'Category: $p0';
  }

  @override
  String noteMonthOnly(Object? p0) {
    return 'Date: only the month is known ($p0)';
  }

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get notificationsDenied => 'Notifications are not allowed';

  @override
  String ofCount(Object? p0, Object? p1) {
    return '$p0 of $p1';
  }

  @override
  String get onAppOpen => 'When the app is opened';

  @override
  String get operationInProgress => 'An operation is already in progress';

  @override
  String get optional => 'Optional';

  @override
  String get orPasteFromClipboard => 'Or paste the text from the clipboard';

  @override
  String get outOfNetWorth => 'outside net worth';

  @override
  String get outOfNetWorthSuffix => ' • outside net worth';

  @override
  String get outgoing => 'Outgoing';

  @override
  String get outsideProcesses => 'Outside processes';

  @override
  String overdueByDays(int p0) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: 'overdue by $p0 days',
      one: 'overdue by 1 day',
    );
    return '$_temp0';
  }

  @override
  String overdueByDaysDate(int p0, Object? p1) {
    String _temp0 = intl.Intl.pluralLogic(
      p0,
      locale: localeName,
      other: 'Overdue by $p0 days',
      one: 'Overdue by 1 day',
    );
    return '$_temp0 • $p1';
  }

  @override
  String get ownCategoriesEmpty =>
      'Not enough built-in categories? Add your own: “Education”, “Kids”, “Pets”.';

  @override
  String get paid => 'Mark as paid';

  @override
  String get paidShort => 'paid';

  @override
  String get password => 'Password';

  @override
  String get passwordNotSet => 'Not set — no backup is made without it';

  @override
  String get passwordRejected =>
      'Not accepted: at least 12 characters, not just digits, repeats or a common word';

  @override
  String get passwordRule => 'At least 12 characters; 4 random words are best';

  @override
  String get passwordSaved =>
      'Password saved. Write it down: without it the backup cannot be opened on a new phone';

  @override
  String get passwordSet => 'Set · stored in the phone\'s secure storage';

  @override
  String get pasteBackup => 'Paste the backup';

  @override
  String get pause => 'Pause';

  @override
  String get pauseLower => 'pause';

  @override
  String get perMonth => 'per month';

  @override
  String get perWeek => 'per week';

  @override
  String get period30 => '30 days';

  @override
  String get period7 => '7 days';

  @override
  String get period90 => '90 days';

  @override
  String get periodYear => 'Year';

  @override
  String get permissionStays => 'The system permission stays';

  @override
  String get personName => 'Name';

  @override
  String get phraseCompleted => 'completed:';

  @override
  String get phrasePaused => 'paused:';

  @override
  String get phraseResumed => 'resumed';

  @override
  String get phraseStopped => 'stopped:';

  @override
  String get plainBackupCopied =>
      'Backup copied to the clipboard (unencrypted)';

  @override
  String get plainOrEncrypted => 'Plain or encrypted';

  @override
  String get planAndNetWorth => 'Plan and net worth';

  @override
  String get planHint =>
      'Plan: a guideline; the actual figure comes from the transaction log';

  @override
  String get planNotSet => 'not set';

  @override
  String planRow(Object? p0, Object? p1, Object? p2, Object? p3) {
    return '$p0: $p1 of $p2 planned$p3';
  }

  @override
  String planValue(Object? p0) {
    return 'plan $p0';
  }

  @override
  String get pointDelete => 'Delete point';

  @override
  String get pointDeleted => 'Point deleted';

  @override
  String get position => 'Position';

  @override
  String postponedN(Object? p0) {
    return 'postponed: $p0';
  }

  @override
  String get prevMonth => 'Previous month';

  @override
  String get previewCaps => 'PREVIEW';

  @override
  String get previousImportsCaps => 'PREVIOUS IMPORTS';

  @override
  String previousPeriod(Object? p0, Object? p1) {
    return 'Previous $p0: $p1';
  }

  @override
  String get previousVersionStays =>
      'The previous version stays in the history.';

  @override
  String get process => 'Process';

  @override
  String get processDeleteForeverQ => 'Delete the process forever?';

  @override
  String processDeleteMsg(Object? p0) {
    return 'The process “$p0” and its status log will be deleted. Events stay in the log (marked “process deleted”). To simply close the process, choose the status “Completed” or “Stopped”.';
  }

  @override
  String get processDeleted => 'process deleted';

  @override
  String get processDescHint => 'Why this process and what counts as a result';

  @override
  String get processIntro =>
      'A long-term direction of effort: “Learning Java”, “Bulking”, “Renovation”. What has gone into it is counted from events.';

  @override
  String get processNew => 'New process';

  @override
  String get processNotSaved => 'Process not saved: check the data';

  @override
  String processSinceLine(Object? p0, Object? p1, Object? p2) {
    return '$p0 · events: $p1$p2';
  }

  @override
  String processTitle(Object? p0) {
    return 'Process: $p0';
  }

  @override
  String get processes => 'Processes';

  @override
  String get processesEmpty =>
      'No processes yet. A process is a long-term direction: learning a language, a training cycle, saving for a goal. Record the process\'s events — and you will see how much has gone into it.';

  @override
  String processesList(Object? p0) {
    return 'Processes: $p0';
  }

  @override
  String get profileCaps => 'PROFILE';

  @override
  String get protein => 'Protein';

  @override
  String get proteinG => 'Protein, g';

  @override
  String get proteinGParen => 'Protein (g)';

  @override
  String get proteinGoalTitle => 'Daily protein goal';

  @override
  String proteinGrams(Object? p0) {
    return 'protein $p0 g';
  }

  @override
  String get proteinPerDay => 'Protein per day, g';

  @override
  String get proteinToday => 'Protein today';

  @override
  String get quietDays => 'Days without entries';

  @override
  String ratingDays(Object? p0, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0 at $p0';
  }

  @override
  String ratingOf(Object? p0, Object? p1) {
    return 'Rating $p0 of $p1';
  }

  @override
  String ratingsLine(Object? p0) {
    return 'Ratings: $p0';
  }

  @override
  String ratingsOfEvents(Object? p0, Object? p1) {
    return 'rated: $p0 of $p1';
  }

  @override
  String get record => 'Record';

  @override
  String get recordAction => 'Record';

  @override
  String recordWithNote(Object? p0, Object? p1) {
    return 'Record: $p0$p1\nEstimated by a formula from weight and reps; it is more accurate up to 10 reps. Sets of all exercises for this muscle are counted together.';
  }

  @override
  String recordedOn(Object? p0) {
    return 'recorded $p0';
  }

  @override
  String recordedHoursOf(Object? p0, Object? p1) {
    return 'Recorded $p0 of the $p1 h since the start of the period. The rest is not recorded — that is not “lost” time, just not written down.';
  }

  @override
  String get recovered => 'Recovered';

  @override
  String recoveredGroups(Object? p0, Object? p1) {
    return '$p0 of $p1 trained groups · estimate';
  }

  @override
  String get recoveredLower => 'recovered';

  @override
  String get recoveryTooltip =>
      'An estimate from the typical recovery time of a muscle group since its last workout. Load is not taken into account: after heavy volume recovery takes longer';

  @override
  String get recurringDelete => 'Delete rule (created transactions stay)';

  @override
  String get recurringEmpty =>
      'No rules. Create one (rent, a subscription, salary) — the transaction will appear by itself every month.';

  @override
  String get recurringHelp =>
      'Tap a rule to edit it. Changes apply to future transactions — the ones already created do not change.';

  @override
  String recurringLine(Object? p0, Object? p1, Object? p2, Object? p3) {
    return 'monthly on day $p0 • $p1$p2$p3';
  }

  @override
  String get recurringMark => '↻ recurring';

  @override
  String get recurringTitle => 'Recurring transactions';

  @override
  String get recurringTx => 'Recurring transaction';

  @override
  String get redoOnboarding => 'Go through the introduction again';

  @override
  String get redoOnboardingHint => 'Name, goals, money — no data is deleted';

  @override
  String get rejAmount => 'amount not recognized';

  @override
  String rejCurrency(Object? p0, Object? p1) {
    return 'currency is $p0, the app uses $p1';
  }

  @override
  String rejDate(Object? p0) {
    return 'date not recognized: “$p0”';
  }

  @override
  String rejDeclined(Object? p0) {
    return 'not completed by the bank (“$p0”)';
  }

  @override
  String rejDirection(Object? p0) {
    return 'money in or out is unclear: “$p0”';
  }

  @override
  String get rejFuture => 'date in the future';

  @override
  String get rejZero => 'zero amount';

  @override
  String rejectedN(Object? p0) {
    return 'skipped $p0';
  }

  @override
  String remBillOverdue(Object? p0) {
    return 'Payment is overdue$p0';
  }

  @override
  String remBillToday(Object? p0) {
    return 'Payment due today$p0';
  }

  @override
  String remBillTomorrow(Object? p0) {
    return 'Payment due tomorrow$p0';
  }

  @override
  String remBillsDueTodayN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bills are due today',
      one: 'A bill is due today',
    );
    return '$_temp0';
  }

  @override
  String remBillsDueTomorrowN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bills are due tomorrow',
      one: 'A bill is due tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get remBillsNeutralBody => 'Details are in the app';

  @override
  String remBillsOverdueN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bills are overdue',
      one: 'A bill is overdue',
    );
    return '$_temp0';
  }

  @override
  String get remBillsWhen => 'the day before and on the due date';

  @override
  String get remCheckinBody =>
      'Rate the day in one tap; tags and a note are optional';

  @override
  String get remCheckinTitle => 'How was your day?';

  @override
  String get remCheckinWhen => 'in the evening, if the day is not checked in';

  @override
  String get remReviewBody =>
      'Facts for 7 days and three questions — a couple of minutes';

  @override
  String get remReviewWhen => 'when it is time';

  @override
  String get remember => 'Remember';

  @override
  String get remindersCaps => 'REMINDERS';

  @override
  String get remindersIntro =>
      'Invitations, not judgments: we will not remind you of what is already done. Everything runs on the phone, without the network.';

  @override
  String get reopen => 'Reopen';

  @override
  String get repeat => 'Repeat';

  @override
  String get repeatDone => 'The same event was recorded for today';

  @override
  String get repeatFailed => 'Could not repeat the event';

  @override
  String get repeatPassword => 'Repeat the password';

  @override
  String get repeatToday => 'Repeat today';

  @override
  String get replace => 'Replace';

  @override
  String get reps => 'Reps';

  @override
  String get reset => 'Reset';

  @override
  String get resetAllData => 'Reset all data';

  @override
  String get resetFailed => 'Could not reset the storage';

  @override
  String get resetStorage => 'Reset storage';

  @override
  String get resetStorageField =>
      'The storage cannot be opened. The database and the key will be deleted; data can only be restored from a backup. Type RESET';

  @override
  String get resetStorageHint =>
      'If the key is lost or the database is damaged: delete the database and start over';

  @override
  String get resetUnavailable => 'Storage reset is not available';

  @override
  String get resetWord => 'RESET';

  @override
  String get resetZoom => 'Reset zoom';

  @override
  String get resettingStorage => 'Resetting storage…';

  @override
  String get resourcePlan => 'Resource plan';

  @override
  String get resources => 'Resources';

  @override
  String get resources7None => '7 days · no events';

  @override
  String resources7Time(Object? p0, Object? p1) {
    return '7 days · time specified in $p0 of $p1';
  }

  @override
  String get resourcesEmptyBody =>
      'Resources are counted from events: record time, money and energy in them — and you will see here where they go.';

  @override
  String get resourcesOptionalCaps => 'RESOURCES (OPTIONAL)';

  @override
  String get restore => 'Restore';

  @override
  String get restoreFromFile => 'Restore from a file';

  @override
  String get restoreFromFileHint =>
      'A Catenna backup (including an automatic one); replaces all data';

  @override
  String restoreFromQ(Object? p0) {
    return 'Restore from “$p0”?';
  }

  @override
  String get restoreReplaces =>
      'The current data will be replaced with the data from the backup.';

  @override
  String get resume => 'Resume';

  @override
  String reviewEventTitle(Object? p0, Object? p1, Object? p2, Object? p3) {
    return 'Weekly review $p1/$p0–$p3/$p2';
  }

  @override
  String get reviewNothingToSave =>
      'Nothing to save: answer at least one question or make a decision about a process';

  @override
  String get reviewQ1 => 'What went well?';

  @override
  String get reviewQ2 => 'What got in the way?';

  @override
  String get reviewQ3 => 'What will I change next week?';

  @override
  String get reviewSaved => 'Review saved — it is in the chronicle';

  @override
  String rhythmCaps(Object? p0) {
    return 'RHYTHM: $p0';
  }

  @override
  String get rhythmHelp =>
      'A “time” is a day with a process event. A miss does not reset the past: each week counts on its own.';

  @override
  String rhythmNow(Object? p0, Object? p1, Object? p2) {
    return '$p0 $p1 of $p2';
  }

  @override
  String get partialPeriod => 'partial period';

  @override
  String get rhythmOptionalCaps => 'RHYTHM (OPTIONAL)';

  @override
  String rowReason(Object? p0, Object? p1) {
    return 'row $p0: $p1';
  }

  @override
  String rowsNotRecognized(Object? p0) {
    return 'Rows skipped: $p0';
  }

  @override
  String get ruleDelete => 'Delete rule';

  @override
  String get ruleEdit => 'Edit rule';

  @override
  String ruleFor(Object? p0) {
    return 'Rule for “$p0”';
  }

  @override
  String get ruleNotSaved => 'Rule not saved';

  @override
  String get ruleTitle => 'Statement rule';

  @override
  String rulesApplied(Object? p0) {
    return 'Transactions changed: $p0';
  }

  @override
  String rulesApplyMsg(Object? p0) {
    return 'The category will change for statement transactions that are now in “Other”: $p0. Transactions where you chose the category yourself do not change.';
  }

  @override
  String get rulesApplyQ => 'Apply the rules?';

  @override
  String rulesApplyToLoaded(Object? p0) {
    return 'Apply to loaded: $p0';
  }

  @override
  String get rulesHelp =>
      'When a statement is imported, the description is checked against the rules in order: the first match sets the category. If none matches, the transaction goes to the default category.';

  @override
  String rulesWillSort(Object? p0, Object? p1) {
    return 'Your rules will sort $p0 of $p1; the rest — into the categories chosen above.';
  }

  @override
  String salaryChart(Object? p0) {
    return 'Salary chart: $p0';
  }

  @override
  String get salaryPointEdit => 'Edit salary chart point';

  @override
  String get salaryPointNew => 'New point on the salary chart';

  @override
  String get sampleData => 'Sample data';

  @override
  String get sampleDataBody =>
      'We will fill the log, goals, graph and transactions with examples — handy for a look around. Later they can only be removed by resetting all data in Settings, together with your own entries.';

  @override
  String get sampleDataLoaded => 'Sample data loaded';

  @override
  String get saturday => 'Saturday';

  @override
  String get save => 'Save';

  @override
  String get saveConclusion => 'Save conclusion';

  @override
  String get saveFailing =>
      'Changes are not saved yet: writing to storage failed. Retrying automatically — check free space on the phone.';

  @override
  String get saveReview => 'Save review';

  @override
  String get saveVersion => 'Save version';

  @override
  String savingsPercent(Object? p0) {
    return 'savings $p0%';
  }

  @override
  String savingsRateLine(Object? p0, Object? p1) {
    return 'Savings rate $p0: $p1%';
  }

  @override
  String scheduledFor(Object? p0) {
    return 'scheduled for $p0';
  }

  @override
  String get search => 'Search';

  @override
  String get searchHelp =>
      'Searches words in events and their notes, transactions, day check-ins and tags, processes, goals and bills. Several words — all must appear. A number also searches amounts.';

  @override
  String get searchRecords => 'Search records';

  @override
  String get secBills => 'Bills to pay';

  @override
  String get secBillsHint => 'Material and Today: upcoming payments';

  @override
  String get secCheckinHint =>
      'Today: the evening question “How was your day?”';

  @override
  String get secExperiments => 'Experiments';

  @override
  String get secExperimentsHint => 'Mind and Today';

  @override
  String get secGraph => 'Link graph';

  @override
  String get secOnThisDay => '“On this day”';

  @override
  String get secOnThisDayHint => 'Today: what happened a year or a month ago';

  @override
  String get secReviewHint => 'Today: a reminder every 7 days';

  @override
  String get secSalary => 'Salary growth';

  @override
  String get secSalaryHint => 'Material: salary chart and points';

  @override
  String get secSteps => 'Steps & activity';

  @override
  String get secStepsHint => 'Today: steps tile';

  @override
  String get secTasks => 'Tasks';

  @override
  String get secTasksHint => 'Today: tasks for the day';

  @override
  String get secWeight => 'Weight & BMI';

  @override
  String get secWeightHint => 'Body: weight, BMI, weight goal';

  @override
  String get secWorkouts => 'Workouts';

  @override
  String get secWorkoutsHint => 'Body: muscle map, set log; Today: recovery';

  @override
  String secondsShort(Object? p0) {
    return '$p0 s';
  }

  @override
  String get sectionsCaps => 'SECTIONS';

  @override
  String get sectionsHelp =>
      'Hide what you do not use. Data is not deleted: it stays in the Chronicle, the export and the backup.';

  @override
  String get securityCaps => 'SECURITY';

  @override
  String get separateSource =>
      'A separate source: money in events and finance transactions are not added together.';

  @override
  String get servesGoalsCaps => 'SERVES GOALS';

  @override
  String get setDelete => 'Delete set';

  @override
  String get setDeleted => 'Set deleted';

  @override
  String setFor(Object? p0) {
    return 'Set: $p0';
  }

  @override
  String get setHistoryCaps => 'SET HISTORY';

  @override
  String setLabel(Object? p0, Object? p1) {
    return '$p0 kg × $p1';
  }

  @override
  String setLogged(Object? p0) {
    return 'Set logged • 1RM $p0';
  }

  @override
  String setRow(Object? p0, Object? p1, Object? p2, Object? p3) {
    return '$p0 kg × $p1  •  volume $p2  •  1RM $p3';
  }

  @override
  String get setWord => 'Set';

  @override
  String get sets7 => 'SETS, 7 DAYS';

  @override
  String get setsFull => 'The set log is full — new sets are not accepted';

  @override
  String setsKgLine(int n, Object? p0) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sets',
      one: '1 set',
    );
    return '$_temp0 • $p0 kg';
  }

  @override
  String setsNotInChronicle(int n, Object? p0) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sets',
      one: '1 set',
    );
    return '$_temp0 · $p0 kg — not in the chronicle yet';
  }

  @override
  String get settings => 'Settings';

  @override
  String get setupBiometricsFirst =>
      'First set up biometrics or a PIN on the device';

  @override
  String showMore(Object? p0) {
    return 'Show more ($p0)';
  }

  @override
  String sinceDate(Object? p0) {
    return 'since $p0';
  }

  @override
  String sixMonthChart(Object? p0) {
    return 'Income and expenses over 6 months: $p0';
  }

  @override
  String get sixMonthTrend => '6-MONTH TREND';

  @override
  String get skip => 'Skip';

  @override
  String sleepLastNight(Object? p0) {
    return 'Sleep last night: $p0 · Health Connect';
  }

  @override
  String sleepValue(Object? p0) {
    return 'sleep $p0';
  }

  @override
  String snapshotOn(Object? p0) {
    return 'snapshot $p0';
  }

  @override
  String sourceLine(Object? p0) {
    return 'Source: $p0';
  }

  @override
  String get sourceAuto => 'the app, from your records';

  @override
  String specifiedIn(Object? p0) {
    return ' (specified in $p0)';
  }

  @override
  String specifiedInParen(Object? p0, Object? p1, Object? p2) {
    return '$p0 (specified in $p1 of $p2)';
  }

  @override
  String get spending => 'Spending';

  @override
  String get spendingByCategory => 'SPENDING BY CATEGORY';

  @override
  String get sphereGym => 'Body · workouts';

  @override
  String get sphereHealth => 'Body · health, rest';

  @override
  String get sphereMind => 'Mind · meaning, goals';

  @override
  String get sphereWealth => 'Material · money, net worth';

  @override
  String get start => 'Start';

  @override
  String get startCaps => 'START';

  @override
  String get startFromScratch => 'Start from a clean slate';

  @override
  String startOn(Object? p0) {
    return 'Start $p0';
  }

  @override
  String get startProcessHint =>
      'Start a process: studying, a training cycle, saving up';

  @override
  String startsOn(Object? p0) {
    return 'starts $p0';
  }

  @override
  String get statementExample =>
      'Date; Amount; Description\n11/18/2026; -450.00; Coffee shop';

  @override
  String get statementImport => 'Statement import';

  @override
  String get statementImportCsv => 'Import statement (CSV)';

  @override
  String get statementImportIntro =>
      'Export a statement from your bank as CSV and choose the file. Transactions loaded earlier will not repeat. The file is read only on the phone.';

  @override
  String statementName(Object? p0) {
    return 'Statement $p0';
  }

  @override
  String get statusActive => 'Ongoing';

  @override
  String get statusCompleted => 'Completed';

  @override
  String statusLine(Object? p0) {
    return 'Status: $p0';
  }

  @override
  String get statusLogCaps => 'STATUS LOG';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusStopped => 'Stopped';

  @override
  String get steps => 'Steps';

  @override
  String get stepsGoalTitle => 'Daily steps goal';

  @override
  String get stepsPerDay => 'Steps per day';

  @override
  String get stepsWeekCaps => 'STEPS THIS WEEK';

  @override
  String get todayOngoing => 'today is not over yet';

  @override
  String get weekOngoing => 'the last week is not over yet';

  @override
  String stepsWeekChart(Object? p0) {
    return 'Steps this week: $p0';
  }

  @override
  String get stop => 'Stop';

  @override
  String get storageCheckFailed =>
      'The database check after encryption did not finish — changes are not saved. Restart the app; if that does not help, reset the storage and restore your data from a backup (Settings).';

  @override
  String get storageRecreated => 'Storage created anew';

  @override
  String get storageTooNew =>
      'The data was saved by a newer version of the app — please update it. Changes are not saved.';

  @override
  String get storageUnavailable =>
      'Storage is unavailable — changes are not saved so that no data is overwritten. Restart the app.';

  @override
  String get storageUnavailableCaps => 'STORAGE UNAVAILABLE';

  @override
  String get storageUnavailableShort =>
      'Storage is unavailable — changes are not saved.';

  @override
  String get strengthMedium => 'Medium';

  @override
  String get strengthStrong => 'Strong';

  @override
  String get strengthWeak => 'Weak';

  @override
  String get sunday => 'Sunday';

  @override
  String get sync => 'Sync';

  @override
  String get syncFailed => 'Could not sync';

  @override
  String get syncInProgress => 'Sync is already in progress';

  @override
  String get syncShort => 'Sync';

  @override
  String get tabToday => 'Today';

  @override
  String get tagAdd => 'Add tag';

  @override
  String get tagNew => 'New tag';

  @override
  String get tagsAndNote => 'Tags and note';

  @override
  String get tagsCaption => 'TAGS';

  @override
  String get tagsHelp =>
      'What happened that day: “coffee after lunch”, “a walk”, “slept badly”';

  @override
  String tagsLine(Object? p0) {
    return 'Tags: $p0';
  }

  @override
  String get tapAgainToClear => 'tap again to clear the goal';

  @override
  String get tapToRecord => 'Tap to record';

  @override
  String get task => 'Task';

  @override
  String get taskCancel => 'Cancel task';

  @override
  String taskCancelMsg(Object? p0) {
    return '“$p0” will leave the lists. The task and its history are kept.';
  }

  @override
  String get taskCancelQ => 'Cancel the task?';

  @override
  String get taskCancelledShort => 'canceled';

  @override
  String get taskDoneRecorded => 'Done — the event is recorded in the log';

  @override
  String get taskDoneShort => 'done';

  @override
  String get taskMarkFailed => 'Could not mark the task';

  @override
  String get taskNew => 'New task';

  @override
  String get taskNotSaved => 'Task not saved: check the data';

  @override
  String tasksCount(Object? p0) {
    return 'Tasks · $p0';
  }

  @override
  String get tasksIntro =>
      'A task is an intention. “Done” records an event in the log: time, processes and goals are counted from it.';

  @override
  String tasksToday(Object? p0) {
    return 'Tasks for today · $p0';
  }

  @override
  String get thisMonth => 'this month';

  @override
  String get thisMonthShort => 'this';

  @override
  String get thisWeek => 'this week';

  @override
  String get thisWeekShort => 'this';

  @override
  String get thursday => 'Thursday';

  @override
  String get time => 'Time';

  @override
  String get timeHours => 'Time, hours';

  @override
  String timeLine(Object? p0) {
    return 'Time: $p0';
  }

  @override
  String get timeMin => 'Time, min';

  @override
  String timeWithSpec(Object? p0, Object? p1) {
    return 'time $p0$p1';
  }

  @override
  String timesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String get to => 'To';

  @override
  String get toEvents => 'To events';

  @override
  String get todayCaps => 'TODAY';

  @override
  String get tomorrowCap => 'Tomorrow';

  @override
  String tooBigForClipboard(Object? p0) {
    return '$p0 does not fit in the clipboard, and saving to a file is not available here';
  }

  @override
  String tooFewDays(Object? p0) {
    return 'Fewer than $p0 days with data in the period — too early to compare such numbers.';
  }

  @override
  String get tooManyAttemptsShort => 'Too many attempts. Wait and try again';

  @override
  String totalN(Object? p0) {
    return 'total: $p0';
  }

  @override
  String totalValue(Object? p0) {
    return 'total $p0';
  }

  @override
  String touches(Object? p0) {
    return 'Touches: $p0';
  }

  @override
  String get transactionsCaps => 'TRANSACTIONS';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get turnOff => 'Turn off';

  @override
  String get txAccounting => 'Transaction log';

  @override
  String get txAccountingHint =>
      'Income and expenses by category, monthly trend';

  @override
  String get txAdded => 'Transaction added';

  @override
  String txAddedN(Object? p0) {
    return 'Transactions added: $p0';
  }

  @override
  String get txChanged => 'Transaction changed';

  @override
  String get txDeleted => 'Transaction deleted';

  @override
  String get txEdit => 'Edit transaction';

  @override
  String get txJournalFull =>
      'The transaction log is full — new transactions are not accepted';

  @override
  String get txMarkedAsEvent =>
      'Transaction recorded as an event — it is in the event log';

  @override
  String get txNew => 'New transaction';

  @override
  String txRemovedN(Object? p0) {
    return 'Transactions removed: $p0';
  }

  @override
  String get type => 'Type';

  @override
  String get typeResetToConfirm => 'Type RESET to confirm';

  @override
  String get unarchive => 'Restore from archive';

  @override
  String get undo => 'Undo';

  @override
  String get undoImport => 'Undo import';

  @override
  String undoImportMsg(Object? p0, Object? p1) {
    return 'The transactions of the import “$p0” ($p1) will be removed from the log. The record of the import itself stays.';
  }

  @override
  String get undoImportQ => 'Undo the import?';

  @override
  String undoneOn(Object? p0) {
    return 'undone $p0';
  }

  @override
  String get unlock => 'Unlock';

  @override
  String get update => 'Update';

  @override
  String get usualMinutes => 'Typical duration, min';

  @override
  String get usualMinutesHelp =>
      'Optional. It is filled into the event entry — the time can be changed. Only what is recorded counts.';

  @override
  String valuesByDay(Object? p0) {
    return 'Values by day. $p0';
  }

  @override
  String get version => 'Version';

  @override
  String versionBuild(Object? p0, Object? p1) {
    return '$p0 (build $p1)';
  }

  @override
  String versionLine(Object? p0, Object? p1, Object? p2) {
    return 'event: $p0 · recorded: $p1$p2';
  }

  @override
  String get aboutRecord => 'About this record';

  @override
  String get versionNotSaved => 'Could not save the new version';

  @override
  String get versionSaved => 'New version saved';

  @override
  String versionsSuffix(Object? p0) {
    return ' · versions: $p0';
  }

  @override
  String get voidAction => 'Void';

  @override
  String get voidedShort => 'voided';

  @override
  String voidedSuffix(Object? p0) {
    return ' · voided $p0';
  }

  @override
  String get volume7 => 'VOLUME, 7 DAYS';

  @override
  String get volumeCaps => 'TRAINING VOLUME (weight × reps, kg)';

  @override
  String volumeChart(Object? p0, Object? p1) {
    return 'Training volume by $p0, kg: $p1';
  }

  @override
  String get volumeSplit7 => 'VOLUME SPLIT OVER 7 DAYS';

  @override
  String wasAmount(Object? p0, Object? p1) {
    return 'amount $p0$p1';
  }

  @override
  String wasCategory(Object? p0) {
    return 'category “$p0”';
  }

  @override
  String wasDate(Object? p0) {
    return 'date $p0';
  }

  @override
  String get wasInNetWorth => 'in net worth';

  @override
  String get wasNoNote => 'no note';

  @override
  String wasNote(Object? p0) {
    return 'note “$p0”';
  }

  @override
  String get wasOutOfNetWorth => 'outside net worth';

  @override
  String wasPrefix(Object? p0) {
    return 'Was: $p0';
  }

  @override
  String get wednesday => 'Wednesday';

  @override
  String weekBefore(Object? p0) {
    return 'The week before: $p0';
  }

  @override
  String get weekReview => 'Weekly review';

  @override
  String get weekly => 'weekly';

  @override
  String get weeks8Short => '8 wk';

  @override
  String weightChart(Object? p0) {
    return 'Weight, recent measurements, kg: $p0';
  }

  @override
  String get weightGoal => 'Weight goal';

  @override
  String get weightKg => 'Weight, kg';

  @override
  String get weightMeasurement => 'Weight measurement';

  @override
  String get weightMeasurements => 'Weight measurements';

  @override
  String get welcome => 'Welcome to Catenna';

  @override
  String get welcomeBody =>
      'One place for your body, money, goals and the links between them. All data is stored on your device. The introduction takes a minute — everything can be changed later in Settings.';

  @override
  String get whatHappened => 'What happened?';

  @override
  String get whatToDo => 'What to do';

  @override
  String get whatToTrack => 'WHAT TO TRACK';

  @override
  String get when => 'When';

  @override
  String get whenCaps => 'WHEN';

  @override
  String get why => 'Why';

  @override
  String get whyCloseHelp => 'Optional: achieved, no longer relevant, dropped…';

  @override
  String withoutLinks(Object? p0) {
    return 'without links: $p0';
  }

  @override
  String workoutEventNote(Object? p0, Object? p1) {
    return 'Sets: $p0 · volume $p1 kg (from the workout log)';
  }

  @override
  String workoutEventTitle(Object? p0) {
    return 'Workout: $p0';
  }

  @override
  String get workoutLog => 'Workout log';

  @override
  String get workoutLogHint => 'Set history, progression and volume';

  @override
  String get workoutRecorded => 'Workout recorded as an event';

  @override
  String workoutRecovery(Object? p0, Object? p1) {
    return 'Workout $p0 · $p1 (estimate)';
  }

  @override
  String get workoutToday => 'Today\'s workout';

  @override
  String get writeBackupToFolder => 'Write a backup to the folder';

  @override
  String get yearAgo => 'A year ago';

  @override
  String get yearPeriod => 'Year / period';

  @override
  String get yes => 'Yes';

  @override
  String get yesterday => 'Yesterday';

  @override
  String youDecided(Object? p0) {
    return 'You decided: $p0';
  }

  @override
  String get yourConclusion => 'YOUR CONCLUSION';

  @override
  String get fillIn => 'Fill in this field';

  @override
  String numberNeeded(Object? p0) {
    return 'Enter a number, for example $p0';
  }

  @override
  String rangeAllowed(Object? p0, Object? p1) {
    return 'Allowed: from $p0 to $p1';
  }

  @override
  String get discardQ => 'Close without saving?';

  @override
  String get discardMsg => 'What you entered will be lost.';

  @override
  String logCpRestored(Object? p0) {
    return 'Checkpoint restored: “$p0”';
  }

  @override
  String textTooShort(Object? p0) {
    return 'At least $p0 characters';
  }

  @override
  String textTooLong(Object? p0, Object? p1) {
    return 'At most $p0 characters, now $p1';
  }

  @override
  String get billNotPaid => 'Not marked: this due date is already paid';

  @override
  String get date => 'Date';

  @override
  String get rule => 'Rule';

  @override
  String get recurringDeleted =>
      'Rule deleted; the transactions it created stay';

  @override
  String get txToEvent => 'Record as an event';

  @override
  String get netWorthNotRecorded => 'Net worth was not recorded on that day';

  @override
  String salaryCur(Object? p0) {
    return 'Salary, $p0';
  }

  @override
  String get salaryEmpty =>
      'No points yet. Add a year and a salary, and the chart will appear here.';

  @override
  String get ruleDeleted => 'Rule deleted';

  @override
  String get ruleText => 'Text in the description';

  @override
  String get ruleTextHelp =>
      'Transactions whose description contains it get this category. For example, “Starbucks”';

  @override
  String get caloriesActive => 'active';

  @override
  String get weightGoalHelp =>
      'A note to yourself: it does not affect any calculations';

  @override
  String get linkNeedsTwoNodes => 'A link needs at least two nodes';

  @override
  String get linkSameNode => 'Choose two different nodes';

  @override
  String get passwordsDiffer => 'The passwords do not match';

  @override
  String get notCatennaBackupText =>
      'This is not a Catenna backup: paste the whole text';

  @override
  String get restoreFromClipboardQ => 'Restore from the pasted backup?';

  @override
  String get confirmation => 'Confirmation';

  @override
  String get resetAdvice =>
      'Save a backup first: without it, erased data cannot be recovered.';

  @override
  String get targetKg => 'Target, kg';

  @override
  String targetCur(Object? p0) {
    return 'Target, $p0';
  }

  @override
  String get deadline => 'Deadline';

  @override
  String get checkpointDeleted => 'Checkpoint deleted';

  @override
  String get chooseDimension => 'Choose at least one dimension';

  @override
  String get chooseProcess => 'Choose a process';

  @override
  String get milestone => 'Milestone';

  @override
  String get approxOptional => 'Approximate, optional';

  @override
  String get graphNothingToBuild =>
      'No processes or goals yet. Add them, or create a node manually.';

  @override
  String get recordNew => 'Record';

  @override
  String tasksNoDate(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more with no date',
      one: '1 more with no date',
    );
    return '$_temp0';
  }

  @override
  String tagsLimit(Object? p0) {
    return 'No more than $p0 tags per day';
  }

  @override
  String get checkinNothing => 'Nothing to save: add a rating, a tag or a note';

  @override
  String get duration => 'Duration';

  @override
  String get experimentEnded => 'Experiment ended';

  @override
  String get ownCategoriesTitle => 'Your categories';

  @override
  String get rulesTitle => 'Statement rules';

  @override
  String get salaryPoint => 'Point';

  @override
  String get openExport => 'Readable export';

  @override
  String get openExportHint =>
      'Chronicle, events, transactions and more — for Excel or a text editor; this is not a backup';

  @override
  String get goalsEmpty =>
      'No goals yet. A goal is a result your events and processes lead to.';

  @override
  String nodesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nodes',
      one: '1 node',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get arrangedInCircle => 'Nodes arranged in a circle';
}
