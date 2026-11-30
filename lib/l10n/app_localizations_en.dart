// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get afterWeeklyReview => 'after the weekly review';

  @override
  String get appTitle => 'Catenna';

  @override
  String approxDays(Object p0) {
    return '≈ $p0 d';
  }

  @override
  String approxHours(Object p0) {
    return '≈ $p0 h';
  }

  @override
  String get attFocused => 'Focused';

  @override
  String get attScattered => 'In snatches';

  @override
  String backupNoFolderAccess(Object p0) {
    return 'no access to the folder “$p0” — choose it again';
  }

  @override
  String get backupNoPassword => 'backup password not found — set it again';

  @override
  String get backupPartialData =>
      'the data was not read completely — no backup made, earlier backups are kept';

  @override
  String backupWriteFailed(Object p0) {
    return 'backup not written: $p0';
  }

  @override
  String get backupsFolderDefault => 'backups';

  @override
  String get bill => 'Bill';

  @override
  String get billMonthly => 'every month';

  @override
  String get billOnce => 'once';

  @override
  String billTxNote(Object p0) {
    return 'Bill: $p0';
  }

  @override
  String get billYearly => 'every year';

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
  String get buildDev => 'development build';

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
  String chartSummary(Object p0, Object p1, Object p2, Object p3, Object p4) {
    return 'points: $p0; first $p1, last $p2, lowest $p3, highest $p4';
  }

  @override
  String get checkIn => 'Day check-in';

  @override
  String get checkinScaleHint => '1 — hard, 3 — ordinary, 5 — great';

  @override
  String chronGoal(Object p0) {
    return 'Goal “$p0”';
  }

  @override
  String get chronProcessStarted => 'Process started';

  @override
  String chronProcessStatus(Object p0) {
    return 'Process $p0';
  }

  @override
  String cpIncome(Object p0) {
    return 'Income ≥ $p0 / month';
  }

  @override
  String cpNetWorth(Object p0) {
    return 'Net worth ≥ $p0';
  }

  @override
  String cpOneRm(Object p0, Object p1) {
    return 'Estimated 1RM “$p0” ≥ $p1 kg';
  }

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
  String dataUnchangedSuffix(Object p0) {
    return '$p0\nThe data was not changed.';
  }

  @override
  String dayRatingOf(Object p0, Object p1) {
    return 'day $p0 of $p1';
  }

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
  String get dimBody => 'Body';

  @override
  String get dimMaterial => 'Material';

  @override
  String get dimMind => 'Mind';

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
  String get edgeConflicts => 'Hinders';

  @override
  String get edgeRelated => 'Related';

  @override
  String get edgeSupports => 'Helps';

  @override
  String get encChangeFailed =>
      'Could not change encryption. The data was not changed.';

  @override
  String get encUnavailable =>
      'Database encryption is not available on this device';

  @override
  String get goal => 'Goal';

  @override
  String get goalCategoryDefault => 'Strategy';

  @override
  String get healthDenied => 'Health Connect access was not granted';

  @override
  String get healthNoAccess => 'No access to Health Connect — connect it again';

  @override
  String get healthReadFailed => 'Could not read Health Connect data';

  @override
  String get healthRequestFailed =>
      'Could not open the permission request. Check that Health Connect is installed';

  @override
  String hoursAgo(Object p0) {
    return '$p0 h ago';
  }

  @override
  String hoursShort(Object p0) {
    return '$p0 h';
  }

  @override
  String get justNow => 'Just now';

  @override
  String get kg => 'kg';

  @override
  String kgValue(Object p0) {
    return '$p0 kg';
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
  String get linkNoSharedEvents => 'no events linked to both';

  @override
  String get linkProcessServesGoal => 'the process is set for this goal';

  @override
  String linkSharedEvents(Object p0) {
    return 'events linked to both: $p0';
  }

  @override
  String get lockAuthFailed => 'Could not confirm it is you. Try again.';

  @override
  String get lockConfirmDisable => 'Confirm to turn off the lock';

  @override
  String get lockConfirmEnable => 'Confirm to turn on the lock';

  @override
  String get lockNoScreenLock =>
      'No screen lock is set up on this device — app lock is turned off.';

  @override
  String get lockSetupFirst =>
      'First set up biometrics or a screen PIN/password on the device.';

  @override
  String get lockTooManyAttempts =>
      'Too many attempts. Wait or unlock the phone another way.';

  @override
  String get lockUnlockReason => 'Unlock Catenna';

  @override
  String logCpAdded(Object p0) {
    return 'Checkpoint added: “$p0”';
  }

  @override
  String logCpDone(Object p0) {
    return 'Checkpoint done: “$p0”';
  }

  @override
  String logCpRemoved(Object p0) {
    return 'Checkpoint removed: “$p0”';
  }

  @override
  String logCpUndone(Object p0) {
    return 'Checkpoint no longer done: “$p0”';
  }

  @override
  String get logGoalAchieved => 'Goal achieved';

  @override
  String logGoalCategory(Object p0, Object p1) {
    return 'Category: $p0 → $p1';
  }

  @override
  String get logGoalClosed => 'Goal closed';

  @override
  String logGoalClosedWhy(Object p0) {
    return 'Goal closed: $p0';
  }

  @override
  String logGoalDeadline(Object p0, Object p1) {
    return 'Deadline: $p0 → $p1';
  }

  @override
  String logGoalPlan(Object p0, Object p1) {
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
  String logGoalWording(Object p0, Object p1) {
    return 'Wording: “$p0” → “$p1”';
  }

  @override
  String mdChronicleTitle(Object p0) {
    return '# Chronicle$p0';
  }

  @override
  String mdExported(Object p0) {
    return 'Exported from Catenna on $p0. Recorded facts only; “no data” does not mean zero.';
  }

  @override
  String mdNetWorth(Object p0) {
    return 'net worth $p0';
  }

  @override
  String mdOpenProcesses(Object p0) {
    return '---\nOngoing processes: $p0.';
  }

  @override
  String mdSleep(Object p0) {
    return 'sleep $p0 min';
  }

  @override
  String mdSteps(Object p0) {
    return 'steps $p0';
  }

  @override
  String memOneRm(Object p0, Object p1, Object p2) {
    return '1RM, $p0: $p1 → now $p2 kg';
  }

  @override
  String memProcessStarted(Object p0) {
    return 'Process started “$p0”';
  }

  @override
  String memSteps(Object p0) {
    return 'Steps that day: $p0';
  }

  @override
  String memWeight(Object p0, Object p1) {
    return 'Weight $p0 → now $p1';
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
  String get metricWeight => 'Weight';

  @override
  String milestoneGoalAchieved(Object p0) {
    return 'Goal achieved: $p0';
  }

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
  String get netWorth => 'Net worth';

  @override
  String get noData => 'no data';

  @override
  String get noDeadline => 'no deadline';

  @override
  String get nodeChest => 'Chest';

  @override
  String get notTrainedYet => 'Not trained yet';

  @override
  String noteCategory(Object p0) {
    return 'Category: $p0';
  }

  @override
  String noteMonthOnly(Object p0) {
    return 'Date: only the month is known ($p0)';
  }

  @override
  String get operationInProgress => 'An operation is already in progress';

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
  String get phraseCompleted => 'completed:';

  @override
  String get phrasePaused => 'paused:';

  @override
  String get phraseResumed => 'resumed';

  @override
  String get phraseStopped => 'stopped:';

  @override
  String get planNotSet => 'not set';

  @override
  String get process => 'Process';

  @override
  String get protein => 'Protein';

  @override
  String ratingDays(Object p0, Object p1) {
    return '$p0 — $p1 d';
  }

  @override
  String get rejAmount => 'amount not recognized';

  @override
  String rejDate(Object p0) {
    return 'date not recognized: “$p0”';
  }

  @override
  String get rejFuture => 'date in the future';

  @override
  String get rejZero => 'zero amount';

  @override
  String remBillOverdue(Object p0) {
    return 'Payment is overdue$p0';
  }

  @override
  String remBillToday(Object p0) {
    return 'Payment due today$p0';
  }

  @override
  String remBillTomorrow(Object p0) {
    return 'Payment due tomorrow$p0';
  }

  @override
  String get remCheckinBody =>
      'Rate the day in one tap; tags and a note are optional';

  @override
  String get remCheckinTitle => 'How was your day?';

  @override
  String get remReviewBody =>
      'Facts for 7 days and three questions — a couple of minutes';

  @override
  String get resetFailed => 'Could not reset the storage';

  @override
  String get resetUnavailable => 'Storage reset is not available';

  @override
  String reviewEventTitle(Object p0, Object p1, Object p2, Object p3) {
    return 'Weekly review $p1/$p0–$p3/$p2';
  }

  @override
  String get reviewQ1 => 'What went well?';

  @override
  String get reviewQ2 => 'What got in the way?';

  @override
  String get reviewQ3 => 'What will I change next week?';

  @override
  String rhythmNow(Object p0, Object p1, Object p2) {
    return '$p0 $p1 of $p2';
  }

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
  String get secGraph => 'Relationship graph';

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
  String get secWorkoutsHint =>
      'Body: muscle map, set log, metric comparison; Today: recovery';

  @override
  String setLabel(Object p0, Object p1) {
    return '$p0 kg × $p1';
  }

  @override
  String get statusActive => 'Ongoing';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusStopped => 'Stopped';

  @override
  String get steps => 'Steps';

  @override
  String get storageCheckFailed =>
      'The database check after encryption did not finish — changes are not saved. Restart the app; if that does not help, restore your data from a backup (Settings).';

  @override
  String get storageTooNew =>
      'The data was saved by a newer version of the app — please update it. Changes are not saved.';

  @override
  String get storageUnavailable =>
      'Storage is unavailable — changes are not saved so that no data is overwritten. Restart the app.';

  @override
  String get storageUnavailableShort =>
      'Storage is unavailable — changes are not saved.';

  @override
  String get task => 'Task';

  @override
  String get taskCancelledShort => 'cancelled';

  @override
  String get taskDoneShort => 'done';

  @override
  String get thisMonth => 'this month';

  @override
  String get thisWeek => 'this week';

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
  String versionBuild(Object p0, Object p1) {
    return '$p0 (build $p1)';
  }

  @override
  String wasAmount(Object p0, Object p1) {
    return 'amount $p0$p1';
  }

  @override
  String wasCategory(Object p0) {
    return 'category “$p0”';
  }

  @override
  String wasDate(Object p0) {
    return 'date $p0';
  }

  @override
  String get wasInNetWorth => 'in net worth';

  @override
  String get wasNoNote => 'no note';

  @override
  String wasNote(Object p0) {
    return 'note “$p0”';
  }

  @override
  String get wasOutOfNetWorth => 'outside net worth';

  @override
  String wasPrefix(Object p0) {
    return 'Was: $p0';
  }

  @override
  String get weekReview => 'Weekly review';

  @override
  String workoutEventNote(Object p0, Object p1) {
    return 'Sets: $p0 · volume $p1 kg (from the workout log)';
  }

  @override
  String workoutEventTitle(Object p0) {
    return 'Workout: $p0';
  }
}
