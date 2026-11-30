import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru')
  ];

  /// No description provided for @afterWeeklyReview.
  ///
  /// In en, this message translates to:
  /// **'after the weekly review'**
  String get afterWeeklyReview;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Catenna'**
  String get appTitle;

  /// No description provided for @approxDays.
  ///
  /// In en, this message translates to:
  /// **'≈ {p0} d'**
  String approxDays(Object p0);

  /// No description provided for @approxHours.
  ///
  /// In en, this message translates to:
  /// **'≈ {p0} h'**
  String approxHours(Object p0);

  /// No description provided for @attFocused.
  ///
  /// In en, this message translates to:
  /// **'Focused'**
  String get attFocused;

  /// No description provided for @attScattered.
  ///
  /// In en, this message translates to:
  /// **'In snatches'**
  String get attScattered;

  /// No description provided for @backupNoFolderAccess.
  ///
  /// In en, this message translates to:
  /// **'no access to the folder “{p0}” — choose it again'**
  String backupNoFolderAccess(Object p0);

  /// No description provided for @backupNoPassword.
  ///
  /// In en, this message translates to:
  /// **'backup password not found — set it again'**
  String get backupNoPassword;

  /// No description provided for @backupPartialData.
  ///
  /// In en, this message translates to:
  /// **'the data was not read completely — no backup made, earlier backups are kept'**
  String get backupPartialData;

  /// No description provided for @backupWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'backup not written: {p0}'**
  String backupWriteFailed(Object p0);

  /// No description provided for @backupsFolderDefault.
  ///
  /// In en, this message translates to:
  /// **'backups'**
  String get backupsFolderDefault;

  /// No description provided for @bill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get bill;

  /// No description provided for @billMonthly.
  ///
  /// In en, this message translates to:
  /// **'every month'**
  String get billMonthly;

  /// No description provided for @billOnce.
  ///
  /// In en, this message translates to:
  /// **'once'**
  String get billOnce;

  /// No description provided for @billTxNote.
  ///
  /// In en, this message translates to:
  /// **'Bill: {p0}'**
  String billTxNote(Object p0);

  /// No description provided for @billYearly.
  ///
  /// In en, this message translates to:
  /// **'every year'**
  String get billYearly;

  /// No description provided for @bmiNormal.
  ///
  /// In en, this message translates to:
  /// **'normal'**
  String get bmiNormal;

  /// No description provided for @bmiObese.
  ///
  /// In en, this message translates to:
  /// **'obese'**
  String get bmiObese;

  /// No description provided for @bmiOver.
  ///
  /// In en, this message translates to:
  /// **'overweight'**
  String get bmiOver;

  /// No description provided for @bmiUnder.
  ///
  /// In en, this message translates to:
  /// **'underweight'**
  String get bmiUnder;

  /// No description provided for @bodyGoalGain.
  ///
  /// In en, this message translates to:
  /// **'Gain'**
  String get bodyGoalGain;

  /// No description provided for @bodyGoalLose.
  ///
  /// In en, this message translates to:
  /// **'Lose weight'**
  String get bodyGoalLose;

  /// No description provided for @bodyGoalMaintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain'**
  String get bodyGoalMaintain;

  /// No description provided for @buildDev.
  ///
  /// In en, this message translates to:
  /// **'development build'**
  String get buildDev;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get catFood;

  /// No description provided for @catFun.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get catFun;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get catHousing;

  /// No description provided for @catInvest.
  ///
  /// In en, this message translates to:
  /// **'Interest & investments'**
  String get catInvest;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @catSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catSalary;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catSideIncome.
  ///
  /// In en, this message translates to:
  /// **'Side income'**
  String get catSideIncome;

  /// No description provided for @catSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get catSubscriptions;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @chartSummary.
  ///
  /// In en, this message translates to:
  /// **'points: {p0}; first {p1}, last {p2}, lowest {p3}, highest {p4}'**
  String chartSummary(Object p0, Object p1, Object p2, Object p3, Object p4);

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Day check-in'**
  String get checkIn;

  /// No description provided for @checkinScaleHint.
  ///
  /// In en, this message translates to:
  /// **'1 — hard, 3 — ordinary, 5 — great'**
  String get checkinScaleHint;

  /// No description provided for @chronGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal “{p0}”'**
  String chronGoal(Object p0);

  /// No description provided for @chronProcessStarted.
  ///
  /// In en, this message translates to:
  /// **'Process started'**
  String get chronProcessStarted;

  /// No description provided for @chronProcessStatus.
  ///
  /// In en, this message translates to:
  /// **'Process {p0}'**
  String chronProcessStatus(Object p0);

  /// No description provided for @cpIncome.
  ///
  /// In en, this message translates to:
  /// **'Income ≥ {p0} / month'**
  String cpIncome(Object p0);

  /// No description provided for @cpNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth ≥ {p0}'**
  String cpNetWorth(Object p0);

  /// No description provided for @cpOneRm.
  ///
  /// In en, this message translates to:
  /// **'Estimated 1RM “{p0}” ≥ {p1} kg'**
  String cpOneRm(Object p0, Object p1);

  /// No description provided for @csvActiveKcal.
  ///
  /// In en, this message translates to:
  /// **'active kcal'**
  String get csvActiveKcal;

  /// No description provided for @csvActivitySource.
  ///
  /// In en, this message translates to:
  /// **'activity source'**
  String get csvActivitySource;

  /// No description provided for @csvAmount.
  ///
  /// In en, this message translates to:
  /// **'amount'**
  String get csvAmount;

  /// No description provided for @csvAttention.
  ///
  /// In en, this message translates to:
  /// **'attention'**
  String get csvAttention;

  /// No description provided for @csvCategory.
  ///
  /// In en, this message translates to:
  /// **'category'**
  String get csvCategory;

  /// No description provided for @csvDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get csvDay;

  /// No description provided for @csvDimensions.
  ///
  /// In en, this message translates to:
  /// **'dimensions'**
  String get csvDimensions;

  /// No description provided for @csvEnergy.
  ///
  /// In en, this message translates to:
  /// **'energy'**
  String get csvEnergy;

  /// No description provided for @csvEst1rm.
  ///
  /// In en, this message translates to:
  /// **'estimated 1RM'**
  String get csvEst1rm;

  /// No description provided for @csvExpense.
  ///
  /// In en, this message translates to:
  /// **'expense'**
  String get csvExpense;

  /// No description provided for @csvGoals.
  ///
  /// In en, this message translates to:
  /// **'goals'**
  String get csvGoals;

  /// No description provided for @csvGraphNodes.
  ///
  /// In en, this message translates to:
  /// **'graph nodes'**
  String get csvGraphNodes;

  /// No description provided for @csvImport.
  ///
  /// In en, this message translates to:
  /// **'import'**
  String get csvImport;

  /// No description provided for @csvInNetWorth.
  ///
  /// In en, this message translates to:
  /// **'in net worth'**
  String get csvInNetWorth;

  /// No description provided for @csvIncome.
  ///
  /// In en, this message translates to:
  /// **'income'**
  String get csvIncome;

  /// No description provided for @csvKind.
  ///
  /// In en, this message translates to:
  /// **'kind'**
  String get csvKind;

  /// No description provided for @csvManual.
  ///
  /// In en, this message translates to:
  /// **'manual'**
  String get csvManual;

  /// No description provided for @csvMinutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get csvMinutes;

  /// No description provided for @csvMoney.
  ///
  /// In en, this message translates to:
  /// **'money'**
  String get csvMoney;

  /// No description provided for @csvMuscleGroup.
  ///
  /// In en, this message translates to:
  /// **'muscle group'**
  String get csvMuscleGroup;

  /// No description provided for @csvNetWorth.
  ///
  /// In en, this message translates to:
  /// **'net worth'**
  String get csvNetWorth;

  /// No description provided for @csvNo.
  ///
  /// In en, this message translates to:
  /// **'no'**
  String get csvNo;

  /// No description provided for @csvNote.
  ///
  /// In en, this message translates to:
  /// **'note'**
  String get csvNote;

  /// No description provided for @csvProcesses.
  ///
  /// In en, this message translates to:
  /// **'processes'**
  String get csvProcesses;

  /// No description provided for @csvProteinG.
  ///
  /// In en, this message translates to:
  /// **'protein g'**
  String get csvProteinG;

  /// No description provided for @csvRating.
  ///
  /// In en, this message translates to:
  /// **'rating'**
  String get csvRating;

  /// No description provided for @csvRecorded.
  ///
  /// In en, this message translates to:
  /// **'recorded'**
  String get csvRecorded;

  /// No description provided for @csvRecurring.
  ///
  /// In en, this message translates to:
  /// **'recurring'**
  String get csvRecurring;

  /// No description provided for @csvReps.
  ///
  /// In en, this message translates to:
  /// **'reps'**
  String get csvReps;

  /// No description provided for @csvSleepMin.
  ///
  /// In en, this message translates to:
  /// **'sleep min'**
  String get csvSleepMin;

  /// No description provided for @csvSource.
  ///
  /// In en, this message translates to:
  /// **'source'**
  String get csvSource;

  /// No description provided for @csvSteps.
  ///
  /// In en, this message translates to:
  /// **'steps'**
  String get csvSteps;

  /// No description provided for @csvSupersedes.
  ///
  /// In en, this message translates to:
  /// **'supersedes'**
  String get csvSupersedes;

  /// No description provided for @csvTags.
  ///
  /// In en, this message translates to:
  /// **'tags'**
  String get csvTags;

  /// No description provided for @csvTitle.
  ///
  /// In en, this message translates to:
  /// **'title'**
  String get csvTitle;

  /// No description provided for @csvType.
  ///
  /// In en, this message translates to:
  /// **'type'**
  String get csvType;

  /// No description provided for @csvVoided.
  ///
  /// In en, this message translates to:
  /// **'voided'**
  String get csvVoided;

  /// No description provided for @csvWeightKg.
  ///
  /// In en, this message translates to:
  /// **'weight kg'**
  String get csvWeightKg;

  /// No description provided for @csvWhen.
  ///
  /// In en, this message translates to:
  /// **'when'**
  String get csvWhen;

  /// No description provided for @csvYes.
  ///
  /// In en, this message translates to:
  /// **'yes'**
  String get csvYes;

  /// No description provided for @damagedAccounts.
  ///
  /// In en, this message translates to:
  /// **'accounts'**
  String get damagedAccounts;

  /// No description provided for @damagedBills.
  ///
  /// In en, this message translates to:
  /// **'bills to pay'**
  String get damagedBills;

  /// No description provided for @damagedCategories.
  ///
  /// In en, this message translates to:
  /// **'categories'**
  String get damagedCategories;

  /// No description provided for @damagedCheckins.
  ///
  /// In en, this message translates to:
  /// **'day check-ins'**
  String get damagedCheckins;

  /// No description provided for @damagedDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get damagedDays;

  /// No description provided for @damagedEvents.
  ///
  /// In en, this message translates to:
  /// **'events'**
  String get damagedEvents;

  /// No description provided for @damagedExperiments.
  ///
  /// In en, this message translates to:
  /// **'experiments'**
  String get damagedExperiments;

  /// No description provided for @damagedGoals.
  ///
  /// In en, this message translates to:
  /// **'goals'**
  String get damagedGoals;

  /// No description provided for @damagedGraph.
  ///
  /// In en, this message translates to:
  /// **'graph'**
  String get damagedGraph;

  /// No description provided for @damagedImportRules.
  ///
  /// In en, this message translates to:
  /// **'statement rules'**
  String get damagedImportRules;

  /// No description provided for @damagedProcesses.
  ///
  /// In en, this message translates to:
  /// **'processes'**
  String get damagedProcesses;

  /// No description provided for @damagedRecurring.
  ///
  /// In en, this message translates to:
  /// **'recurring transactions'**
  String get damagedRecurring;

  /// No description provided for @damagedSets.
  ///
  /// In en, this message translates to:
  /// **'sets'**
  String get damagedSets;

  /// No description provided for @damagedSettings.
  ///
  /// In en, this message translates to:
  /// **'settings'**
  String get damagedSettings;

  /// No description provided for @damagedTasks.
  ///
  /// In en, this message translates to:
  /// **'tasks'**
  String get damagedTasks;

  /// No description provided for @damagedTransactions.
  ///
  /// In en, this message translates to:
  /// **'transactions'**
  String get damagedTransactions;

  /// No description provided for @damagedWeight.
  ///
  /// In en, this message translates to:
  /// **'weight'**
  String get damagedWeight;

  /// No description provided for @dataUnchangedSuffix.
  ///
  /// In en, this message translates to:
  /// **'{p0}\nThe data was not changed.'**
  String dataUnchangedSuffix(Object p0);

  /// No description provided for @dayRatingOf.
  ///
  /// In en, this message translates to:
  /// **'day {p0} of {p1}'**
  String dayRatingOf(Object p0, Object p1);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, =1{1 day ago} other{{p0} days ago}}'**
  String daysAgo(int p0);

  /// No description provided for @demoCp1.
  ///
  /// In en, this message translates to:
  /// **'Skills audit and system design'**
  String get demoCp1;

  /// No description provided for @demoCp2.
  ///
  /// In en, this message translates to:
  /// **'Lead / Head grade (salary 380,000)'**
  String get demoCp2;

  /// No description provided for @demoCp3.
  ///
  /// In en, this message translates to:
  /// **'Launch a second income stream (consulting)'**
  String get demoCp3;

  /// No description provided for @demoCp4.
  ///
  /// In en, this message translates to:
  /// **'An offer of 500k+ with bonuses'**
  String get demoCp4;

  /// No description provided for @demoCp5.
  ///
  /// In en, this message translates to:
  /// **'Bench 90 kg for 5 reps'**
  String get demoCp5;

  /// No description provided for @demoCp6.
  ///
  /// In en, this message translates to:
  /// **'Run 10 km without stopping'**
  String get demoCp6;

  /// No description provided for @demoCp7.
  ///
  /// In en, this message translates to:
  /// **'Bench 100 kg for 1 rep'**
  String get demoCp7;

  /// No description provided for @demoCp8.
  ///
  /// In en, this message translates to:
  /// **'Finish a half marathon (21.1 km)'**
  String get demoCp8;

  /// No description provided for @demoGoal1.
  ///
  /// In en, this message translates to:
  /// **'Career level-up: income 500,000 a month'**
  String get demoGoal1;

  /// No description provided for @demoGoal1Cat.
  ///
  /// In en, this message translates to:
  /// **'Career & finance'**
  String get demoGoal1Cat;

  /// No description provided for @demoGoal2.
  ///
  /// In en, this message translates to:
  /// **'Sport: 100 kg bench press and a half marathon'**
  String get demoGoal2;

  /// No description provided for @demoGoal2Cat.
  ///
  /// In en, this message translates to:
  /// **'Sport & body'**
  String get demoGoal2Cat;

  /// No description provided for @demoNodeBench.
  ///
  /// In en, this message translates to:
  /// **'Goal: bench 100'**
  String get demoNodeBench;

  /// No description provided for @demoNodeCushion.
  ///
  /// In en, this message translates to:
  /// **'Safety cushion 1M'**
  String get demoNodeCushion;

  /// No description provided for @demoNodeGoal500.
  ///
  /// In en, this message translates to:
  /// **'Goal: 500k'**
  String get demoNodeGoal500;

  /// No description provided for @demoNodeSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep / rest'**
  String get demoNodeSleep;

  /// No description provided for @demoSet1.
  ///
  /// In en, this message translates to:
  /// **'14 kg × 15'**
  String get demoSet1;

  /// No description provided for @demoSet10.
  ///
  /// In en, this message translates to:
  /// **'120 kg × 8'**
  String get demoSet10;

  /// No description provided for @demoSet11.
  ///
  /// In en, this message translates to:
  /// **'Shrugs 90 kg × 12'**
  String get demoSet11;

  /// No description provided for @demoSet12.
  ///
  /// In en, this message translates to:
  /// **'Pull-ups +20 kg × 6'**
  String get demoSet12;

  /// No description provided for @demoSet13.
  ///
  /// In en, this message translates to:
  /// **'French press 45 kg × 8'**
  String get demoSet13;

  /// No description provided for @demoSet14.
  ///
  /// In en, this message translates to:
  /// **'Bridge 140 kg × 10'**
  String get demoSet14;

  /// No description provided for @demoSet15.
  ///
  /// In en, this message translates to:
  /// **'Deadlift 120 kg × 8'**
  String get demoSet15;

  /// No description provided for @demoSet16.
  ///
  /// In en, this message translates to:
  /// **'Raises 100 kg × 15'**
  String get demoSet16;

  /// No description provided for @demoSet2.
  ///
  /// In en, this message translates to:
  /// **'16 kg × 12'**
  String get demoSet2;

  /// No description provided for @demoSet3.
  ///
  /// In en, this message translates to:
  /// **'80 kg × 12'**
  String get demoSet3;

  /// No description provided for @demoSet4.
  ///
  /// In en, this message translates to:
  /// **'100 kg × 6'**
  String get demoSet4;

  /// No description provided for @demoSet5.
  ///
  /// In en, this message translates to:
  /// **'Crunches +15 kg × 20'**
  String get demoSet5;

  /// No description provided for @demoSet6.
  ///
  /// In en, this message translates to:
  /// **'35 kg × 10'**
  String get demoSet6;

  /// No description provided for @demoSet7.
  ///
  /// In en, this message translates to:
  /// **'40 kg × 8'**
  String get demoSet7;

  /// No description provided for @demoSet8.
  ///
  /// In en, this message translates to:
  /// **'Grip 40 kg × 40 s'**
  String get demoSet8;

  /// No description provided for @demoSet9.
  ///
  /// In en, this message translates to:
  /// **'100 kg × 10'**
  String get demoSet9;

  /// No description provided for @demoUserName.
  ///
  /// In en, this message translates to:
  /// **'Alex'**
  String get demoUserName;

  /// No description provided for @dimBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get dimBody;

  /// No description provided for @dimMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get dimMaterial;

  /// No description provided for @dimMind.
  ///
  /// In en, this message translates to:
  /// **'Mind'**
  String get dimMind;

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, =1{in 1 day} other{in {p0} days}}'**
  String dueInDays(int p0);

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get dueTomorrow;

  /// No description provided for @edgeConflicts.
  ///
  /// In en, this message translates to:
  /// **'Hinders'**
  String get edgeConflicts;

  /// No description provided for @edgeRelated.
  ///
  /// In en, this message translates to:
  /// **'Related'**
  String get edgeRelated;

  /// No description provided for @edgeSupports.
  ///
  /// In en, this message translates to:
  /// **'Helps'**
  String get edgeSupports;

  /// No description provided for @encChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change encryption. The data was not changed.'**
  String get encChangeFailed;

  /// No description provided for @encUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Database encryption is not available on this device'**
  String get encUnavailable;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @goalCategoryDefault.
  ///
  /// In en, this message translates to:
  /// **'Strategy'**
  String get goalCategoryDefault;

  /// No description provided for @healthDenied.
  ///
  /// In en, this message translates to:
  /// **'Health Connect access was not granted'**
  String get healthDenied;

  /// No description provided for @healthNoAccess.
  ///
  /// In en, this message translates to:
  /// **'No access to Health Connect — connect it again'**
  String get healthNoAccess;

  /// No description provided for @healthReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read Health Connect data'**
  String get healthReadFailed;

  /// No description provided for @healthRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the permission request. Check that Health Connect is installed'**
  String get healthRequestFailed;

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{p0} h ago'**
  String hoursAgo(Object p0);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{p0} h'**
  String hoursShort(Object p0);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kg;

  /// No description provided for @kgValue.
  ///
  /// In en, this message translates to:
  /// **'{p0} kg'**
  String kgValue(Object p0);

  /// No description provided for @kindAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get kindAction;

  /// No description provided for @kindChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get kindChange;

  /// No description provided for @kindDecision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get kindDecision;

  /// No description provided for @kindEventLabel.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get kindEventLabel;

  /// No description provided for @kindMilestone.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get kindMilestone;

  /// No description provided for @kindObservation.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get kindObservation;

  /// No description provided for @kindReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get kindReview;

  /// No description provided for @kindTransactionLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get kindTransactionLabel;

  /// No description provided for @linkNoSharedEvents.
  ///
  /// In en, this message translates to:
  /// **'no events linked to both'**
  String get linkNoSharedEvents;

  /// No description provided for @linkProcessServesGoal.
  ///
  /// In en, this message translates to:
  /// **'the process is set for this goal'**
  String get linkProcessServesGoal;

  /// No description provided for @linkSharedEvents.
  ///
  /// In en, this message translates to:
  /// **'events linked to both: {p0}'**
  String linkSharedEvents(Object p0);

  /// No description provided for @lockAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm it is you. Try again.'**
  String get lockAuthFailed;

  /// No description provided for @lockConfirmDisable.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn off the lock'**
  String get lockConfirmDisable;

  /// No description provided for @lockConfirmEnable.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn on the lock'**
  String get lockConfirmEnable;

  /// No description provided for @lockNoScreenLock.
  ///
  /// In en, this message translates to:
  /// **'No screen lock is set up on this device — app lock is turned off.'**
  String get lockNoScreenLock;

  /// No description provided for @lockSetupFirst.
  ///
  /// In en, this message translates to:
  /// **'First set up biometrics or a screen PIN/password on the device.'**
  String get lockSetupFirst;

  /// No description provided for @lockTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait or unlock the phone another way.'**
  String get lockTooManyAttempts;

  /// No description provided for @lockUnlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Catenna'**
  String get lockUnlockReason;

  /// No description provided for @logCpAdded.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint added: “{p0}”'**
  String logCpAdded(Object p0);

  /// No description provided for @logCpDone.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint done: “{p0}”'**
  String logCpDone(Object p0);

  /// No description provided for @logCpRemoved.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint removed: “{p0}”'**
  String logCpRemoved(Object p0);

  /// No description provided for @logCpUndone.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint no longer done: “{p0}”'**
  String logCpUndone(Object p0);

  /// No description provided for @logGoalAchieved.
  ///
  /// In en, this message translates to:
  /// **'Goal achieved'**
  String get logGoalAchieved;

  /// No description provided for @logGoalCategory.
  ///
  /// In en, this message translates to:
  /// **'Category: {p0} → {p1}'**
  String logGoalCategory(Object p0, Object p1);

  /// No description provided for @logGoalClosed.
  ///
  /// In en, this message translates to:
  /// **'Goal closed'**
  String get logGoalClosed;

  /// No description provided for @logGoalClosedWhy.
  ///
  /// In en, this message translates to:
  /// **'Goal closed: {p0}'**
  String logGoalClosedWhy(Object p0);

  /// No description provided for @logGoalDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline: {p0} → {p1}'**
  String logGoalDeadline(Object p0, Object p1);

  /// No description provided for @logGoalPlan.
  ///
  /// In en, this message translates to:
  /// **'Resource plan: {p0} → {p1}'**
  String logGoalPlan(Object p0, Object p1);

  /// No description provided for @logGoalReopened.
  ///
  /// In en, this message translates to:
  /// **'Goal reopened'**
  String get logGoalReopened;

  /// No description provided for @logGoalSet.
  ///
  /// In en, this message translates to:
  /// **'Goal set'**
  String get logGoalSet;

  /// No description provided for @logGoalUndone.
  ///
  /// In en, this message translates to:
  /// **'Goal no longer met (checkpoints changed or data was corrected)'**
  String get logGoalUndone;

  /// No description provided for @logGoalWording.
  ///
  /// In en, this message translates to:
  /// **'Wording: “{p0}” → “{p1}”'**
  String logGoalWording(Object p0, Object p1);

  /// No description provided for @mdChronicleTitle.
  ///
  /// In en, this message translates to:
  /// **'# Chronicle{p0}'**
  String mdChronicleTitle(Object p0);

  /// No description provided for @mdExported.
  ///
  /// In en, this message translates to:
  /// **'Exported from Catenna on {p0}. Recorded facts only; “no data” does not mean zero.'**
  String mdExported(Object p0);

  /// No description provided for @mdNetWorth.
  ///
  /// In en, this message translates to:
  /// **'net worth {p0}'**
  String mdNetWorth(Object p0);

  /// No description provided for @mdOpenProcesses.
  ///
  /// In en, this message translates to:
  /// **'---\nOngoing processes: {p0}.'**
  String mdOpenProcesses(Object p0);

  /// No description provided for @mdSleep.
  ///
  /// In en, this message translates to:
  /// **'sleep {p0} min'**
  String mdSleep(Object p0);

  /// No description provided for @mdSteps.
  ///
  /// In en, this message translates to:
  /// **'steps {p0}'**
  String mdSteps(Object p0);

  /// No description provided for @memOneRm.
  ///
  /// In en, this message translates to:
  /// **'1RM, {p0}: {p1} → now {p2} kg'**
  String memOneRm(Object p0, Object p1, Object p2);

  /// No description provided for @memProcessStarted.
  ///
  /// In en, this message translates to:
  /// **'Process started “{p0}”'**
  String memProcessStarted(Object p0);

  /// No description provided for @memSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps that day: {p0}'**
  String memSteps(Object p0);

  /// No description provided for @memWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight {p0} → now {p1}'**
  String memWeight(Object p0, Object p1);

  /// No description provided for @metricDayRating.
  ///
  /// In en, this message translates to:
  /// **'Day rating (1–5)'**
  String get metricDayRating;

  /// No description provided for @metricEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy in events (1–5)'**
  String get metricEnergy;

  /// No description provided for @metricKcal.
  ///
  /// In en, this message translates to:
  /// **'Active kcal per day'**
  String get metricKcal;

  /// No description provided for @metricProcessEvents.
  ///
  /// In en, this message translates to:
  /// **'Process events'**
  String get metricProcessEvents;

  /// No description provided for @metricProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein per day'**
  String get metricProtein;

  /// No description provided for @metricSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep per night'**
  String get metricSleep;

  /// No description provided for @metricSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps per day'**
  String get metricSteps;

  /// No description provided for @metricWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get metricWeight;

  /// No description provided for @milestoneGoalAchieved.
  ///
  /// In en, this message translates to:
  /// **'Goal achieved: {p0}'**
  String milestoneGoalAchieved(Object p0);

  /// No description provided for @muscleAbs.
  ///
  /// In en, this message translates to:
  /// **'Abs & core'**
  String get muscleAbs;

  /// No description provided for @muscleBiceps.
  ///
  /// In en, this message translates to:
  /// **'Biceps'**
  String get muscleBiceps;

  /// No description provided for @muscleCalves.
  ///
  /// In en, this message translates to:
  /// **'Calves'**
  String get muscleCalves;

  /// No description provided for @muscleChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get muscleChest;

  /// No description provided for @muscleDelts.
  ///
  /// In en, this message translates to:
  /// **'Deltoids'**
  String get muscleDelts;

  /// No description provided for @muscleForearms.
  ///
  /// In en, this message translates to:
  /// **'Forearms'**
  String get muscleForearms;

  /// No description provided for @muscleGlutes.
  ///
  /// In en, this message translates to:
  /// **'Glutes'**
  String get muscleGlutes;

  /// No description provided for @muscleHamstrings.
  ///
  /// In en, this message translates to:
  /// **'Hamstrings'**
  String get muscleHamstrings;

  /// No description provided for @muscleLats.
  ///
  /// In en, this message translates to:
  /// **'Latissimus dorsi'**
  String get muscleLats;

  /// No description provided for @muscleQuads.
  ///
  /// In en, this message translates to:
  /// **'Quadriceps'**
  String get muscleQuads;

  /// No description provided for @muscleTraps.
  ///
  /// In en, this message translates to:
  /// **'Trapezius'**
  String get muscleTraps;

  /// No description provided for @muscleTriceps.
  ///
  /// In en, this message translates to:
  /// **'Triceps'**
  String get muscleTriceps;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get netWorth;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'no data'**
  String get noData;

  /// No description provided for @noDeadline.
  ///
  /// In en, this message translates to:
  /// **'no deadline'**
  String get noDeadline;

  /// No description provided for @nodeChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get nodeChest;

  /// No description provided for @notTrainedYet.
  ///
  /// In en, this message translates to:
  /// **'Not trained yet'**
  String get notTrainedYet;

  /// No description provided for @noteCategory.
  ///
  /// In en, this message translates to:
  /// **'Category: {p0}'**
  String noteCategory(Object p0);

  /// No description provided for @noteMonthOnly.
  ///
  /// In en, this message translates to:
  /// **'Date: only the month is known ({p0})'**
  String noteMonthOnly(Object p0);

  /// No description provided for @operationInProgress.
  ///
  /// In en, this message translates to:
  /// **'An operation is already in progress'**
  String get operationInProgress;

  /// No description provided for @overdueByDays.
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, =1{overdue by 1 day} other{overdue by {p0} days}}'**
  String overdueByDays(int p0);

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get perMonth;

  /// No description provided for @perWeek.
  ///
  /// In en, this message translates to:
  /// **'per week'**
  String get perWeek;

  /// No description provided for @period30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get period30;

  /// No description provided for @period7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get period7;

  /// No description provided for @period90.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get period90;

  /// No description provided for @periodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// No description provided for @phraseCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed:'**
  String get phraseCompleted;

  /// No description provided for @phrasePaused.
  ///
  /// In en, this message translates to:
  /// **'paused:'**
  String get phrasePaused;

  /// No description provided for @phraseResumed.
  ///
  /// In en, this message translates to:
  /// **'resumed'**
  String get phraseResumed;

  /// No description provided for @phraseStopped.
  ///
  /// In en, this message translates to:
  /// **'stopped:'**
  String get phraseStopped;

  /// No description provided for @planNotSet.
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get planNotSet;

  /// No description provided for @process.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get process;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @ratingDays.
  ///
  /// In en, this message translates to:
  /// **'{p0} — {p1} d'**
  String ratingDays(Object p0, Object p1);

  /// No description provided for @rejAmount.
  ///
  /// In en, this message translates to:
  /// **'amount not recognized'**
  String get rejAmount;

  /// No description provided for @rejDate.
  ///
  /// In en, this message translates to:
  /// **'date not recognized: “{p0}”'**
  String rejDate(Object p0);

  /// No description provided for @rejFuture.
  ///
  /// In en, this message translates to:
  /// **'date in the future'**
  String get rejFuture;

  /// No description provided for @rejZero.
  ///
  /// In en, this message translates to:
  /// **'zero amount'**
  String get rejZero;

  /// No description provided for @remBillOverdue.
  ///
  /// In en, this message translates to:
  /// **'Payment is overdue{p0}'**
  String remBillOverdue(Object p0);

  /// No description provided for @remBillToday.
  ///
  /// In en, this message translates to:
  /// **'Payment due today{p0}'**
  String remBillToday(Object p0);

  /// No description provided for @remBillTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Payment due tomorrow{p0}'**
  String remBillTomorrow(Object p0);

  /// No description provided for @remCheckinBody.
  ///
  /// In en, this message translates to:
  /// **'Rate the day in one tap; tags and a note are optional'**
  String get remCheckinBody;

  /// No description provided for @remCheckinTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your day?'**
  String get remCheckinTitle;

  /// No description provided for @remReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Facts for 7 days and three questions — a couple of minutes'**
  String get remReviewBody;

  /// No description provided for @resetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reset the storage'**
  String get resetFailed;

  /// No description provided for @resetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Storage reset is not available'**
  String get resetUnavailable;

  /// No description provided for @reviewEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly review {p1}/{p0}–{p3}/{p2}'**
  String reviewEventTitle(Object p0, Object p1, Object p2, Object p3);

  /// No description provided for @reviewQ1.
  ///
  /// In en, this message translates to:
  /// **'What went well?'**
  String get reviewQ1;

  /// No description provided for @reviewQ2.
  ///
  /// In en, this message translates to:
  /// **'What got in the way?'**
  String get reviewQ2;

  /// No description provided for @reviewQ3.
  ///
  /// In en, this message translates to:
  /// **'What will I change next week?'**
  String get reviewQ3;

  /// No description provided for @rhythmNow.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} of {p2}'**
  String rhythmNow(Object p0, Object p1, Object p2);

  /// No description provided for @secBills.
  ///
  /// In en, this message translates to:
  /// **'Bills to pay'**
  String get secBills;

  /// No description provided for @secBillsHint.
  ///
  /// In en, this message translates to:
  /// **'Material and Today: upcoming payments'**
  String get secBillsHint;

  /// No description provided for @secCheckinHint.
  ///
  /// In en, this message translates to:
  /// **'Today: the evening question “How was your day?”'**
  String get secCheckinHint;

  /// No description provided for @secExperiments.
  ///
  /// In en, this message translates to:
  /// **'Experiments'**
  String get secExperiments;

  /// No description provided for @secExperimentsHint.
  ///
  /// In en, this message translates to:
  /// **'Mind and Today'**
  String get secExperimentsHint;

  /// No description provided for @secGraph.
  ///
  /// In en, this message translates to:
  /// **'Relationship graph'**
  String get secGraph;

  /// No description provided for @secOnThisDay.
  ///
  /// In en, this message translates to:
  /// **'“On this day”'**
  String get secOnThisDay;

  /// No description provided for @secOnThisDayHint.
  ///
  /// In en, this message translates to:
  /// **'Today: what happened a year or a month ago'**
  String get secOnThisDayHint;

  /// No description provided for @secReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Today: a reminder every 7 days'**
  String get secReviewHint;

  /// No description provided for @secSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary growth'**
  String get secSalary;

  /// No description provided for @secSalaryHint.
  ///
  /// In en, this message translates to:
  /// **'Material: salary chart and points'**
  String get secSalaryHint;

  /// No description provided for @secSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps & activity'**
  String get secSteps;

  /// No description provided for @secStepsHint.
  ///
  /// In en, this message translates to:
  /// **'Today: steps tile'**
  String get secStepsHint;

  /// No description provided for @secTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get secTasks;

  /// No description provided for @secTasksHint.
  ///
  /// In en, this message translates to:
  /// **'Today: tasks for the day'**
  String get secTasksHint;

  /// No description provided for @secWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight & BMI'**
  String get secWeight;

  /// No description provided for @secWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Body: weight, BMI, weight goal'**
  String get secWeightHint;

  /// No description provided for @secWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get secWorkouts;

  /// No description provided for @secWorkoutsHint.
  ///
  /// In en, this message translates to:
  /// **'Body: muscle map, set log, metric comparison; Today: recovery'**
  String get secWorkoutsHint;

  /// No description provided for @setLabel.
  ///
  /// In en, this message translates to:
  /// **'{p0} kg × {p1}'**
  String setLabel(Object p0, Object p1);

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get statusActive;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get statusStopped;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// No description provided for @storageCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'The database check after encryption did not finish — changes are not saved. Restart the app; if that does not help, restore your data from a backup (Settings).'**
  String get storageCheckFailed;

  /// No description provided for @storageTooNew.
  ///
  /// In en, this message translates to:
  /// **'The data was saved by a newer version of the app — please update it. Changes are not saved.'**
  String get storageTooNew;

  /// No description provided for @storageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Storage is unavailable — changes are not saved so that no data is overwritten. Restart the app.'**
  String get storageUnavailable;

  /// No description provided for @storageUnavailableShort.
  ///
  /// In en, this message translates to:
  /// **'Storage is unavailable — changes are not saved.'**
  String get storageUnavailableShort;

  /// No description provided for @task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @taskCancelledShort.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get taskCancelledShort;

  /// No description provided for @taskDoneShort.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get taskDoneShort;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'this month'**
  String get thisMonth;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get thisWeek;

  /// No description provided for @timesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 time} other{{n} times}}'**
  String timesCount(int n);

  /// No description provided for @versionBuild.
  ///
  /// In en, this message translates to:
  /// **'{p0} (build {p1})'**
  String versionBuild(Object p0, Object p1);

  /// No description provided for @wasAmount.
  ///
  /// In en, this message translates to:
  /// **'amount {p0}{p1}'**
  String wasAmount(Object p0, Object p1);

  /// No description provided for @wasCategory.
  ///
  /// In en, this message translates to:
  /// **'category “{p0}”'**
  String wasCategory(Object p0);

  /// No description provided for @wasDate.
  ///
  /// In en, this message translates to:
  /// **'date {p0}'**
  String wasDate(Object p0);

  /// No description provided for @wasInNetWorth.
  ///
  /// In en, this message translates to:
  /// **'in net worth'**
  String get wasInNetWorth;

  /// No description provided for @wasNoNote.
  ///
  /// In en, this message translates to:
  /// **'no note'**
  String get wasNoNote;

  /// No description provided for @wasNote.
  ///
  /// In en, this message translates to:
  /// **'note “{p0}”'**
  String wasNote(Object p0);

  /// No description provided for @wasOutOfNetWorth.
  ///
  /// In en, this message translates to:
  /// **'outside net worth'**
  String get wasOutOfNetWorth;

  /// No description provided for @wasPrefix.
  ///
  /// In en, this message translates to:
  /// **'Was: {p0}'**
  String wasPrefix(Object p0);

  /// No description provided for @weekReview.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get weekReview;

  /// No description provided for @workoutEventNote.
  ///
  /// In en, this message translates to:
  /// **'Sets: {p0} · volume {p1} kg (from the workout log)'**
  String workoutEventNote(Object p0, Object p1);

  /// No description provided for @workoutEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout: {p0}'**
  String workoutEventTitle(Object p0);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
