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

  /// No description provided for @aboutCaps.
  ///
  /// In en, this message translates to:
  /// **'ABOUT'**
  String get aboutCaps;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'The account “{p0}” and its balance history ({p1}) will be deleted forever.{p2}'**
  String accountDeleteMsg(Object? p0, Object? p1, Object? p2);

  /// No description provided for @accountDeleteQ.
  ///
  /// In en, this message translates to:
  /// **'Delete the account?'**
  String get accountDeleteQ;

  /// No description provided for @accountKindsHint.
  ///
  /// In en, this message translates to:
  /// **'Deposit, broker, card, cash'**
  String get accountKindsHint;

  /// No description provided for @accountNew.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get accountNew;

  /// No description provided for @accountsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add accounts — net worth will be the sum of their balances, each with its date.'**
  String get accountsEmpty;

  /// No description provided for @activeAndPausedCaps.
  ///
  /// In en, this message translates to:
  /// **'ONGOING AND PAUSED'**
  String get activeAndPausedCaps;

  /// No description provided for @activeCaloriesKcal.
  ///
  /// In en, this message translates to:
  /// **'Active calories (kcal)'**
  String get activeCaloriesKcal;

  /// No description provided for @activitySummary.
  ///
  /// In en, this message translates to:
  /// **'Today\'s activity summary'**
  String get activitySummary;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addLower.
  ///
  /// In en, this message translates to:
  /// **'add'**
  String get addLower;

  /// No description provided for @addSet.
  ///
  /// In en, this message translates to:
  /// **'+ Set'**
  String get addSet;

  /// No description provided for @after.
  ///
  /// In en, this message translates to:
  /// **'AFTER'**
  String get after;

  /// No description provided for @afterBackground.
  ///
  /// In en, this message translates to:
  /// **'After going to the background'**
  String get afterBackground;

  /// No description provided for @afterStarts.
  ///
  /// In en, this message translates to:
  /// **'AFTER\nstarts {p0}'**
  String afterStarts(Object? p0);

  /// No description provided for @afterWeeklyReview.
  ///
  /// In en, this message translates to:
  /// **'after the weekly review'**
  String get afterWeeklyReview;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allMilestones.
  ///
  /// In en, this message translates to:
  /// **'All milestones ({p0})'**
  String allMilestones(Object? p0);

  /// No description provided for @allOnGraph.
  ///
  /// In en, this message translates to:
  /// **'All processes and goals are already on the graph'**
  String get allOnGraph;

  /// No description provided for @allProcesses.
  ///
  /// In en, this message translates to:
  /// **'All processes ({p0})'**
  String allProcesses(Object? p0);

  /// No description provided for @allTasks.
  ///
  /// In en, this message translates to:
  /// **'All tasks'**
  String get allTasks;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @allowNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'If Android does not ask, its notification settings for Catenna will open'**
  String get allowNotificationsHint;

  /// No description provided for @almostDone.
  ///
  /// In en, this message translates to:
  /// **'Almost done'**
  String get almostDone;

  /// No description provided for @almostDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Connect Health Connect so that steps and calories come in automatically, and choose how to start.'**
  String get almostDoneBody;

  /// No description provided for @alreadyLoaded.
  ///
  /// In en, this message translates to:
  /// **'Already loaded earlier — skipped: {p0}'**
  String alreadyLoaded(Object? p0);

  /// No description provided for @amountCur.
  ///
  /// In en, this message translates to:
  /// **'Amount, {p0}'**
  String amountCur(Object? p0);

  /// No description provided for @andAllVersions.
  ///
  /// In en, this message translates to:
  /// **' and all its versions ({p0})'**
  String andAllVersions(Object? p0);

  /// No description provided for @andMore.
  ///
  /// In en, this message translates to:
  /// **'…and {p0} more'**
  String andMore(Object? p0);

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockOffHint.
  ///
  /// In en, this message translates to:
  /// **'Ask for biometrics or PIN on opening'**
  String get appLockOffHint;

  /// No description provided for @appLockOnHint.
  ///
  /// In en, this message translates to:
  /// **'Biometrics or PIN on launch, on return and before exporting data'**
  String get appLockOnHint;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Catenna'**
  String get appTitle;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @approxDays.
  ///
  /// In en, this message translates to:
  /// **'≈ {p0} d'**
  String approxDays(Object? p0);

  /// No description provided for @approxHours.
  ///
  /// In en, this message translates to:
  /// **'≈ {p0} h'**
  String approxHours(Object? p0);

  /// No description provided for @approxMinutes.
  ///
  /// In en, this message translates to:
  /// **'~{p0} min'**
  String approxMinutes(Object? p0);

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @archivedShort.
  ///
  /// In en, this message translates to:
  /// **'archived'**
  String get archivedShort;

  /// No description provided for @archivedSuffix.
  ///
  /// In en, this message translates to:
  /// **' · archived'**
  String get archivedSuffix;

  /// No description provided for @arrangeInCircle.
  ///
  /// In en, this message translates to:
  /// **'Arrange in a circle'**
  String get arrangeInCircle;

  /// No description provided for @atTime.
  ///
  /// In en, this message translates to:
  /// **'at {p0}'**
  String atTime(Object? p0);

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

  /// No description provided for @attentionLine.
  ///
  /// In en, this message translates to:
  /// **'Attention: focused {p0} · in snatches {p1}{p2}'**
  String attentionLine(Object? p0, Object? p1, Object? p2);

  /// No description provided for @attentionMarked.
  ///
  /// In en, this message translates to:
  /// **' (marked in {p0} of {p1} with time)'**
  String attentionMarked(Object? p0, Object? p1);

  /// No description provided for @authFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm it is you'**
  String get authFailedShort;

  /// No description provided for @autoBackupIntro.
  ///
  /// In en, this message translates to:
  /// **'The data is stored only on the phone. Automatic backup puts an encrypted copy into a folder you choose, at the interval you choose. A cloud folder works if the system folder picker shows it. The last {p0} backups are kept.'**
  String autoBackupIntro(Object? p0);

  /// No description provided for @autoByMetric.
  ///
  /// In en, this message translates to:
  /// **'checked automatically by the metric'**
  String get autoByMetric;

  /// No description provided for @autoCanBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Can be left empty for an automatic one'**
  String get autoCanBeEmpty;

  /// No description provided for @autoIncome.
  ///
  /// In en, this message translates to:
  /// **'Auto: monthly income ≥'**
  String get autoIncome;

  /// No description provided for @autoNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Auto: net worth ≥'**
  String get autoNetWorth;

  /// No description provided for @autoOneRm.
  ///
  /// In en, this message translates to:
  /// **'Auto: estimated 1RM ≥'**
  String get autoOneRm;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @back2.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back2;

  /// No description provided for @backLower.
  ///
  /// In en, this message translates to:
  /// **'back'**
  String get backLower;

  /// No description provided for @backingUp.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get backingUp;

  /// No description provided for @backupBadHeader.
  ///
  /// In en, this message translates to:
  /// **'The backup header is damaged'**
  String get backupBadHeader;

  /// No description provided for @backupCaps.
  ///
  /// In en, this message translates to:
  /// **'BACKUP'**
  String get backupCaps;

  /// No description provided for @backupDestination.
  ///
  /// In en, this message translates to:
  /// **'Where to'**
  String get backupDestination;

  /// No description provided for @backupEncrypted.
  ///
  /// In en, this message translates to:
  /// **'The backup is encrypted'**
  String get backupEncrypted;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In en, this message translates to:
  /// **'To a file or the clipboard, with or without a password'**
  String get backupExportHint;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup failed'**
  String get backupFailed;

  /// No description provided for @backupFileSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup “{p0}” saved'**
  String backupFileSaved(Object? p0);

  /// No description provided for @backupFileSavedEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup “{p0}” saved. Do not forget the password — it cannot be recovered'**
  String backupFileSavedEncrypted(Object? p0);

  /// No description provided for @backupFolder.
  ///
  /// In en, this message translates to:
  /// **'Backup folder'**
  String get backupFolder;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get backupImport;

  /// No description provided for @backupNoFolderAccess.
  ///
  /// In en, this message translates to:
  /// **'no access to the folder “{p0}” — choose it again'**
  String backupNoFolderAccess(Object? p0);

  /// No description provided for @backupNoPassword.
  ///
  /// In en, this message translates to:
  /// **'backup password not found — set it again'**
  String get backupNoPassword;

  /// No description provided for @backupNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The backup was written, but the folder did not confirm it in full — previous backups are kept. Check the folder and free space.'**
  String get backupNotConfirmed;

  /// No description provided for @backupNotEncrypted.
  ///
  /// In en, this message translates to:
  /// **'This is not an encrypted Catenna backup'**
  String get backupNotEncrypted;

  /// No description provided for @backupNotWritten.
  ///
  /// In en, this message translates to:
  /// **'Backup not written: {p0}'**
  String backupNotWritten(Object? p0);

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @backupOtherVersion.
  ///
  /// In en, this message translates to:
  /// **'The backup was created by another version of the app'**
  String get backupOtherVersion;

  /// No description provided for @backupPartialData.
  ///
  /// In en, this message translates to:
  /// **'the data was not read completely — no backup made, earlier backups are kept'**
  String get backupPartialData;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPassword;

  /// No description provided for @backupPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPasswordShort;

  /// No description provided for @backupReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the backup — the data was not changed'**
  String get backupReadFailed;

  /// No description provided for @backupSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the backup file'**
  String get backupSaveFailed;

  /// No description provided for @backupToClipboard.
  ///
  /// In en, this message translates to:
  /// **'To the clipboard'**
  String get backupToClipboard;

  /// No description provided for @backupToFile.
  ///
  /// In en, this message translates to:
  /// **'To a file (recommended)'**
  String get backupToFile;

  /// No description provided for @backupTooBigForClipboard.
  ///
  /// In en, this message translates to:
  /// **'The backup does not fit in the clipboard — save it to a file'**
  String get backupTooBigForClipboard;

  /// No description provided for @backupWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'backup not written: {p0}'**
  String backupWriteFailed(Object? p0);

  /// No description provided for @backupWritten.
  ///
  /// In en, this message translates to:
  /// **'Backup written: {p0}'**
  String backupWritten(Object? p0);

  /// No description provided for @backupWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password or the backup is damaged'**
  String get backupWrongPassword;

  /// No description provided for @backupsFolderDefault.
  ///
  /// In en, this message translates to:
  /// **'backups'**
  String get backupsFolderDefault;

  /// No description provided for @balanceCaps.
  ///
  /// In en, this message translates to:
  /// **'BALANCE'**
  String get balanceCaps;

  /// No description provided for @balanceNowCur.
  ///
  /// In en, this message translates to:
  /// **'Balance now, {p0}'**
  String balanceNowCur(Object? p0);

  /// No description provided for @barLengthTime.
  ///
  /// In en, this message translates to:
  /// **'Bar length — the time specified.'**
  String get barLengthTime;

  /// No description provided for @before.
  ///
  /// In en, this message translates to:
  /// **'BEFORE'**
  String get before;

  /// No description provided for @bestHighest.
  ///
  /// In en, this message translates to:
  /// **'highest'**
  String get bestHighest;

  /// No description provided for @bestMonth.
  ///
  /// In en, this message translates to:
  /// **'best month'**
  String get bestMonth;

  /// No description provided for @bestRecord.
  ///
  /// In en, this message translates to:
  /// **'record'**
  String get bestRecord;

  /// No description provided for @bestVolumeDay.
  ///
  /// In en, this message translates to:
  /// **' •  best day by volume: {p0} kg ({p1})'**
  String bestVolumeDay(Object? p0, Object? p1);

  /// No description provided for @bill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get bill;

  /// No description provided for @billAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'Empty — the amount differs each time'**
  String get billAmountHelp;

  /// No description provided for @billDeadlines.
  ///
  /// In en, this message translates to:
  /// **'Bill due dates'**
  String get billDeadlines;

  /// No description provided for @billDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'“{p0}” and its payment history will be deleted. The expense transactions stay in the log. To simply stop paying it — “Archive”.'**
  String billDeleteMsg(Object? p0);

  /// No description provided for @billDeleteQ.
  ///
  /// In en, this message translates to:
  /// **'Delete the bill?'**
  String get billDeleteQ;

  /// No description provided for @billMonthly.
  ///
  /// In en, this message translates to:
  /// **'every month'**
  String get billMonthly;

  /// No description provided for @billNew.
  ///
  /// In en, this message translates to:
  /// **'New bill'**
  String get billNew;

  /// No description provided for @billNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due date'**
  String get billNextDue;

  /// No description provided for @billNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Bill not saved: check the data'**
  String get billNotSaved;

  /// No description provided for @billOnce.
  ///
  /// In en, this message translates to:
  /// **'once'**
  String get billOnce;

  /// No description provided for @billPaidLine.
  ///
  /// In en, this message translates to:
  /// **'{p0}: due {p1} paid{p2}'**
  String billPaidLine(Object? p0, Object? p1, Object? p2);

  /// No description provided for @billPaidTxSuffix.
  ///
  /// In en, this message translates to:
  /// **' · transaction {p0}'**
  String billPaidTxSuffix(Object? p0);

  /// No description provided for @billPayAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'Empty — mark as paid without a transaction'**
  String get billPayAmountHelp;

  /// No description provided for @billPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment: {p0}'**
  String billPayment(Object? p0);

  /// No description provided for @billTitleHelp.
  ///
  /// In en, this message translates to:
  /// **'For example, internet, rent, insurance'**
  String get billTitleHelp;

  /// No description provided for @billTxNote.
  ///
  /// In en, this message translates to:
  /// **'Bill: {p0}'**
  String billTxNote(Object? p0);

  /// No description provided for @billUndoLastPayment.
  ///
  /// In en, this message translates to:
  /// **'Undo last payment'**
  String get billUndoLastPayment;

  /// No description provided for @billUndoPayment.
  ///
  /// In en, this message translates to:
  /// **'Undo payment'**
  String get billUndoPayment;

  /// No description provided for @billUndoPaymentMsg.
  ///
  /// In en, this message translates to:
  /// **'The payment record and the transaction it created will be deleted.'**
  String get billUndoPaymentMsg;

  /// No description provided for @billUndoPaymentQ.
  ///
  /// In en, this message translates to:
  /// **'Undo the last payment?'**
  String get billUndoPaymentQ;

  /// No description provided for @billYearly.
  ///
  /// In en, this message translates to:
  /// **'every year'**
  String get billYearly;

  /// No description provided for @billsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bills. Add what you pay regularly: internet, rent, insurance, subscriptions.'**
  String get billsEmpty;

  /// No description provided for @billsHint.
  ///
  /// In en, this message translates to:
  /// **'Internet, rent, insurance — due date and amount in front of you'**
  String get billsHint;

  /// No description provided for @bmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get bmi;

  /// No description provided for @bmiCaveat.
  ///
  /// In en, this message translates to:
  /// **'Does not account for muscle and fat — a rough guideline'**
  String get bmiCaveat;

  /// No description provided for @bmiLine.
  ///
  /// In en, this message translates to:
  /// **'{p0} · height {p1} cm'**
  String bmiLine(Object? p0, Object? p1);

  /// No description provided for @bmiMeasuredOn.
  ///
  /// In en, this message translates to:
  /// **'Weight measured {p0}'**
  String bmiMeasuredOn(Object? p0);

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

  /// No description provided for @bodySectionsHidden.
  ///
  /// In en, this message translates to:
  /// **'The “Weight & BMI” and “Workouts” sections are hidden. Turn them on in Settings, “Sections”. Body events and processes are still in “Events” and the Chronicle.'**
  String get bodySectionsHidden;

  /// No description provided for @bodySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weight, recovery, workouts'**
  String get bodySubtitle;

  /// No description provided for @buildDev.
  ///
  /// In en, this message translates to:
  /// **'development build'**
  String get buildDev;

  /// No description provided for @buildFromProcesses.
  ///
  /// In en, this message translates to:
  /// **'Build from processes and goals'**
  String get buildFromProcesses;

  /// No description provided for @byDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get byDays;

  /// No description provided for @byDimensionCaps.
  ///
  /// In en, this message translates to:
  /// **'BY DIMENSION'**
  String get byDimensionCaps;

  /// No description provided for @byPlan.
  ///
  /// In en, this message translates to:
  /// **'by plan'**
  String get byPlan;

  /// No description provided for @byProcessCaps.
  ///
  /// In en, this message translates to:
  /// **'BY PROCESS'**
  String get byProcessCaps;

  /// No description provided for @byWeeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get byWeeks;

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get calories;

  /// No description provided for @canBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Can be left empty'**
  String get canBeEmpty;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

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

  /// No description provided for @catTransferIn.
  ///
  /// In en, this message translates to:
  /// **'Own transfer: in'**
  String get catTransferIn;

  /// No description provided for @catTransferOut.
  ///
  /// In en, this message translates to:
  /// **'Own transfer: out'**
  String get catTransferOut;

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

  /// No description provided for @categoriesAndRules.
  ///
  /// In en, this message translates to:
  /// **'Categories and rules'**
  String get categoriesAndRules;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'category deleted'**
  String get categoryDeleted;

  /// No description provided for @categoryEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Category…'**
  String get categoryEllipsis;

  /// No description provided for @categoryExists.
  ///
  /// In en, this message translates to:
  /// **'Not saved: this category already exists'**
  String get categoryExists;

  /// No description provided for @categoryFixLater.
  ///
  /// In en, this message translates to:
  /// **'The category of each transaction can be corrected later in the transaction log.'**
  String get categoryFixLater;

  /// No description provided for @categoryLine.
  ///
  /// In en, this message translates to:
  /// **'{p0} · transactions {p1}{p2}'**
  String categoryLine(Object? p0, Object? p1, Object? p2);

  /// No description provided for @categoryNew.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryNew;

  /// No description provided for @catennaLocked.
  ///
  /// In en, this message translates to:
  /// **'Catenna is locked'**
  String get catennaLocked;

  /// No description provided for @chainLeadsTo.
  ///
  /// In en, this message translates to:
  /// **'Through the chain of links it leads to {p0}: {p1}{p2}'**
  String chainLeadsTo(Object? p0, Object? p1, Object? p2);

  /// No description provided for @changeNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Change net worth'**
  String get changeNetWorth;

  /// No description provided for @changeNetWorthHint.
  ///
  /// In en, this message translates to:
  /// **'Usually off: past spending is already reflected in the net worth you entered'**
  String get changeNetWorthHint;

  /// No description provided for @chartSummary.
  ///
  /// In en, this message translates to:
  /// **'points: {p0}; first {p1}, last {p2}, lowest {p3}, highest {p4}'**
  String chartSummary(
      Object? p0, Object? p1, Object? p2, Object? p3, Object? p4);

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Day check-in'**
  String get checkIn;

  /// No description provided for @checkinEditsSuffix.
  ///
  /// In en, this message translates to:
  /// **' · edits: {p0}, last {p1}'**
  String checkinEditsSuffix(Object? p0, Object? p1);

  /// No description provided for @checkinNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Check-in not saved: check the tags and the date'**
  String get checkinNotSaved;

  /// No description provided for @checkinNoteHint.
  ///
  /// In en, this message translates to:
  /// **'One line about the day — optional'**
  String get checkinNoteHint;

  /// No description provided for @checkinRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded {p0} {p1}{p2}. An edit is saved as a new version.'**
  String checkinRecorded(Object? p0, Object? p1, Object? p2);

  /// No description provided for @checkinScaleHint.
  ///
  /// In en, this message translates to:
  /// **'1 — hard, 3 — ordinary, 5 — great'**
  String get checkinScaleHint;

  /// No description provided for @checkinsOf.
  ///
  /// In en, this message translates to:
  /// **'Day check-ins · {p0} of {p1}'**
  String checkinsOf(Object? p0, Object? p1);

  /// No description provided for @checkpointAdd.
  ///
  /// In en, this message translates to:
  /// **'Add checkpoint'**
  String get checkpointAdd;

  /// No description provided for @checkpointDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete checkpoint'**
  String get checkpointDelete;

  /// No description provided for @checkpointNew.
  ///
  /// In en, this message translates to:
  /// **'New checkpoint'**
  String get checkpointNew;

  /// No description provided for @checkpoints.
  ///
  /// In en, this message translates to:
  /// **'Checkpoints'**
  String get checkpoints;

  /// No description provided for @checkpointsOf.
  ///
  /// In en, this message translates to:
  /// **'checkpoints {p0} of {p1}'**
  String checkpointsOf(Object? p0, Object? p1);

  /// No description provided for @chooseDateAmount.
  ///
  /// In en, this message translates to:
  /// **'Choose the date and amount columns.'**
  String get chooseDateAmount;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get chooseFile;

  /// No description provided for @chooseFolderAndPassword.
  ///
  /// In en, this message translates to:
  /// **'First choose a folder and set a password'**
  String get chooseFolderAndPassword;

  /// No description provided for @chosen.
  ///
  /// In en, this message translates to:
  /// **'chosen'**
  String get chosen;

  /// No description provided for @chronGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal “{p0}”'**
  String chronGoal(Object? p0);

  /// No description provided for @chronProcessStarted.
  ///
  /// In en, this message translates to:
  /// **'Process started'**
  String get chronProcessStarted;

  /// No description provided for @chronProcessStatus.
  ///
  /// In en, this message translates to:
  /// **'Process {p0}'**
  String chronProcessStatus(Object? p0);

  /// No description provided for @chronicle.
  ///
  /// In en, this message translates to:
  /// **'Chronicle'**
  String get chronicle;

  /// No description provided for @chronicleEmpty.
  ///
  /// In en, this message translates to:
  /// **'The chronicle is empty for now. It builds itself: from events, processes, goals and the state of each day.'**
  String get chronicleEmpty;

  /// No description provided for @chronicleMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Chronicle (Markdown)'**
  String get chronicleMarkdown;

  /// No description provided for @chronicleMarkdownHint.
  ///
  /// In en, this message translates to:
  /// **'Text: months, days, events and notes'**
  String get chronicleMarkdownHint;

  /// No description provided for @cleanStart.
  ///
  /// In en, this message translates to:
  /// **'Clean start'**
  String get cleanStart;

  /// No description provided for @cleanStartBody.
  ///
  /// In en, this message translates to:
  /// **'Everything starts from zero — you fill in only what you need.'**
  String get cleanStartBody;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'The clipboard is empty: copy the statement text (CSV)'**
  String get clipboardEmpty;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @closedGoals.
  ///
  /// In en, this message translates to:
  /// **'Closed goals ({p0})'**
  String closedGoals(Object? p0);

  /// No description provided for @closedOn.
  ///
  /// In en, this message translates to:
  /// **'closed {p0}'**
  String closedOn(Object? p0);

  /// No description provided for @columnAmountSigned.
  ///
  /// In en, this message translates to:
  /// **'Amount (±)'**
  String get columnAmountSigned;

  /// No description provided for @columnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get columnDate;

  /// No description provided for @columnDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get columnDescription;

  /// No description provided for @columnIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get columnIncoming;

  /// No description provided for @columnN.
  ///
  /// In en, this message translates to:
  /// **'column {p0}'**
  String columnN(Object? p0);

  /// No description provided for @columnOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get columnOutgoing;

  /// No description provided for @columnsCaps.
  ///
  /// In en, this message translates to:
  /// **'COLUMNS'**
  String get columnsCaps;

  /// No description provided for @columnsRecognized.
  ///
  /// In en, this message translates to:
  /// **'Recognized by their names — correct them if needed.'**
  String get columnsRecognized;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @conclusionHint.
  ///
  /// In en, this message translates to:
  /// **'What did you notice? Keep going, drop it, change it?'**
  String get conclusionHint;

  /// No description provided for @conclusionSaved.
  ///
  /// In en, this message translates to:
  /// **'Conclusion saved'**
  String get conclusionSaved;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmIdentity.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity to continue'**
  String get confirmIdentity;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @connectAction.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectAction;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'{p0} — in the clipboard. Paste it into a file or a spreadsheet'**
  String copiedToClipboard(Object? p0);

  /// No description provided for @copyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy {p0} to the clipboard'**
  String copyFailed(Object? p0);

  /// No description provided for @copyFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Restore from clipboard'**
  String get copyFromClipboard;

  /// No description provided for @copyFromClipboardHint.
  ///
  /// In en, this message translates to:
  /// **'Plain or encrypted; replaces all data'**
  String get copyFromClipboardHint;

  /// No description provided for @correctNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Correct (new version)'**
  String get correctNewVersion;

  /// No description provided for @countInNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Count in net worth'**
  String get countInNetWorth;

  /// No description provided for @countedEventsCaps.
  ///
  /// In en, this message translates to:
  /// **'COUNTED: {n, plural, =1{1 EVENT} other{{n} EVENTS}}'**
  String countedEventsCaps(int n);

  /// No description provided for @cpIncome.
  ///
  /// In en, this message translates to:
  /// **'Income ≥ {p0} / month'**
  String cpIncome(Object? p0);

  /// No description provided for @cpNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth ≥ {p0}'**
  String cpNetWorth(Object? p0);

  /// No description provided for @cpOneRm.
  ///
  /// In en, this message translates to:
  /// **'Estimated 1RM “{p0}” ≥ {p1} kg'**
  String cpOneRm(Object? p0, Object? p1);

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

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

  /// No description provided for @csvTransfer.
  ///
  /// In en, this message translates to:
  /// **'transfer'**
  String get csvTransfer;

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

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyChanged.
  ///
  /// In en, this message translates to:
  /// **'The symbol changed to {p0}. Amounts are not converted — the app does not know the exchange rate.'**
  String currencyChanged(Object? p0);

  /// No description provided for @currencyLine.
  ///
  /// In en, this message translates to:
  /// **'{p0} — {p1} (symbol only)'**
  String currencyLine(Object? p0, Object? p1);

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'daily'**
  String get daily;

  /// No description provided for @dailyGoals.
  ///
  /// In en, this message translates to:
  /// **'Daily goals'**
  String get dailyGoals;

  /// No description provided for @dailyGoalsBody.
  ///
  /// In en, this message translates to:
  /// **'They are shown on the main screen next to steps and protein.'**
  String get dailyGoalsBody;

  /// No description provided for @dailyGoalsCaps.
  ///
  /// In en, this message translates to:
  /// **'DAILY GOALS'**
  String get dailyGoalsCaps;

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

  /// No description provided for @damagedProblem.
  ///
  /// In en, this message translates to:
  /// **'Damaged: {p0}. Changes are not saved so that the real data is not overwritten. Restore it from a backup (Settings).'**
  String damagedProblem(Object? p0);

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

  /// No description provided for @dataCaps.
  ///
  /// In en, this message translates to:
  /// **'DATA'**
  String get dataCaps;

  /// No description provided for @dataFormat.
  ///
  /// In en, this message translates to:
  /// **'Data format'**
  String get dataFormat;

  /// No description provided for @dataFormatLine.
  ///
  /// In en, this message translates to:
  /// **'JSON v{p0} • SQLite storage'**
  String dataFormatLine(Object? p0);

  /// No description provided for @dataOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'The data is only on this phone. Set up automatic backup — it takes a couple of minutes'**
  String get dataOnlyHere;

  /// No description provided for @dataReset.
  ///
  /// In en, this message translates to:
  /// **'Data reset'**
  String get dataReset;

  /// No description provided for @dateDayFirst.
  ///
  /// In en, this message translates to:
  /// **'day, month (31/12)'**
  String get dateDayFirst;

  /// No description provided for @dateMonthFirst.
  ///
  /// In en, this message translates to:
  /// **'month, day (12/31)'**
  String get dateMonthFirst;

  /// No description provided for @dateOrder.
  ///
  /// In en, this message translates to:
  /// **'Date order'**
  String get dateOrder;

  /// No description provided for @dataRestored.
  ///
  /// In en, this message translates to:
  /// **'Data restored'**
  String get dataRestored;

  /// No description provided for @dateEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Date…'**
  String get dateEllipsis;

  /// No description provided for @datesCaption.
  ///
  /// In en, this message translates to:
  /// **'DATES'**
  String get datesCaption;

  /// No description provided for @dayChecked.
  ///
  /// In en, this message translates to:
  /// **'Day checked in'**
  String get dayChecked;

  /// No description provided for @dayHealth.
  ///
  /// In en, this message translates to:
  /// **'Today\'s health'**
  String get dayHealth;

  /// No description provided for @dayOfDays.
  ///
  /// In en, this message translates to:
  /// **'day {p0} of {p1}'**
  String dayOfDays(Object? p0, Object? p1);

  /// No description provided for @dayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day of month (1–31)'**
  String get dayOfMonth;

  /// No description provided for @dayRatingLine.
  ///
  /// In en, this message translates to:
  /// **'{p0}: {p1} of {p2}'**
  String dayRatingLine(Object? p0, Object? p1, Object? p2);

  /// No description provided for @dayRatingOf.
  ///
  /// In en, this message translates to:
  /// **'day {p0} of {p1}'**
  String dayRatingOf(Object? p0, Object? p1);

  /// No description provided for @days28.
  ///
  /// In en, this message translates to:
  /// **'DAYS / 28'**
  String get days28;

  /// No description provided for @days2Ago.
  ///
  /// In en, this message translates to:
  /// **'2 days ago'**
  String get days2Ago;

  /// No description provided for @days3Ago.
  ///
  /// In en, this message translates to:
  /// **'3 days ago'**
  String get days3Ago;

  /// No description provided for @days4Ago.
  ///
  /// In en, this message translates to:
  /// **'4 days ago'**
  String get days4Ago;

  /// No description provided for @days5Ago.
  ///
  /// In en, this message translates to:
  /// **'5 days ago'**
  String get days5Ago;

  /// No description provided for @days6Ago.
  ///
  /// In en, this message translates to:
  /// **'6 days ago'**
  String get days6Ago;

  /// No description provided for @days7Short.
  ///
  /// In en, this message translates to:
  /// **'7 d'**
  String get days7Short;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, =1{1 day ago} other{{p0} days ago}}'**
  String daysAgo(int p0);

  /// No description provided for @daysAgoParen.
  ///
  /// In en, this message translates to:
  /// **' ({p0, plural, =1{1 day ago} other{{p0} days ago}})'**
  String daysAgoParen(int p0);

  /// No description provided for @daysLeftDate.
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, =1{1 day left} other{{p0} days left}} • {p1}'**
  String daysLeftDate(int p0, Object? p1);

  /// No description provided for @daysRated.
  ///
  /// In en, this message translates to:
  /// **'days rated: {p0} of {p1}'**
  String daysRated(Object? p0, Object? p1);

  /// No description provided for @daysWithData.
  ///
  /// In en, this message translates to:
  /// **'days with data: {p0} of {p1}'**
  String daysWithData(Object? p0, Object? p1);

  /// No description provided for @daysWithEvents.
  ///
  /// In en, this message translates to:
  /// **'days with events: {p0} of {p1}'**
  String daysWithEvents(Object? p0, Object? p1);

  /// No description provided for @dbEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Database encrypted'**
  String get dbEncrypted;

  /// No description provided for @deadlineOn.
  ///
  /// In en, this message translates to:
  /// **'Deadline: {p0}'**
  String deadlineOn(Object? p0);

  /// No description provided for @deadlineToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get deadlineToday;

  /// No description provided for @debtMinusHint.
  ///
  /// In en, this message translates to:
  /// **'Debt — with a minus sign'**
  String get debtMinusHint;

  /// No description provided for @decrypt.
  ///
  /// In en, this message translates to:
  /// **'Remove encryption'**
  String get decrypt;

  /// No description provided for @decryptAndReplace.
  ///
  /// In en, this message translates to:
  /// **'Decrypt and replace the data'**
  String get decryptAndReplace;

  /// No description provided for @decryptDbMsg.
  ///
  /// In en, this message translates to:
  /// **'The data will again be stored on the device unencrypted. This takes a few seconds.'**
  String get decryptDbMsg;

  /// No description provided for @decryptDbQ.
  ///
  /// In en, this message translates to:
  /// **'Remove encryption?'**
  String get decryptDbQ;

  /// No description provided for @decrypting.
  ///
  /// In en, this message translates to:
  /// **'Removing encryption…'**
  String get decrypting;

  /// No description provided for @decryptingProgress.
  ///
  /// In en, this message translates to:
  /// **'Decrypting…'**
  String get decryptingProgress;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAndStartOver.
  ///
  /// In en, this message translates to:
  /// **'Delete and start over'**
  String get deleteAndStartOver;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteForever;

  /// No description provided for @deleteForeverQ.
  ///
  /// In en, this message translates to:
  /// **'Delete forever?'**
  String get deleteForeverQ;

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

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @detailsContext.
  ///
  /// In en, this message translates to:
  /// **'Details, context'**
  String get detailsContext;

  /// No description provided for @diagnosticLog.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic log'**
  String get diagnosticLog;

  /// No description provided for @diagnosticLogHint.
  ///
  /// In en, this message translates to:
  /// **'Entries: {p0} · deviations {p1} · failures {p2}'**
  String diagnosticLogHint(Object? p0, Object? p1, Object? p2);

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

  /// No description provided for @dimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get dimensions;

  /// No description provided for @dimensionsCaps.
  ///
  /// In en, this message translates to:
  /// **'DIMENSIONS'**
  String get dimensionsCaps;

  /// No description provided for @dimensionsDefault.
  ///
  /// In en, this message translates to:
  /// **'Dimensions (by default — from the process or goal)'**
  String get dimensionsDefault;

  /// No description provided for @directViaProcesses.
  ///
  /// In en, this message translates to:
  /// **' (directly {p0}, via processes {p1})'**
  String directViaProcesses(Object? p0, Object? p1);

  /// No description provided for @disableAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Turn off automatic backup'**
  String get disableAutoBackup;

  /// No description provided for @disableAutoBackupMsg.
  ///
  /// In en, this message translates to:
  /// **'The app will forget the folder and the backup password. Backups already made stay in the folder.'**
  String get disableAutoBackupMsg;

  /// No description provided for @disableAutoBackupQ.
  ///
  /// In en, this message translates to:
  /// **'Turn off automatic backup?'**
  String get disableAutoBackupQ;

  /// No description provided for @disableSync.
  ///
  /// In en, this message translates to:
  /// **'Turn off sync'**
  String get disableSync;

  /// No description provided for @doesNotFit.
  ///
  /// In en, this message translates to:
  /// **'Does not fit in the log: {p0} free'**
  String doesNotFit(Object? p0);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @doneOn.
  ///
  /// In en, this message translates to:
  /// **'done {p0}'**
  String doneOn(Object? p0);

  /// No description provided for @doneThisWeekCaps.
  ///
  /// In en, this message translates to:
  /// **'DONE THIS WEEK'**
  String get doneThisWeekCaps;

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

  /// No description provided for @duplicatesN.
  ///
  /// In en, this message translates to:
  /// **'duplicates {p0}'**
  String duplicatesN(Object? p0);

  /// No description provided for @eachOnNewLine.
  ///
  /// In en, this message translates to:
  /// **'Each on a new line'**
  String get eachOnNewLine;

  /// No description provided for @eachPointDay.
  ///
  /// In en, this message translates to:
  /// **'Each point is one day with data'**
  String get eachPointDay;

  /// No description provided for @earlierMonths.
  ///
  /// In en, this message translates to:
  /// **'Earlier (months left: {p0})'**
  String earlierMonths(Object? p0);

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

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editDescription.
  ///
  /// In en, this message translates to:
  /// **'Edit description'**
  String get editDescription;

  /// No description provided for @editNetWorthIncome.
  ///
  /// In en, this message translates to:
  /// **'Edit net worth and income'**
  String get editNetWorthIncome;

  /// No description provided for @editedOn.
  ///
  /// In en, this message translates to:
  /// **'edited {p0}'**
  String editedOn(Object? p0);

  /// No description provided for @editsList.
  ///
  /// In en, this message translates to:
  /// **'Edits:\n{p0}'**
  String editsList(Object? p0);

  /// No description provided for @emptyNoDeadline.
  ///
  /// In en, this message translates to:
  /// **'Empty — no deadline'**
  String get emptyNoDeadline;

  /// No description provided for @emptyNoLimit.
  ///
  /// In en, this message translates to:
  /// **'Empty — no limit'**
  String get emptyNoLimit;

  /// No description provided for @emptyNotSet.
  ///
  /// In en, this message translates to:
  /// **'Empty — not set'**
  String get emptyNotSet;

  /// No description provided for @emptyNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Empty — not specified'**
  String get emptyNotSpecified;

  /// No description provided for @emptyNoGoal.
  ///
  /// In en, this message translates to:
  /// **'Empty — no goal'**
  String get emptyNoGoal;

  /// No description provided for @encChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change encryption. The data was not changed.'**
  String get encChangeFailed;

  /// No description provided for @encChangeFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Could not change encryption'**
  String get encChangeFailedShort;

  /// No description provided for @encUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Database encryption is not available on this device'**
  String get encUnavailable;

  /// No description provided for @encrypt.
  ///
  /// In en, this message translates to:
  /// **'Encrypt'**
  String get encrypt;

  /// No description provided for @encryptAlsoMsg.
  ///
  /// In en, this message translates to:
  /// **'The lock closes the app screen, not the data itself: whoever gets at the phone files (root, memory extraction) can read the database. Encryption protects against that as well. The key lives only on this phone — if it is lost, the data can be restored only from a backup, so turn on automatic backups. This takes a few seconds.'**
  String get encryptAlsoMsg;

  /// No description provided for @encryptAlsoQ.
  ///
  /// In en, this message translates to:
  /// **'Encrypt the data too?'**
  String get encryptAlsoQ;

  /// No description provided for @encryptBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not encrypt the backup'**
  String get encryptBackupFailed;

  /// No description provided for @encryptDb.
  ///
  /// In en, this message translates to:
  /// **'Encrypt the database'**
  String get encryptDb;

  /// No description provided for @encryptDbMsg.
  ///
  /// In en, this message translates to:
  /// **'The data on the device will be encrypted with a key from secure storage (Android Keystore). If you clear the app data or move it to another phone without a backup, the encrypted data cannot be recovered. Export a backup first. This takes a few seconds.'**
  String get encryptDbMsg;

  /// No description provided for @encryptDbQ.
  ///
  /// In en, this message translates to:
  /// **'Encrypt the database?'**
  String get encryptDbQ;

  /// No description provided for @encryptOffHint.
  ///
  /// In en, this message translates to:
  /// **'Off: the data is stored unencrypted'**
  String get encryptOffHint;

  /// No description provided for @encryptOnHint.
  ///
  /// In en, this message translates to:
  /// **'On: the data on the device is encrypted'**
  String get encryptOnHint;

  /// No description provided for @encryptWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Encrypt with a password (recommended)'**
  String get encryptWithPassword;

  /// No description provided for @encryptedBackupCopied.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup copied. Do not forget the password — it cannot be recovered'**
  String get encryptedBackupCopied;

  /// No description provided for @encrypting.
  ///
  /// In en, this message translates to:
  /// **'Encrypting data…'**
  String get encrypting;

  /// No description provided for @encryptingBackup.
  ///
  /// In en, this message translates to:
  /// **'Encrypting the backup…'**
  String get encryptingBackup;

  /// No description provided for @encryptionRemoved.
  ///
  /// In en, this message translates to:
  /// **'Encryption removed'**
  String get encryptionRemoved;

  /// No description provided for @endToday.
  ///
  /// In en, this message translates to:
  /// **'End today'**
  String get endToday;

  /// No description provided for @endedOn.
  ///
  /// In en, this message translates to:
  /// **'ended {p0}'**
  String endedOn(Object? p0);

  /// No description provided for @energyHelp.
  ///
  /// In en, this message translates to:
  /// **'Energy — your estimate of how much effort it took (1 — almost none, 5 — everything)'**
  String get energyHelp;

  /// No description provided for @energyLine.
  ///
  /// In en, this message translates to:
  /// **'Energy: {p0}'**
  String energyLine(Object? p0);

  /// No description provided for @energyValue.
  ///
  /// In en, this message translates to:
  /// **'energy {p0}/5'**
  String energyValue(Object? p0);

  /// No description provided for @energyCount.
  ///
  /// In en, this message translates to:
  /// **'{p0} — {p1} ev.'**
  String energyCount(Object? p0, Object? p1);

  /// No description provided for @energyLower.
  ///
  /// In en, this message translates to:
  /// **'energy {p0}'**
  String energyLower(Object? p0);

  /// No description provided for @enterHeight.
  ///
  /// In en, this message translates to:
  /// **'Enter your height'**
  String get enterHeight;

  /// No description provided for @enterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get enterManually;

  /// No description provided for @entityDeleted.
  ///
  /// In en, this message translates to:
  /// **'This entry no longer exists — the node keeps its last name'**
  String get entityDeleted;

  /// No description provided for @entityEventsResources.
  ///
  /// In en, this message translates to:
  /// **'{p0}: events and resources'**
  String entityEventsResources(Object? p0);

  /// No description provided for @errorShort.
  ///
  /// In en, this message translates to:
  /// **'error'**
  String get errorShort;

  /// No description provided for @est1rm.
  ///
  /// In en, this message translates to:
  /// **'Estimated 1RM'**
  String get est1rm;

  /// No description provided for @est1rmCaps.
  ///
  /// In en, this message translates to:
  /// **'ESTIMATED 1RM • {p0}'**
  String est1rmCaps(Object? p0);

  /// No description provided for @est1rmChart.
  ///
  /// In en, this message translates to:
  /// **'Estimated 1RM, kg: {p0}'**
  String est1rmChart(Object? p0);

  /// No description provided for @est1rmLine.
  ///
  /// In en, this message translates to:
  /// **'est. 1RM {p0} · {p1}'**
  String est1rmLine(Object? p0, Object? p1);

  /// No description provided for @exportNotRead.
  ///
  /// In en, this message translates to:
  /// **'Your data was not read, so the file would be empty. Restart the app.'**
  String get exportNotRead;

  /// No description provided for @exportPartialAction.
  ///
  /// In en, this message translates to:
  /// **'Save the incomplete file'**
  String get exportPartialAction;

  /// No description provided for @exportPartialMsg.
  ///
  /// In en, this message translates to:
  /// **'Some records are damaged and will not be in the file. Keep your earlier full backups.'**
  String get exportPartialMsg;

  /// No description provided for @exportPartialQ.
  ///
  /// In en, this message translates to:
  /// **'Your data was read only in part'**
  String get exportPartialQ;

  /// No description provided for @lockConfirmReplace.
  ///
  /// In en, this message translates to:
  /// **'Confirm to replace or erase your data'**
  String get lockConfirmReplace;

  /// No description provided for @lockNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The setting was not saved. Check the free space and try again.'**
  String get lockNotSaved;

  /// No description provided for @progressionLine.
  ///
  /// In en, this message translates to:
  /// **'{p0} → {p1}: {p2} → {p3}'**
  String progressionLine(Object? p0, Object? p1, Object? p2, Object? p3);

  /// No description provided for @event.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get event;

  /// No description provided for @eventDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'The event “{p0}”{p1} will be deleted permanently. To simply remove it from the current picture, use “Void”.'**
  String eventDeleteMsg(Object? p0, Object? p1);

  /// No description provided for @eventKind.
  ///
  /// In en, this message translates to:
  /// **'Event kind'**
  String get eventKind;

  /// No description provided for @eventNew.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get eventNew;

  /// No description provided for @eventNewVersion.
  ///
  /// In en, this message translates to:
  /// **'New version of the event'**
  String get eventNewVersion;

  /// No description provided for @eventNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Could not record the event'**
  String get eventNotRecorded;

  /// No description provided for @eventNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Event not saved: check the data'**
  String get eventNotSaved;

  /// No description provided for @eventSaved.
  ///
  /// In en, this message translates to:
  /// **'Event recorded'**
  String get eventSaved;

  /// No description provided for @eventVoided.
  ///
  /// In en, this message translates to:
  /// **'Event voided and kept in history'**
  String get eventVoided;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @eventsAndEnergy.
  ///
  /// In en, this message translates to:
  /// **'Events and energy'**
  String get eventsAndEnergy;

  /// No description provided for @eventsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 event} other{{n} events}}'**
  String eventsCount(int n);

  /// No description provided for @eventsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No events yet. Record what happens: a workout, a class, a purchase, a decision — this is how the objective history of your path builds up.'**
  String get eventsEmpty;

  /// No description provided for @eventsFull.
  ///
  /// In en, this message translates to:
  /// **'The event log is full — new events are not accepted'**
  String get eventsFull;

  /// No description provided for @processDots.
  ///
  /// In en, this message translates to:
  /// **'Days with events: {p0}'**
  String processDots(Object? p0);

  /// No description provided for @inTotal.
  ///
  /// In en, this message translates to:
  /// **'in total: {p0}'**
  String inTotal(Object? p0);

  /// No description provided for @everything.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get everything;

  /// No description provided for @expectation.
  ///
  /// In en, this message translates to:
  /// **'Expectation: {p0}'**
  String expectation(Object? p0);

  /// No description provided for @experimentTodayLater.
  ///
  /// In en, this message translates to:
  /// **'Today is still in progress — it will be compared tomorrow.'**
  String get experimentTodayLater;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @expenseCaps.
  ///
  /// In en, this message translates to:
  /// **'EXPENSES'**
  String get expenseCaps;

  /// No description provided for @expenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Expense category'**
  String get expenseCategory;

  /// No description provided for @expenseCategoryPl.
  ///
  /// In en, this message translates to:
  /// **'Expense category'**
  String get expenseCategoryPl;

  /// No description provided for @expenseShort.
  ///
  /// In en, this message translates to:
  /// **'expense'**
  String get expenseShort;

  /// No description provided for @expensesFromLogCaps.
  ///
  /// In en, this message translates to:
  /// **'EXPENSES FROM THE TRANSACTION LOG'**
  String get expensesFromLogCaps;

  /// No description provided for @expensesPerMonthCur.
  ///
  /// In en, this message translates to:
  /// **'Monthly expenses, {p0}'**
  String expensesPerMonthCur(Object? p0);

  /// No description provided for @forMonth.
  ///
  /// In en, this message translates to:
  /// **'for {p0}'**
  String forMonth(Object? p0);

  /// No description provided for @expensesWithCount.
  ///
  /// In en, this message translates to:
  /// **'{p0} · transactions: {p1}'**
  String expensesWithCount(Object? p0, Object? p1);

  /// No description provided for @experiment.
  ///
  /// In en, this message translates to:
  /// **'Experiment'**
  String get experiment;

  /// No description provided for @experimentChange.
  ///
  /// In en, this message translates to:
  /// **'What I change'**
  String get experimentChange;

  /// No description provided for @experimentChangeHint.
  ///
  /// In en, this message translates to:
  /// **'For example: no screens after 10 pm'**
  String get experimentChangeHint;

  /// No description provided for @experimentCompareHelp.
  ///
  /// In en, this message translates to:
  /// **'Comparison: {n, plural, =1{1 day} other{{n} days}} before {p0} and as many from that date. The metric and the dates cannot be changed later — so the comparison cannot be quietly adjusted.'**
  String experimentCompareHelp(int n, Object? p0);

  /// No description provided for @experimentDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'The metric data stays in the logs — only the experiment itself is deleted.'**
  String get experimentDeleteMsg;

  /// No description provided for @experimentDeleteQ.
  ///
  /// In en, this message translates to:
  /// **'Delete the experiment?'**
  String get experimentDeleteQ;

  /// No description provided for @experimentExpect.
  ///
  /// In en, this message translates to:
  /// **'What I expect (optional)'**
  String get experimentExpect;

  /// No description provided for @experimentExpectHint.
  ///
  /// In en, this message translates to:
  /// **'For example: I will sleep longer'**
  String get experimentExpectHint;

  /// No description provided for @experimentNew.
  ///
  /// In en, this message translates to:
  /// **'New experiment'**
  String get experimentNew;

  /// No description provided for @experimentNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Experiment not saved: check the data'**
  String get experimentNotSaved;

  /// No description provided for @experimentStageLine.
  ///
  /// In en, this message translates to:
  /// **'Experiment · {p0}'**
  String experimentStageLine(Object? p0);

  /// No description provided for @experimentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No experiments yet'**
  String get experimentsEmpty;

  /// No description provided for @experimentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Change one thing and see what happened to a metric: the “before” and “after” periods side by side. This is an observation, not proof — you draw the conclusions.'**
  String get experimentsIntro;

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportAction;

  /// No description provided for @exportCheckins.
  ///
  /// In en, this message translates to:
  /// **'Day check-ins (CSV)'**
  String get exportCheckins;

  /// No description provided for @exportCheckinsHint.
  ///
  /// In en, this message translates to:
  /// **'Rating, tags, note; all versions'**
  String get exportCheckinsHint;

  /// No description provided for @exportDays.
  ///
  /// In en, this message translates to:
  /// **'Days (CSV)'**
  String get exportDays;

  /// No description provided for @exportDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Steps, sleep, protein, net worth by day'**
  String get exportDaysHint;

  /// No description provided for @exportEvents.
  ///
  /// In en, this message translates to:
  /// **'Events (CSV)'**
  String get exportEvents;

  /// No description provided for @exportEventsHint.
  ///
  /// In en, this message translates to:
  /// **'All versions, voided ones marked'**
  String get exportEventsHint;

  /// No description provided for @exportSets.
  ///
  /// In en, this message translates to:
  /// **'Sets (CSV)'**
  String get exportSets;

  /// No description provided for @exportSetsHint.
  ///
  /// In en, this message translates to:
  /// **'Workout log with estimated 1RM'**
  String get exportSetsHint;

  /// No description provided for @exportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions (CSV)'**
  String get exportTransactions;

  /// No description provided for @exportTransactionsHint.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses'**
  String get exportTransactionsHint;

  /// No description provided for @exportWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (CSV)'**
  String get exportWeight;

  /// No description provided for @exportWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Measurements with their source'**
  String get exportWeightHint;

  /// No description provided for @factsEvents.
  ///
  /// In en, this message translates to:
  /// **'Facts · {n, plural, =1{1 event} other{{n} events}}'**
  String factsEvents(int n);

  /// No description provided for @failedWith.
  ///
  /// In en, this message translates to:
  /// **'Failed: {p0}'**
  String failedWith(Object? p0);

  /// No description provided for @figureChooseMuscle.
  ///
  /// In en, this message translates to:
  /// **'Figure, {p0}: choose a muscle'**
  String figureChooseMuscle(Object? p0);

  /// No description provided for @fileOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file. Try again or paste the text from the clipboard'**
  String get fileOpenFailed;

  /// No description provided for @fileOpenFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file'**
  String get fileOpenFailedShort;

  /// No description provided for @fileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file “{p0}”'**
  String fileSaveFailed(Object? p0);

  /// No description provided for @fileSaved.
  ///
  /// In en, this message translates to:
  /// **'{p0} — file “{p1}” saved'**
  String fileSaved(Object? p0, Object? p1);

  /// No description provided for @fileTooBig.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 5 MB — export the statement for a shorter period'**
  String get fileTooBig;

  /// No description provided for @fileTooBigForBackup.
  ///
  /// In en, this message translates to:
  /// **'The file is too large for a backup'**
  String get fileTooBigForBackup;

  /// No description provided for @finishedCaps.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED AND STOPPED'**
  String get finishedCaps;

  /// No description provided for @firstNShown.
  ///
  /// In en, this message translates to:
  /// **' (first {p0} shown)'**
  String firstNShown(Object? p0);

  /// No description provided for @folderChoiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not choose the folder. The reason is in the diagnostics log'**
  String get folderChoiceFailed;

  /// No description provided for @forDate.
  ///
  /// In en, this message translates to:
  /// **'For a date…'**
  String get forDate;

  /// No description provided for @forToday.
  ///
  /// In en, this message translates to:
  /// **'For today'**
  String get forToday;

  /// No description provided for @forTomorrow.
  ///
  /// In en, this message translates to:
  /// **'For tomorrow'**
  String get forTomorrow;

  /// No description provided for @forgetFolderAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Forget the folder and the password'**
  String get forgetFolderAndPassword;

  /// No description provided for @format.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get format;

  /// No description provided for @foundN.
  ///
  /// In en, this message translates to:
  /// **'Found: {p0}{p1}'**
  String foundN(Object? p0, Object? p1);

  /// No description provided for @frequentNoRuleCaps.
  ///
  /// In en, this message translates to:
  /// **'FREQUENT DESCRIPTIONS WITHOUT A RULE'**
  String get frequentNoRuleCaps;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @fromClipboard.
  ///
  /// In en, this message translates to:
  /// **'from the clipboard'**
  String get fromClipboard;

  /// No description provided for @fromLog.
  ///
  /// In en, this message translates to:
  /// **'From the log: {p0}'**
  String fromLog(Object? p0);

  /// No description provided for @fromStatement.
  ///
  /// In en, this message translates to:
  /// **'from statement'**
  String get fromStatement;

  /// No description provided for @fromTo.
  ///
  /// In en, this message translates to:
  /// **'from {p0} to {p1}'**
  String fromTo(Object? p0, Object? p1);

  /// No description provided for @front.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get front;

  /// No description provided for @frontLower.
  ///
  /// In en, this message translates to:
  /// **'front'**
  String get frontLower;

  /// No description provided for @goToEvents.
  ///
  /// In en, this message translates to:
  /// **'Go to events'**
  String get goToEvents;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @goalActions.
  ///
  /// In en, this message translates to:
  /// **'Goal actions'**
  String get goalActions;

  /// No description provided for @goalCategoryDefault.
  ///
  /// In en, this message translates to:
  /// **'Strategy'**
  String get goalCategoryDefault;

  /// No description provided for @goalClose.
  ///
  /// In en, this message translates to:
  /// **'Close goal'**
  String get goalClose;

  /// No description provided for @goalDeleteForeverQ.
  ///
  /// In en, this message translates to:
  /// **'Delete the goal forever?'**
  String get goalDeleteForeverQ;

  /// No description provided for @goalDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'The goal “{p0}” and its change log will be deleted. Events stay (marked “goal deleted”). To simply stop pursuing it, choose “Close goal”.'**
  String goalDeleteMsg(Object? p0);

  /// No description provided for @goalDeleted.
  ///
  /// In en, this message translates to:
  /// **'goal deleted'**
  String get goalDeleted;

  /// No description provided for @goalEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get goalEdit;

  /// No description provided for @goalEditDeadline.
  ///
  /// In en, this message translates to:
  /// **'Edit goal / deadline'**
  String get goalEditDeadline;

  /// No description provided for @goalEvents.
  ///
  /// In en, this message translates to:
  /// **'Goal events ({p0})'**
  String goalEvents(Object? p0);

  /// No description provided for @goalNew.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalNew;

  /// No description provided for @goalPlan.
  ///
  /// In en, this message translates to:
  /// **'Goal resource plan'**
  String get goalPlan;

  /// No description provided for @goalSource.
  ///
  /// In en, this message translates to:
  /// **'Goal {p0} · {p1}'**
  String goalSource(Object? p0, Object? p1);

  /// No description provided for @goalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal: {p0}'**
  String goalTitle(Object? p0);

  /// No description provided for @goalValue.
  ///
  /// In en, this message translates to:
  /// **'Goal: {p0}'**
  String goalValue(Object? p0);

  /// No description provided for @goalWording.
  ///
  /// In en, this message translates to:
  /// **'Goal wording'**
  String get goalWording;

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @gramsCompact.
  ///
  /// In en, this message translates to:
  /// **'{p0} g'**
  String gramsCompact(Object? p0);

  /// No description provided for @gramsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Grams per day'**
  String get gramsPerDay;

  /// No description provided for @gramsValue.
  ///
  /// In en, this message translates to:
  /// **'{p0} g'**
  String gramsValue(Object? p0);

  /// No description provided for @graphEmpty.
  ///
  /// In en, this message translates to:
  /// **'The graph is empty. It can be built from your processes and goals — the “process → goal” links come from what you have already set.'**
  String get graphEmpty;

  /// No description provided for @graphLegend.
  ///
  /// In en, this message translates to:
  /// **'Green arrow — helps, red dashes — hinders, grey line — related; thickness — strength. Pinch to zoom.'**
  String get graphLegend;

  /// No description provided for @healthAndroidOnly.
  ///
  /// In en, this message translates to:
  /// **'Available on Android. Manual entry for now.'**
  String get healthAndroidOnly;

  /// No description provided for @healthCaps.
  ///
  /// In en, this message translates to:
  /// **'HEALTH'**
  String get healthCaps;

  /// No description provided for @healthConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect Health Connect'**
  String get healthConnect;

  /// No description provided for @healthConnected.
  ///
  /// In en, this message translates to:
  /// **'Health Connect connected'**
  String get healthConnected;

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

  /// No description provided for @healthOnAndroid.
  ///
  /// In en, this message translates to:
  /// **'Health Connect is available on Android — you can connect it later in Settings.'**
  String get healthOnAndroid;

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

  /// No description provided for @healthSyncedAt.
  ///
  /// In en, this message translates to:
  /// **'Health Connect • synced {p0}'**
  String healthSyncedAt(Object? p0);

  /// No description provided for @healthUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Health Connect is not available on this device'**
  String get healthUnsupported;

  /// No description provided for @healthUpdated.
  ///
  /// In en, this message translates to:
  /// **'Health Connect data updated'**
  String get healthUpdated;

  /// No description provided for @healthWaitingSync.
  ///
  /// In en, this message translates to:
  /// **'Health Connect • waiting for sync'**
  String get healthWaitingSync;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @heightCm.
  ///
  /// In en, this message translates to:
  /// **'Height, cm'**
  String get heightCm;

  /// No description provided for @hideContent.
  ///
  /// In en, this message translates to:
  /// **'Hide content'**
  String get hideContent;

  /// No description provided for @hideContentHint.
  ///
  /// In en, this message translates to:
  /// **'In the recent apps list; on Android — on screenshots too'**
  String get hideContentHint;

  /// No description provided for @hindersPrefix.
  ///
  /// In en, this message translates to:
  /// **'hinders: '**
  String get hindersPrefix;

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{p0} h ago'**
  String hoursAgo(Object? p0);

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{p0} h{p1}'**
  String hoursMinutes(Object? p0, Object? p1);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{p0} h'**
  String hoursShort(Object? p0);

  /// No description provided for @howOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get howOften;

  /// No description provided for @howToAddressYou.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get howToAddressYou;

  /// No description provided for @howToAddressYouTitle.
  ///
  /// In en, this message translates to:
  /// **'What should we call you'**
  String get howToAddressYouTitle;

  /// No description provided for @howToStart.
  ///
  /// In en, this message translates to:
  /// **'HOW TO START'**
  String get howToStart;

  /// No description provided for @howWasYesterday.
  ///
  /// In en, this message translates to:
  /// **'How was yesterday?'**
  String get howWasYesterday;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @iconBeauty.
  ///
  /// In en, this message translates to:
  /// **'Self-care'**
  String get iconBeauty;

  /// No description provided for @iconBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get iconBooks;

  /// No description provided for @iconCafe.
  ///
  /// In en, this message translates to:
  /// **'Café'**
  String get iconCafe;

  /// No description provided for @iconGifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get iconGifts;

  /// No description provided for @iconKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get iconKids;

  /// No description provided for @iconPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get iconPets;

  /// No description provided for @iconPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get iconPhone;

  /// No description provided for @iconSport.
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get iconSport;

  /// No description provided for @iconStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get iconStudy;

  /// No description provided for @iconTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get iconTag;

  /// No description provided for @iconTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get iconTravel;

  /// No description provided for @iconWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get iconWork;

  /// No description provided for @importBankStatement.
  ///
  /// In en, this message translates to:
  /// **'Import bank statement (CSV)'**
  String get importBankStatement;

  /// No description provided for @importBankStatementHint.
  ///
  /// In en, this message translates to:
  /// **'Statement transactions go to the log without duplicates; an import can be undone'**
  String get importBankStatementHint;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import not done: check the columns and the name'**
  String get importFailed;

  /// No description provided for @importLine.
  ///
  /// In en, this message translates to:
  /// **'{p0} · added {p1}'**
  String importLine(Object? p0, Object? p1);

  /// No description provided for @importN.
  ///
  /// In en, this message translates to:
  /// **'Import {p0}'**
  String importN(Object? p0);

  /// No description provided for @importName.
  ///
  /// In en, this message translates to:
  /// **'Import name'**
  String get importName;

  /// No description provided for @importNameHint.
  ///
  /// In en, this message translates to:
  /// **'Bank, month'**
  String get importNameHint;

  /// No description provided for @inOutLine.
  ///
  /// In en, this message translates to:
  /// **'incoming {p0} · outgoing {p1}'**
  String inOutLine(Object? p0, Object? p1);

  /// No description provided for @inProcessCaps.
  ///
  /// In en, this message translates to:
  /// **'IN A PROCESS'**
  String get inProcessCaps;

  /// No description provided for @inYourWords.
  ///
  /// In en, this message translates to:
  /// **'In your own words'**
  String get inYourWords;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @incomeCaps.
  ///
  /// In en, this message translates to:
  /// **'INCOME'**
  String get incomeCaps;

  /// No description provided for @incomePerMonthCur.
  ///
  /// In en, this message translates to:
  /// **'Monthly income, {p0}'**
  String incomePerMonthCur(Object? p0);

  /// No description provided for @incomeShort.
  ///
  /// In en, this message translates to:
  /// **'income'**
  String get incomeShort;

  /// No description provided for @incoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get incoming;

  /// No description provided for @investedAllTime.
  ///
  /// In en, this message translates to:
  /// **'INVESTED OVER ALL TIME: {n, plural, =1{1 EVENT} other{{n} EVENTS}}'**
  String investedAllTime(int n);

  /// No description provided for @investedLine.
  ///
  /// In en, this message translates to:
  /// **'INVESTED: {n, plural, =1{1 EVENT} other{{n} EVENTS}}{p0}'**
  String investedLine(int n, Object? p0);

  /// No description provided for @journalEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.\nTap “+ Set” to start the log.'**
  String get journalEmpty;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @kcalValue.
  ///
  /// In en, this message translates to:
  /// **'{p0} kcal'**
  String kcalValue(Object? p0);

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kg;

  /// No description provided for @kgValue.
  ///
  /// In en, this message translates to:
  /// **'{p0} kg'**
  String kgValue(Object? p0);

  /// No description provided for @oneRmApprox.
  ///
  /// In en, this message translates to:
  /// **'≈ {p0} kg'**
  String oneRmApprox(Object? p0);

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

  /// No description provided for @labelDeleted.
  ///
  /// In en, this message translates to:
  /// **'{p0} (deleted)'**
  String labelDeleted(Object? p0);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageHint.
  ///
  /// In en, this message translates to:
  /// **'Already recorded texts (goal logs, edit history) stay in the language they were written in'**
  String get languageHint;

  /// No description provided for @last7DaysEvents.
  ///
  /// In en, this message translates to:
  /// **'LAST 7 DAYS · {n, plural, =1{1 EVENT} other{{n} EVENTS}}'**
  String last7DaysEvents(int n);

  /// No description provided for @summariesNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Reviews and the app’s own milestones, not counted: {p0}'**
  String summariesNotCounted(Object? p0);

  /// No description provided for @last7Sets.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days: {n, plural, =1{1 set} other{{n} sets}} · {p0} kg'**
  String last7Sets(int n, Object? p0);

  /// No description provided for @lastAccountNote.
  ///
  /// In en, this message translates to:
  /// **' This is the last account: net worth will again be entered manually — {p0}.'**
  String lastAccountNote(Object? p0);

  /// No description provided for @lastMonthOngoing.
  ///
  /// In en, this message translates to:
  /// **'{p0}: the month is not over yet'**
  String lastMonthOngoing(Object? p0);

  /// No description provided for @lastAccountUnknown.
  ///
  /// In en, this message translates to:
  /// **' This is the last account: net worth will no longer be specified.'**
  String get lastAccountUnknown;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last one — {p0}'**
  String lastBackup(Object? p0);

  /// No description provided for @lastBackupLine.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {p0} {p1}{p2}'**
  String lastBackupLine(Object? p0, Object? p1, Object? p2);

  /// No description provided for @lastPaid.
  ///
  /// In en, this message translates to:
  /// **'last paid {p0}'**
  String lastPaid(Object? p0);

  /// No description provided for @lastSuffix.
  ///
  /// In en, this message translates to:
  /// **' · last {p0}'**
  String lastSuffix(Object? p0);

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time · {p0}'**
  String lastTime(Object? p0);

  /// No description provided for @lastWeekKg.
  ///
  /// In en, this message translates to:
  /// **'last week: {p0} kg'**
  String lastWeekKg(Object? p0);

  /// No description provided for @lastWeekNoSets.
  ///
  /// In en, this message translates to:
  /// **'last week: no sets'**
  String get lastWeekNoSets;

  /// No description provided for @leadsToGoalsCaps.
  ///
  /// In en, this message translates to:
  /// **'LEADS TO GOALS'**
  String get leadsToGoalsCaps;

  /// No description provided for @leftValue.
  ///
  /// In en, this message translates to:
  /// **'{p0} left'**
  String leftValue(Object? p0);

  /// No description provided for @lifeSphere.
  ///
  /// In en, this message translates to:
  /// **'Life area'**
  String get lifeSphere;

  /// No description provided for @limitPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Limit per month, {p0}'**
  String limitPerMonth(Object? p0);

  /// No description provided for @limits.
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get limits;

  /// No description provided for @limitsExceeded.
  ///
  /// In en, this message translates to:
  /// **'Limits exceeded: {p0}'**
  String limitsExceeded(Object? p0);

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @linkConflictsOpt.
  ///
  /// In en, this message translates to:
  /// **'From → hinders → to'**
  String get linkConflictsOpt;

  /// No description provided for @linkDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete link'**
  String get linkDelete;

  /// No description provided for @linkDeleteQ.
  ///
  /// In en, this message translates to:
  /// **'Delete the link?'**
  String get linkDeleteQ;

  /// No description provided for @linkNoSharedEvents.
  ///
  /// In en, this message translates to:
  /// **'no events linked to both'**
  String get linkNoSharedEvents;

  /// No description provided for @linkNodes.
  ///
  /// In en, this message translates to:
  /// **'Link graph nodes'**
  String get linkNodes;

  /// No description provided for @linkNodesShort.
  ///
  /// In en, this message translates to:
  /// **'Link nodes'**
  String get linkNodesShort;

  /// No description provided for @linkProcessServesGoal.
  ///
  /// In en, this message translates to:
  /// **'the process is set for this goal'**
  String get linkProcessServesGoal;

  /// No description provided for @linkRelatedOpt.
  ///
  /// In en, this message translates to:
  /// **'Related (no direction)'**
  String get linkRelatedOpt;

  /// No description provided for @linkSharedEvents.
  ///
  /// In en, this message translates to:
  /// **'events linked to both: {p0}'**
  String linkSharedEvents(Object? p0);

  /// No description provided for @linkStrength.
  ///
  /// In en, this message translates to:
  /// **'Link strength'**
  String get linkStrength;

  /// No description provided for @linkStrengthCaps.
  ///
  /// In en, this message translates to:
  /// **'LINK STRENGTH'**
  String get linkStrengthCaps;

  /// No description provided for @linkSupportsOpt.
  ///
  /// In en, this message translates to:
  /// **'From → helps → to'**
  String get linkSupportsOpt;

  /// No description provided for @linkToProcessOrGoalShort.
  ///
  /// In en, this message translates to:
  /// **'Link to a process or goal'**
  String get linkToProcessOrGoalShort;

  /// No description provided for @linkType.
  ///
  /// In en, this message translates to:
  /// **'Link type'**
  String get linkType;

  /// No description provided for @linkTypeCaps.
  ///
  /// In en, this message translates to:
  /// **'LINK TYPE'**
  String get linkTypeCaps;

  /// No description provided for @linksCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 link} other{{n} links}}'**
  String linksCount(int n);

  /// No description provided for @loadSampleData.
  ///
  /// In en, this message translates to:
  /// **'Load sample data'**
  String get loadSampleData;

  /// No description provided for @loadSampleDataHint.
  ///
  /// In en, this message translates to:
  /// **'Replaces all your records'**
  String get loadSampleDataHint;

  /// No description provided for @loadSampleDataMsg.
  ///
  /// In en, this message translates to:
  /// **'All your records will be deleted and replaced with examples: events, processes, tasks, daily check-ins, weight, workouts, transactions, accounts, goals and graph. Your name, daily goals and Health Connect connection stay. If you need your current data — export it first.'**
  String get loadSampleDataMsg;

  /// No description provided for @loadSampleDataQ.
  ///
  /// In en, this message translates to:
  /// **'Load sample data?'**
  String get loadSampleDataQ;

  /// No description provided for @lockAfter.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lockAfter;

  /// No description provided for @lockAfter1m.
  ///
  /// In en, this message translates to:
  /// **'After 1 minute'**
  String get lockAfter1m;

  /// No description provided for @lockAfter30s.
  ///
  /// In en, this message translates to:
  /// **'After 30 seconds'**
  String get lockAfter30s;

  /// No description provided for @lockAfter5m.
  ///
  /// In en, this message translates to:
  /// **'After 5 minutes'**
  String get lockAfter5m;

  /// No description provided for @lockApp.
  ///
  /// In en, this message translates to:
  /// **'Lock the app'**
  String get lockApp;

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

  /// No description provided for @lockConfirmExport.
  ///
  /// In en, this message translates to:
  /// **'Confirm to export your data'**
  String get lockConfirmExport;

  /// No description provided for @lockConfirmProtection.
  ///
  /// In en, this message translates to:
  /// **'Confirm to change data protection'**
  String get lockConfirmProtection;

  /// No description provided for @lockDisabled.
  ///
  /// In en, this message translates to:
  /// **'Lock turned off'**
  String get lockDisabled;

  /// No description provided for @lockEnabled.
  ///
  /// In en, this message translates to:
  /// **'Lock turned on'**
  String get lockEnabled;

  /// No description provided for @lockImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately on leaving the app'**
  String get lockImmediately;

  /// No description provided for @lockNoScreenLock.
  ///
  /// In en, this message translates to:
  /// **'No screen lock is set up on this device — app lock is turned off.'**
  String get lockNoScreenLock;

  /// No description provided for @lockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get lockNow;

  /// No description provided for @lockNowHint.
  ///
  /// In en, this message translates to:
  /// **'Close the app until identity is confirmed'**
  String get lockNowHint;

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

  /// No description provided for @logActionsHint.
  ///
  /// In en, this message translates to:
  /// **'In English, without personal data: times, events, ids and counts. Kept on the phone across restarts.'**
  String get logActionsHint;

  /// No description provided for @logClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the log'**
  String get logClear;

  /// No description provided for @logCleared.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic log cleared'**
  String get logCleared;

  /// No description provided for @logCpAdded.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint added: “{p0}”'**
  String logCpAdded(Object? p0);

  /// No description provided for @logCpDone.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint done: “{p0}”'**
  String logCpDone(Object? p0);

  /// No description provided for @logCpRemoved.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint removed: “{p0}”'**
  String logCpRemoved(Object? p0);

  /// No description provided for @logCpUndone.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint no longer done: “{p0}”'**
  String logCpUndone(Object? p0);

  /// No description provided for @logGoalAchieved.
  ///
  /// In en, this message translates to:
  /// **'Goal achieved'**
  String get logGoalAchieved;

  /// No description provided for @logGoalCategory.
  ///
  /// In en, this message translates to:
  /// **'Category: {p0} → {p1}'**
  String logGoalCategory(Object? p0, Object? p1);

  /// No description provided for @logGoalClosed.
  ///
  /// In en, this message translates to:
  /// **'Goal closed'**
  String get logGoalClosed;

  /// No description provided for @logGoalClosedWhy.
  ///
  /// In en, this message translates to:
  /// **'Goal closed: {p0}'**
  String logGoalClosedWhy(Object? p0);

  /// No description provided for @logGoalDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline: {p0} → {p1}'**
  String logGoalDeadline(Object? p0, Object? p1);

  /// No description provided for @logGoalPlan.
  ///
  /// In en, this message translates to:
  /// **'Resource plan: {p0} → {p1}'**
  String logGoalPlan(Object? p0, Object? p1);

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
  String logGoalWording(Object? p0, Object? p1);

  /// No description provided for @logSaveFile.
  ///
  /// In en, this message translates to:
  /// **'Save as a file'**
  String get logSaveFile;

  /// No description provided for @logSet.
  ///
  /// In en, this message translates to:
  /// **'Log a set'**
  String get logSet;

  /// No description provided for @mainCurrency.
  ///
  /// In en, this message translates to:
  /// **'Main currency'**
  String get mainCurrency;

  /// No description provided for @manualEntryAndroid.
  ///
  /// In en, this message translates to:
  /// **'Manual entry (Health Connect is available on Android)'**
  String get manualEntryAndroid;

  /// No description provided for @manualEntryConnect.
  ///
  /// In en, this message translates to:
  /// **'Manual entry • to connect Health Connect, tap the arrows button'**
  String get manualEntryConnect;

  /// No description provided for @manualShort.
  ///
  /// In en, this message translates to:
  /// **'manual'**
  String get manualShort;

  /// No description provided for @manually.
  ///
  /// In en, this message translates to:
  /// **'Manually'**
  String get manually;

  /// No description provided for @materialSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Net worth, income, finances'**
  String get materialSubtitle;

  /// No description provided for @mdChronicleTitle.
  ///
  /// In en, this message translates to:
  /// **'# Chronicle{p0}'**
  String mdChronicleTitle(Object? p0);

  /// No description provided for @mdExported.
  ///
  /// In en, this message translates to:
  /// **'Exported from Catenna on {p0}. Recorded facts only; “no data” does not mean zero.'**
  String mdExported(Object? p0);

  /// No description provided for @mdNetWorth.
  ///
  /// In en, this message translates to:
  /// **'net worth {p0}'**
  String mdNetWorth(Object? p0);

  /// No description provided for @netWorthFixAction.
  ///
  /// In en, this message translates to:
  /// **'Correct a past day'**
  String get netWorthFixAction;

  /// No description provided for @netWorthFixTitle.
  ///
  /// In en, this message translates to:
  /// **'Net worth on a past day'**
  String get netWorthFixTitle;

  /// No description provided for @netWorthFixHelp.
  ///
  /// In en, this message translates to:
  /// **'Starts with the day of the highest net worth: goals rely on it. Only that day is corrected; the previous value stays in the Chronicle.'**
  String get netWorthFixHelp;

  /// No description provided for @netWorthFixed.
  ///
  /// In en, this message translates to:
  /// **' (corrected, was {p0})'**
  String netWorthFixed(Object? p0);

  /// No description provided for @mdOpenProcesses.
  ///
  /// In en, this message translates to:
  /// **'---\nOngoing processes: {p0}.'**
  String mdOpenProcesses(Object? p0);

  /// No description provided for @mdSleep.
  ///
  /// In en, this message translates to:
  /// **'sleep {p0} min'**
  String mdSleep(Object? p0);

  /// No description provided for @mdSteps.
  ///
  /// In en, this message translates to:
  /// **'steps {p0}'**
  String mdSteps(Object? p0);

  /// No description provided for @measuredOn.
  ///
  /// In en, this message translates to:
  /// **'Measured {p0}'**
  String measuredOn(Object? p0);

  /// No description provided for @weightSince.
  ///
  /// In en, this message translates to:
  /// **'since {p0}: {p1}{p2}'**
  String weightSince(Object? p0, Object? p1, Object? p2);

  /// No description provided for @weightRange.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 measurement} other{{n} measurements}}: {p0}–{p1}'**
  String weightRange(int n, Object? p0, Object? p1);

  /// No description provided for @measurement.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get measurement;

  /// No description provided for @measurementDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete measurement'**
  String get measurementDelete;

  /// No description provided for @measurementDeleted.
  ///
  /// In en, this message translates to:
  /// **'Measurement deleted'**
  String get measurementDeleted;

  /// No description provided for @medianByDay.
  ///
  /// In en, this message translates to:
  /// **'median by day'**
  String get medianByDay;

  /// No description provided for @memOneRm.
  ///
  /// In en, this message translates to:
  /// **'1RM record, {p0}: was {p1}, now {p2}'**
  String memOneRm(Object? p0, Object? p1, Object? p2);

  /// No description provided for @memProcessStarted.
  ///
  /// In en, this message translates to:
  /// **'Process started “{p0}”'**
  String memProcessStarted(Object? p0);

  /// No description provided for @memSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps that day: {p0}'**
  String memSteps(Object? p0);

  /// No description provided for @memWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight: {p0} ({p1}) → {p2} ({p3})'**
  String memWeight(Object? p0, Object? p1, Object? p2, Object? p3);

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

  /// No description provided for @metricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'metric unavailable'**
  String get metricUnavailable;

  /// No description provided for @metricNoIncome.
  ///
  /// In en, this message translates to:
  /// **'no full month with income in the transactions yet'**
  String get metricNoIncome;

  /// No description provided for @metricNoNetWorth.
  ///
  /// In en, this message translates to:
  /// **'net worth is not specified'**
  String get metricNoNetWorth;

  /// No description provided for @metricWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get metricWeight;

  /// No description provided for @milestoneGoalAchieved.
  ///
  /// In en, this message translates to:
  /// **'Goal achieved: {p0}'**
  String milestoneGoalAchieved(Object? p0);

  /// No description provided for @milestoneNew.
  ///
  /// In en, this message translates to:
  /// **'New milestone'**
  String get milestoneNew;

  /// No description provided for @milestoneSaved.
  ///
  /// In en, this message translates to:
  /// **'Milestone recorded'**
  String get milestoneSaved;

  /// No description provided for @milestones.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestones;

  /// No description provided for @milestonesEditHint.
  ///
  /// In en, this message translates to:
  /// **'Edit and void them in the milestone log'**
  String get milestonesEditHint;

  /// No description provided for @milestonesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No milestones yet. A milestone is a result event: “ran 10 km”, “paid off the loan”. Achieved goals are recorded automatically.'**
  String get milestonesEmpty;

  /// No description provided for @mindSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Goals, milestones, links'**
  String get mindSubtitle;

  /// No description provided for @minutesSuffix.
  ///
  /// In en, this message translates to:
  /// **' {p0} min'**
  String minutesSuffix(Object? p0);

  /// No description provided for @minutesValue.
  ///
  /// In en, this message translates to:
  /// **'{p0} min'**
  String minutesValue(Object? p0);

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @money.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get money;

  /// No description provided for @moneyCur.
  ///
  /// In en, this message translates to:
  /// **'Money, {p0}'**
  String moneyCur(Object? p0);

  /// No description provided for @moneyLine.
  ///
  /// In en, this message translates to:
  /// **'Money: {p0}'**
  String moneyLine(Object? p0);

  /// No description provided for @moneyOptional.
  ///
  /// In en, this message translates to:
  /// **'Money (optional)'**
  String get moneyOptional;

  /// No description provided for @moneyOptionalBody.
  ///
  /// In en, this message translates to:
  /// **'Starting figures for the “Material” tab. You can skip this and fill it in later — the amounts are never sent anywhere.'**
  String get moneyOptionalBody;

  /// No description provided for @monthAgo.
  ///
  /// In en, this message translates to:
  /// **'A month ago'**
  String get monthAgo;

  /// No description provided for @monthIncomeExpense.
  ///
  /// In en, this message translates to:
  /// **'{p0} — income {p1}, expenses {p2}'**
  String monthIncomeExpense(Object? p0, Object? p1, Object? p2);

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'monthly'**
  String get monthly;

  /// No description provided for @monthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get monthlyLimit;

  /// No description provided for @monthOngoing.
  ///
  /// In en, this message translates to:
  /// **'the month is not over yet'**
  String get monthOngoing;

  /// No description provided for @moreN.
  ///
  /// In en, this message translates to:
  /// **'{p0} more'**
  String moreN(Object? p0);

  /// No description provided for @morePlan.
  ///
  /// In en, this message translates to:
  /// **' — more than planned'**
  String get morePlan;

  /// No description provided for @multiDimNote.
  ///
  /// In en, this message translates to:
  /// **'An event in several dimensions counts in each of them, so the totals by dimension exceed the overall total.'**
  String get multiDimNote;

  /// No description provided for @muscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle'**
  String get muscle;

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

  /// No description provided for @muscleGroup.
  ///
  /// In en, this message translates to:
  /// **'Muscle group'**
  String get muscleGroup;

  /// No description provided for @muscleGroups.
  ///
  /// In en, this message translates to:
  /// **'Muscle groups'**
  String get muscleGroups;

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

  /// No description provided for @muscles.
  ///
  /// In en, this message translates to:
  /// **'Muscles'**
  String get muscles;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @needFolderAndPassword.
  ///
  /// In en, this message translates to:
  /// **'A folder and a password are needed'**
  String get needFolderAndPassword;

  /// No description provided for @needWeight.
  ///
  /// In en, this message translates to:
  /// **'A weight measurement is needed'**
  String get needWeight;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get netWorth;

  /// No description provided for @netWorthByAccounts.
  ///
  /// In en, this message translates to:
  /// **'Net worth · by accounts'**
  String get netWorthByAccounts;

  /// No description provided for @netWorthCur.
  ///
  /// In en, this message translates to:
  /// **'Net worth, {p0}'**
  String netWorthCur(Object? p0);

  /// No description provided for @netWorthUnknown.
  ///
  /// In en, this message translates to:
  /// **'Net worth · not specified'**
  String get netWorthUnknown;

  /// No description provided for @netWorthManual.
  ///
  /// In en, this message translates to:
  /// **'Net worth · entered manually'**
  String get netWorthManual;

  /// No description provided for @netWorthManualMoved.
  ///
  /// In en, this message translates to:
  /// **'Net worth · entered manually, adjusted by transactions'**
  String get netWorthManualMoved;

  /// No description provided for @netWorthManualHelp.
  ///
  /// In en, this message translates to:
  /// **'If there are no accounts; with accounts it is the sum of their balances'**
  String get netWorthManualHelp;

  /// No description provided for @newRecord.
  ///
  /// In en, this message translates to:
  /// **'New record! Estimated 1RM: {p0}'**
  String newRecord(Object? p0);

  /// No description provided for @newTxN.
  ///
  /// In en, this message translates to:
  /// **'New transactions: {p0}'**
  String newTxN(Object? p0);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @nextReminder.
  ///
  /// In en, this message translates to:
  /// **'Next: {p0} {p1} — {p2}'**
  String nextReminder(Object? p0, Object? p1, Object? p2);

  /// No description provided for @noBackupDays.
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, =1{No backup for 1 day} other{No backup for {p0} days}}'**
  String noBackupDays(int p0);

  /// No description provided for @noBackupYet.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get noBackupYet;

  /// No description provided for @noBackupsYet.
  ///
  /// In en, this message translates to:
  /// **'No backups yet'**
  String get noBackupsYet;

  /// No description provided for @noChangeDecisions.
  ///
  /// In en, this message translates to:
  /// **'No decisions about changes were recorded.'**
  String get noChangeDecisions;

  /// No description provided for @noCheckpoints.
  ///
  /// In en, this message translates to:
  /// **'No checkpoints — add one from the ⋮ menu'**
  String get noCheckpoints;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'no data'**
  String get noData;

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'no date'**
  String get noDate;

  /// No description provided for @noDateCap.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDateCap;

  /// No description provided for @noDateCaps.
  ///
  /// In en, this message translates to:
  /// **'NO DATE'**
  String get noDateCaps;

  /// No description provided for @noDeadline.
  ///
  /// In en, this message translates to:
  /// **'no deadline'**
  String get noDeadline;

  /// No description provided for @noEncryptionReadable.
  ///
  /// In en, this message translates to:
  /// **'No encryption — readable by any app'**
  String get noEncryptionReadable;

  /// No description provided for @noEventsInPeriodCaps.
  ///
  /// In en, this message translates to:
  /// **'NO EVENTS IN THE PERIOD'**
  String get noEventsInPeriodCaps;

  /// No description provided for @noEventsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'No events recorded this week.'**
  String get noEventsThisWeek;

  /// No description provided for @noEventsWeek.
  ///
  /// In en, this message translates to:
  /// **'no events this week'**
  String get noEventsWeek;

  /// No description provided for @noExpensesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No expense transactions in the period'**
  String get noExpensesInPeriod;

  /// No description provided for @noFolderAccess.
  ///
  /// In en, this message translates to:
  /// **'No access to the folder — choose it again'**
  String get noFolderAccess;

  /// No description provided for @noGoal.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get noGoal;

  /// No description provided for @noIncome.
  ///
  /// In en, this message translates to:
  /// **'no income'**
  String get noIncome;

  /// No description provided for @noJustTracking.
  ///
  /// In en, this message translates to:
  /// **'No, just tracking'**
  String get noJustTracking;

  /// No description provided for @noLinks.
  ///
  /// In en, this message translates to:
  /// **'No links'**
  String get noLinks;

  /// No description provided for @noLinksCap.
  ///
  /// In en, this message translates to:
  /// **'No links'**
  String get noLinksCap;

  /// No description provided for @noMeasurements.
  ///
  /// In en, this message translates to:
  /// **'No measurements'**
  String get noMeasurements;

  /// No description provided for @noPayments14.
  ///
  /// In en, this message translates to:
  /// **'No payments in the next 14 days'**
  String get noPayments14;

  /// No description provided for @noProcess.
  ///
  /// In en, this message translates to:
  /// **'No process'**
  String get noProcess;

  /// No description provided for @noProcessEvents.
  ///
  /// In en, this message translates to:
  /// **'The period\'s events are not assigned to any process.'**
  String get noProcessEvents;

  /// No description provided for @noProcesses.
  ///
  /// In en, this message translates to:
  /// **'No processes'**
  String get noProcesses;

  /// No description provided for @noProcessesYet.
  ///
  /// In en, this message translates to:
  /// **'No processes yet'**
  String get noProcessesYet;

  /// No description provided for @noSets7.
  ///
  /// In en, this message translates to:
  /// **'No sets in the last 7 days'**
  String get noSets7;

  /// No description provided for @noSpendingThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No spending or limits this month'**
  String get noSpendingThisMonth;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks'**
  String get noTasks;

  /// No description provided for @noTasksForToday.
  ///
  /// In en, this message translates to:
  /// **'No tasks for today'**
  String get noTasksForToday;

  /// No description provided for @noTasksToday.
  ///
  /// In en, this message translates to:
  /// **'No tasks for today'**
  String get noTasksToday;

  /// No description provided for @noWorkoutsYetLower.
  ///
  /// In en, this message translates to:
  /// **'no workouts yet'**
  String get noWorkoutsYetLower;

  /// No description provided for @notSavedCheckFields.
  ///
  /// In en, this message translates to:
  /// **'Not saved: check the fields.'**
  String get notSavedCheckFields;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'no transactions'**
  String get noTransactions;

  /// No description provided for @noTxThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No transactions this month.\nTap “+ Transaction” to add one.'**
  String get noTxThisMonth;

  /// No description provided for @nodeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add node'**
  String get nodeAdd;

  /// No description provided for @nodeAddManually.
  ///
  /// In en, this message translates to:
  /// **'Add a node manually'**
  String get nodeAddManually;

  /// No description provided for @nodeChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get nodeChest;

  /// No description provided for @nodeCreate.
  ///
  /// In en, this message translates to:
  /// **'Create a graph node'**
  String get nodeCreate;

  /// No description provided for @nodeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete node'**
  String get nodeDelete;

  /// No description provided for @nodeDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'“{p0}” and its links will disappear from the graph. Processes, goals and logs are not affected.'**
  String nodeDeleteMsg(Object? p0);

  /// No description provided for @nodeDeleteQ.
  ///
  /// In en, this message translates to:
  /// **'Delete the node?'**
  String get nodeDeleteQ;

  /// No description provided for @nodeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit node'**
  String get nodeEdit;

  /// No description provided for @nodeName.
  ///
  /// In en, this message translates to:
  /// **'Node name'**
  String get nodeName;

  /// No description provided for @nodesAdded.
  ///
  /// In en, this message translates to:
  /// **'Nodes added: {p0}, “process → goal” links: {p1}'**
  String nodesAdded(Object? p0, Object? p1);

  /// No description provided for @nodesAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'These nodes are already linked — select the link on the graph and change it'**
  String get nodesAlreadyLinked;

  /// No description provided for @nodesStay.
  ///
  /// In en, this message translates to:
  /// **'The nodes stay on the graph.'**
  String get nodesStay;

  /// No description provided for @notCatennaBackup.
  ///
  /// In en, this message translates to:
  /// **'This is not a Catenna backup file'**
  String get notCatennaBackup;

  /// No description provided for @notChosen.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get notChosen;

  /// No description provided for @notLinked.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get notLinked;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get notSet;

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'not specified'**
  String get notSpecified;

  /// No description provided for @notTextCsv.
  ///
  /// In en, this message translates to:
  /// **'This is not a text CSV (for example, Excel). Save the statement in your bank as CSV'**
  String get notTextCsv;

  /// No description provided for @notTrainedYet.
  ///
  /// In en, this message translates to:
  /// **'Not trained yet'**
  String get notTrainedYet;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteCaption.
  ///
  /// In en, this message translates to:
  /// **'NOTE'**
  String get noteCaption;

  /// No description provided for @noteCategory.
  ///
  /// In en, this message translates to:
  /// **'Category: {p0}'**
  String noteCategory(Object? p0);

  /// No description provided for @noteMonthOnly.
  ///
  /// In en, this message translates to:
  /// **'Date: only the month is known ({p0})'**
  String noteMonthOnly(Object? p0);

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFound;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not allowed'**
  String get notificationsDenied;

  /// No description provided for @ofCount.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1}'**
  String ofCount(Object? p0, Object? p1);

  /// No description provided for @onAppOpen.
  ///
  /// In en, this message translates to:
  /// **'When the app is opened'**
  String get onAppOpen;

  /// No description provided for @operationInProgress.
  ///
  /// In en, this message translates to:
  /// **'An operation is already in progress'**
  String get operationInProgress;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @orPasteFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Or paste the text from the clipboard'**
  String get orPasteFromClipboard;

  /// No description provided for @outOfNetWorth.
  ///
  /// In en, this message translates to:
  /// **'outside net worth'**
  String get outOfNetWorth;

  /// No description provided for @outOfNetWorthSuffix.
  ///
  /// In en, this message translates to:
  /// **' • outside net worth'**
  String get outOfNetWorthSuffix;

  /// No description provided for @outgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get outgoing;

  /// No description provided for @outsideProcesses.
  ///
  /// In en, this message translates to:
  /// **'Outside processes'**
  String get outsideProcesses;

  /// No description provided for @overdueByDays.
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, =1{overdue by 1 day} other{overdue by {p0} days}}'**
  String overdueByDays(int p0);

  /// No description provided for @overdueByDaysDate.
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, =1{Overdue by 1 day} other{Overdue by {p0} days}} • {p1}'**
  String overdueByDaysDate(int p0, Object? p1);

  /// No description provided for @ownCategoriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not enough built-in categories? Add your own: “Education”, “Kids”, “Pets”.'**
  String get ownCategoriesEmpty;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @paidShort.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get paidShort;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set — no backup is made without it'**
  String get passwordNotSet;

  /// No description provided for @passwordRejected.
  ///
  /// In en, this message translates to:
  /// **'Not accepted: at least 12 characters, not just digits, repeats or a common word'**
  String get passwordRejected;

  /// No description provided for @passwordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 12 characters; 4 random words are best'**
  String get passwordRule;

  /// No description provided for @passwordSaved.
  ///
  /// In en, this message translates to:
  /// **'Password saved. Write it down: without it the backup cannot be opened on a new phone'**
  String get passwordSaved;

  /// No description provided for @passwordSet.
  ///
  /// In en, this message translates to:
  /// **'Set · stored in the phone\'s secure storage'**
  String get passwordSet;

  /// No description provided for @pasteBackup.
  ///
  /// In en, this message translates to:
  /// **'Paste the backup'**
  String get pasteBackup;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @pauseLower.
  ///
  /// In en, this message translates to:
  /// **'pause'**
  String get pauseLower;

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

  /// No description provided for @permissionStays.
  ///
  /// In en, this message translates to:
  /// **'The system permission stays'**
  String get permissionStays;

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get personName;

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

  /// No description provided for @plainBackupCopied.
  ///
  /// In en, this message translates to:
  /// **'Backup copied to the clipboard (unencrypted)'**
  String get plainBackupCopied;

  /// No description provided for @plainOrEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Plain or encrypted'**
  String get plainOrEncrypted;

  /// No description provided for @planAndNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Plan and net worth'**
  String get planAndNetWorth;

  /// No description provided for @planHint.
  ///
  /// In en, this message translates to:
  /// **'Plan: a guideline; the actual figure comes from the transaction log'**
  String get planHint;

  /// No description provided for @planNotSet.
  ///
  /// In en, this message translates to:
  /// **'not set'**
  String get planNotSet;

  /// No description provided for @planRow.
  ///
  /// In en, this message translates to:
  /// **'{p0}: {p1} of {p2} planned{p3}'**
  String planRow(Object? p0, Object? p1, Object? p2, Object? p3);

  /// No description provided for @planValue.
  ///
  /// In en, this message translates to:
  /// **'plan {p0}'**
  String planValue(Object? p0);

  /// No description provided for @pointDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete point'**
  String get pointDelete;

  /// No description provided for @pointDeleted.
  ///
  /// In en, this message translates to:
  /// **'Point deleted'**
  String get pointDeleted;

  /// No description provided for @position.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get position;

  /// No description provided for @postponedN.
  ///
  /// In en, this message translates to:
  /// **'postponed: {p0}'**
  String postponedN(Object? p0);

  /// No description provided for @prevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get prevMonth;

  /// No description provided for @previewCaps.
  ///
  /// In en, this message translates to:
  /// **'PREVIEW'**
  String get previewCaps;

  /// No description provided for @previousImportsCaps.
  ///
  /// In en, this message translates to:
  /// **'PREVIOUS IMPORTS'**
  String get previousImportsCaps;

  /// No description provided for @previousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous {p0}: {p1}'**
  String previousPeriod(Object? p0, Object? p1);

  /// No description provided for @previousVersionStays.
  ///
  /// In en, this message translates to:
  /// **'The previous version stays in the history.'**
  String get previousVersionStays;

  /// No description provided for @process.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get process;

  /// No description provided for @processDeleteForeverQ.
  ///
  /// In en, this message translates to:
  /// **'Delete the process forever?'**
  String get processDeleteForeverQ;

  /// No description provided for @processDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'The process “{p0}” and its status log will be deleted. Events stay in the log (marked “process deleted”). To simply close the process, choose the status “Completed” or “Stopped”.'**
  String processDeleteMsg(Object? p0);

  /// No description provided for @processDeleted.
  ///
  /// In en, this message translates to:
  /// **'process deleted'**
  String get processDeleted;

  /// No description provided for @processDescHint.
  ///
  /// In en, this message translates to:
  /// **'Why this process and what counts as a result'**
  String get processDescHint;

  /// No description provided for @processIntro.
  ///
  /// In en, this message translates to:
  /// **'A long-term direction of effort: “Learning Java”, “Bulking”, “Renovation”. What has gone into it is counted from events.'**
  String get processIntro;

  /// No description provided for @processNew.
  ///
  /// In en, this message translates to:
  /// **'New process'**
  String get processNew;

  /// No description provided for @processNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Process not saved: check the data'**
  String get processNotSaved;

  /// No description provided for @processSinceLine.
  ///
  /// In en, this message translates to:
  /// **'{p0} · events: {p1}{p2}'**
  String processSinceLine(Object? p0, Object? p1, Object? p2);

  /// No description provided for @processTitle.
  ///
  /// In en, this message translates to:
  /// **'Process: {p0}'**
  String processTitle(Object? p0);

  /// No description provided for @processes.
  ///
  /// In en, this message translates to:
  /// **'Processes'**
  String get processes;

  /// No description provided for @processesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No processes yet. A process is a long-term direction: learning a language, a training cycle, saving for a goal. Record the process\'s events — and you will see how much has gone into it.'**
  String get processesEmpty;

  /// No description provided for @processesList.
  ///
  /// In en, this message translates to:
  /// **'Processes: {p0}'**
  String processesList(Object? p0);

  /// No description provided for @profileCaps.
  ///
  /// In en, this message translates to:
  /// **'PROFILE'**
  String get profileCaps;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @proteinG.
  ///
  /// In en, this message translates to:
  /// **'Protein, g'**
  String get proteinG;

  /// No description provided for @proteinGParen.
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get proteinGParen;

  /// No description provided for @proteinGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily protein target'**
  String get proteinGoalTitle;

  /// No description provided for @proteinGrams.
  ///
  /// In en, this message translates to:
  /// **'protein {p0} g'**
  String proteinGrams(Object? p0);

  /// No description provided for @proteinPerDay.
  ///
  /// In en, this message translates to:
  /// **'Protein per day, g'**
  String get proteinPerDay;

  /// No description provided for @proteinToday.
  ///
  /// In en, this message translates to:
  /// **'Protein today'**
  String get proteinToday;

  /// No description provided for @quietDays.
  ///
  /// In en, this message translates to:
  /// **'Days without entries'**
  String get quietDays;

  /// No description provided for @ratingDays.
  ///
  /// In en, this message translates to:
  /// **'{p0} — {p1} d'**
  String ratingDays(Object? p0, Object? p1);

  /// No description provided for @ratingOf.
  ///
  /// In en, this message translates to:
  /// **'Rating {p0} of {p1}'**
  String ratingOf(Object? p0, Object? p1);

  /// No description provided for @ratingsLine.
  ///
  /// In en, this message translates to:
  /// **'Ratings: {p0}'**
  String ratingsLine(Object? p0);

  /// No description provided for @ratingsOfEvents.
  ///
  /// In en, this message translates to:
  /// **'rated: {p0} of {p1}'**
  String ratingsOfEvents(Object? p0, Object? p1);

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @recordAction.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get recordAction;

  /// No description provided for @recordWithNote.
  ///
  /// In en, this message translates to:
  /// **'Record: {p0}{p1}\nEstimated by a formula from weight and reps; it is more accurate up to 10 reps. Sets of all exercises for this muscle are counted together.'**
  String recordWithNote(Object? p0, Object? p1);

  /// No description provided for @recordedOn.
  ///
  /// In en, this message translates to:
  /// **'recorded {p0}'**
  String recordedOn(Object? p0);

  /// No description provided for @recordedHoursOf.
  ///
  /// In en, this message translates to:
  /// **'Recorded {p0} of the {p1} h since the start of the period. The rest is not recorded — that is not “lost” time, just not written down.'**
  String recordedHoursOf(Object? p0, Object? p1);

  /// No description provided for @recovered.
  ///
  /// In en, this message translates to:
  /// **'Recovered'**
  String get recovered;

  /// No description provided for @recoveredGroups.
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1} trained groups · estimate'**
  String recoveredGroups(Object? p0, Object? p1);

  /// No description provided for @recoveredLower.
  ///
  /// In en, this message translates to:
  /// **'recovered'**
  String get recoveredLower;

  /// No description provided for @recoveryTooltip.
  ///
  /// In en, this message translates to:
  /// **'An estimate from the typical recovery time of a muscle group since its last workout. Load is not taken into account: after heavy volume recovery takes longer'**
  String get recoveryTooltip;

  /// No description provided for @recurringDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete rule (created transactions stay)'**
  String get recurringDelete;

  /// No description provided for @recurringEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rules. Create one (rent, a subscription, salary) — the transaction will appear by itself every month.'**
  String get recurringEmpty;

  /// No description provided for @recurringHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap a rule to edit it. Changes apply to future transactions — the ones already created do not change.'**
  String get recurringHelp;

  /// No description provided for @recurringLine.
  ///
  /// In en, this message translates to:
  /// **'every {p0} of the month • {p1}{p2}{p3}'**
  String recurringLine(Object? p0, Object? p1, Object? p2, Object? p3);

  /// No description provided for @recurringMark.
  ///
  /// In en, this message translates to:
  /// **'↻ recurring'**
  String get recurringMark;

  /// No description provided for @recurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions'**
  String get recurringTitle;

  /// No description provided for @recurringTx.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction'**
  String get recurringTx;

  /// No description provided for @redoOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Go through the introduction again'**
  String get redoOnboarding;

  /// No description provided for @redoOnboardingHint.
  ///
  /// In en, this message translates to:
  /// **'Name, goals, money — no data is deleted'**
  String get redoOnboardingHint;

  /// No description provided for @rejAmount.
  ///
  /// In en, this message translates to:
  /// **'amount not recognized'**
  String get rejAmount;

  /// No description provided for @rejCurrency.
  ///
  /// In en, this message translates to:
  /// **'currency is {p0}, the app uses {p1}'**
  String rejCurrency(Object? p0, Object? p1);

  /// No description provided for @rejDate.
  ///
  /// In en, this message translates to:
  /// **'date not recognized: “{p0}”'**
  String rejDate(Object? p0);

  /// No description provided for @rejDeclined.
  ///
  /// In en, this message translates to:
  /// **'not completed by the bank (“{p0}”)'**
  String rejDeclined(Object? p0);

  /// No description provided for @rejDirection.
  ///
  /// In en, this message translates to:
  /// **'money in or out is unclear: “{p0}”'**
  String rejDirection(Object? p0);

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

  /// No description provided for @rejectedN.
  ///
  /// In en, this message translates to:
  /// **'skipped {p0}'**
  String rejectedN(Object? p0);

  /// No description provided for @remBillOverdue.
  ///
  /// In en, this message translates to:
  /// **'Payment is overdue{p0}'**
  String remBillOverdue(Object? p0);

  /// No description provided for @remBillToday.
  ///
  /// In en, this message translates to:
  /// **'Payment due today{p0}'**
  String remBillToday(Object? p0);

  /// No description provided for @remBillTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Payment due tomorrow{p0}'**
  String remBillTomorrow(Object? p0);

  /// No description provided for @remBillsDueTodayN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{A bill is due today} other{{n} bills are due today}}'**
  String remBillsDueTodayN(int n);

  /// No description provided for @remBillsDueTomorrowN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{A bill is due tomorrow} other{{n} bills are due tomorrow}}'**
  String remBillsDueTomorrowN(int n);

  /// No description provided for @remBillsNeutralBody.
  ///
  /// In en, this message translates to:
  /// **'Details are in the app'**
  String get remBillsNeutralBody;

  /// No description provided for @remBillsOverdueN.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{A bill is overdue} other{{n} bills are overdue}}'**
  String remBillsOverdueN(int n);

  /// No description provided for @remBillsWhen.
  ///
  /// In en, this message translates to:
  /// **'the day before and on the due date'**
  String get remBillsWhen;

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

  /// No description provided for @remCheckinWhen.
  ///
  /// In en, this message translates to:
  /// **'in the evening, if the day is not checked in'**
  String get remCheckinWhen;

  /// No description provided for @remReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Facts for 7 days and three questions — a couple of minutes'**
  String get remReviewBody;

  /// No description provided for @remReviewWhen.
  ///
  /// In en, this message translates to:
  /// **'when it is time'**
  String get remReviewWhen;

  /// No description provided for @remember.
  ///
  /// In en, this message translates to:
  /// **'Remember'**
  String get remember;

  /// No description provided for @remindersCaps.
  ///
  /// In en, this message translates to:
  /// **'REMINDERS'**
  String get remindersCaps;

  /// No description provided for @remindersIntro.
  ///
  /// In en, this message translates to:
  /// **'Invitations, not judgements: we will not remind you of what is already done. Everything runs on the phone, without the network.'**
  String get remindersIntro;

  /// No description provided for @reopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopen;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @repeatDone.
  ///
  /// In en, this message translates to:
  /// **'The same event was recorded for today'**
  String get repeatDone;

  /// No description provided for @repeatFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not repeat the event'**
  String get repeatFailed;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat the password'**
  String get repeatPassword;

  /// No description provided for @repeatToday.
  ///
  /// In en, this message translates to:
  /// **'Repeat today'**
  String get repeatToday;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @resetAllData.
  ///
  /// In en, this message translates to:
  /// **'Reset all data'**
  String get resetAllData;

  /// No description provided for @resetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reset the storage'**
  String get resetFailed;

  /// No description provided for @resetStorage.
  ///
  /// In en, this message translates to:
  /// **'Reset storage'**
  String get resetStorage;

  /// No description provided for @resetStorageField.
  ///
  /// In en, this message translates to:
  /// **'The storage cannot be opened. The database and the key will be deleted; data can only be restored from a backup. Type RESET'**
  String get resetStorageField;

  /// No description provided for @resetStorageHint.
  ///
  /// In en, this message translates to:
  /// **'If the key is lost or the database is damaged: delete the database and start over'**
  String get resetStorageHint;

  /// No description provided for @resetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Storage reset is not available'**
  String get resetUnavailable;

  /// No description provided for @resetWord.
  ///
  /// In en, this message translates to:
  /// **'RESET'**
  String get resetWord;

  /// No description provided for @resetZoom.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom'**
  String get resetZoom;

  /// No description provided for @resettingStorage.
  ///
  /// In en, this message translates to:
  /// **'Resetting storage…'**
  String get resettingStorage;

  /// No description provided for @resourcePlan.
  ///
  /// In en, this message translates to:
  /// **'Resource plan'**
  String get resourcePlan;

  /// No description provided for @resources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get resources;

  /// No description provided for @resources7None.
  ///
  /// In en, this message translates to:
  /// **'7 days · no events'**
  String get resources7None;

  /// No description provided for @resources7Time.
  ///
  /// In en, this message translates to:
  /// **'7 days · time specified in {p0} of {p1}'**
  String resources7Time(Object? p0, Object? p1);

  /// No description provided for @resourcesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Resources are counted from events: record time, money and energy in them — and you will see here where they go.'**
  String get resourcesEmptyBody;

  /// No description provided for @resourcesOptionalCaps.
  ///
  /// In en, this message translates to:
  /// **'RESOURCES (OPTIONAL)'**
  String get resourcesOptionalCaps;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restoreFromFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from a file'**
  String get restoreFromFile;

  /// No description provided for @restoreFromFileHint.
  ///
  /// In en, this message translates to:
  /// **'A Catenna backup (including an automatic one); replaces all data'**
  String get restoreFromFileHint;

  /// No description provided for @restoreFromQ.
  ///
  /// In en, this message translates to:
  /// **'Restore from “{p0}”?'**
  String restoreFromQ(Object? p0);

  /// No description provided for @restoreReplaces.
  ///
  /// In en, this message translates to:
  /// **'The current data will be replaced with the data from the backup.'**
  String get restoreReplaces;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @reviewEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly review {p1}/{p0}–{p3}/{p2}'**
  String reviewEventTitle(Object? p0, Object? p1, Object? p2, Object? p3);

  /// No description provided for @reviewNothingToSave.
  ///
  /// In en, this message translates to:
  /// **'Nothing to save: answer at least one question or make a decision about a process'**
  String get reviewNothingToSave;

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

  /// No description provided for @reviewSaved.
  ///
  /// In en, this message translates to:
  /// **'Review saved — it is in the chronicle'**
  String get reviewSaved;

  /// No description provided for @rhythmCaps.
  ///
  /// In en, this message translates to:
  /// **'RHYTHM: {p0}'**
  String rhythmCaps(Object? p0);

  /// No description provided for @rhythmHelp.
  ///
  /// In en, this message translates to:
  /// **'A “time” is a day with a process event. A miss does not reset the past: each week counts on its own.'**
  String get rhythmHelp;

  /// No description provided for @rhythmNow.
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} of {p2}'**
  String rhythmNow(Object? p0, Object? p1, Object? p2);

  /// No description provided for @partialPeriod.
  ///
  /// In en, this message translates to:
  /// **'partial period'**
  String get partialPeriod;

  /// No description provided for @rhythmOptionalCaps.
  ///
  /// In en, this message translates to:
  /// **'RHYTHM (OPTIONAL)'**
  String get rhythmOptionalCaps;

  /// No description provided for @rowReason.
  ///
  /// In en, this message translates to:
  /// **'row {p0}: {p1}'**
  String rowReason(Object? p0, Object? p1);

  /// No description provided for @rowsNotRecognized.
  ///
  /// In en, this message translates to:
  /// **'Rows skipped: {p0}'**
  String rowsNotRecognized(Object? p0);

  /// No description provided for @ruleDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete rule'**
  String get ruleDelete;

  /// No description provided for @ruleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get ruleEdit;

  /// No description provided for @ruleFor.
  ///
  /// In en, this message translates to:
  /// **'Rule for “{p0}”'**
  String ruleFor(Object? p0);

  /// No description provided for @ruleNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Rule not saved'**
  String get ruleNotSaved;

  /// No description provided for @ruleTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement rule'**
  String get ruleTitle;

  /// No description provided for @rulesApplied.
  ///
  /// In en, this message translates to:
  /// **'Transactions changed: {p0}'**
  String rulesApplied(Object? p0);

  /// No description provided for @rulesApplyMsg.
  ///
  /// In en, this message translates to:
  /// **'The category will change for statement transactions that are now in “Other”: {p0}. Transactions where you chose the category yourself do not change.'**
  String rulesApplyMsg(Object? p0);

  /// No description provided for @rulesApplyQ.
  ///
  /// In en, this message translates to:
  /// **'Apply the rules?'**
  String get rulesApplyQ;

  /// No description provided for @rulesApplyToLoaded.
  ///
  /// In en, this message translates to:
  /// **'Apply to loaded: {p0}'**
  String rulesApplyToLoaded(Object? p0);

  /// No description provided for @rulesHelp.
  ///
  /// In en, this message translates to:
  /// **'When a statement is imported, the description is checked against the rules in order: the first match sets the category. If none matches, the transaction goes to the default category.'**
  String get rulesHelp;

  /// No description provided for @rulesWillSort.
  ///
  /// In en, this message translates to:
  /// **'Your rules will sort {p0} of {p1}; the rest — into the categories chosen above.'**
  String rulesWillSort(Object? p0, Object? p1);

  /// No description provided for @salaryChart.
  ///
  /// In en, this message translates to:
  /// **'Salary chart: {p0}'**
  String salaryChart(Object? p0);

  /// No description provided for @salaryPointEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit salary chart point'**
  String get salaryPointEdit;

  /// No description provided for @salaryPointNew.
  ///
  /// In en, this message translates to:
  /// **'New point on the salary chart'**
  String get salaryPointNew;

  /// No description provided for @sampleData.
  ///
  /// In en, this message translates to:
  /// **'Sample data'**
  String get sampleData;

  /// No description provided for @sampleDataBody.
  ///
  /// In en, this message translates to:
  /// **'We will fill the log, goals, graph and transactions with examples — handy for a look around. You can remove them in Settings.'**
  String get sampleDataBody;

  /// No description provided for @sampleDataLoaded.
  ///
  /// In en, this message translates to:
  /// **'Sample data loaded'**
  String get sampleDataLoaded;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveConclusion.
  ///
  /// In en, this message translates to:
  /// **'Save conclusion'**
  String get saveConclusion;

  /// No description provided for @saveFailing.
  ///
  /// In en, this message translates to:
  /// **'Changes are not saved yet: writing to storage failed. Retrying automatically — check free space on the phone.'**
  String get saveFailing;

  /// No description provided for @saveReview.
  ///
  /// In en, this message translates to:
  /// **'Save review'**
  String get saveReview;

  /// No description provided for @saveVersion.
  ///
  /// In en, this message translates to:
  /// **'Save version'**
  String get saveVersion;

  /// No description provided for @savingsPercent.
  ///
  /// In en, this message translates to:
  /// **'savings {p0}%'**
  String savingsPercent(Object? p0);

  /// No description provided for @savingsRateLine.
  ///
  /// In en, this message translates to:
  /// **'Savings rate {p0}: {p1}%'**
  String savingsRateLine(Object? p0, Object? p1);

  /// No description provided for @scheduledFor.
  ///
  /// In en, this message translates to:
  /// **'scheduled for {p0}'**
  String scheduledFor(Object? p0);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHelp.
  ///
  /// In en, this message translates to:
  /// **'Searches words in events and their notes, transactions, day check-ins and tags, processes, goals and bills. Several words — all must appear. A number also searches amounts.'**
  String get searchHelp;

  /// No description provided for @searchRecords.
  ///
  /// In en, this message translates to:
  /// **'Search records'**
  String get searchRecords;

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
  /// **'Body: muscle map, set log; Today: recovery'**
  String get secWorkoutsHint;

  /// No description provided for @secondsShort.
  ///
  /// In en, this message translates to:
  /// **'{p0} s'**
  String secondsShort(Object? p0);

  /// No description provided for @sectionsCaps.
  ///
  /// In en, this message translates to:
  /// **'SECTIONS'**
  String get sectionsCaps;

  /// No description provided for @sectionsHelp.
  ///
  /// In en, this message translates to:
  /// **'Hide what you do not use. Data is not deleted: it stays in the Chronicle, the export and the backup.'**
  String get sectionsHelp;

  /// No description provided for @securityCaps.
  ///
  /// In en, this message translates to:
  /// **'SECURITY'**
  String get securityCaps;

  /// No description provided for @separateSource.
  ///
  /// In en, this message translates to:
  /// **'A separate source: money in events and finance transactions are not added together.'**
  String get separateSource;

  /// No description provided for @servesGoalsCaps.
  ///
  /// In en, this message translates to:
  /// **'SERVES GOALS'**
  String get servesGoalsCaps;

  /// No description provided for @setDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete set'**
  String get setDelete;

  /// No description provided for @setDeleted.
  ///
  /// In en, this message translates to:
  /// **'Set deleted'**
  String get setDeleted;

  /// No description provided for @setFor.
  ///
  /// In en, this message translates to:
  /// **'Set: {p0}'**
  String setFor(Object? p0);

  /// No description provided for @setHistoryCaps.
  ///
  /// In en, this message translates to:
  /// **'SET HISTORY'**
  String get setHistoryCaps;

  /// No description provided for @setLabel.
  ///
  /// In en, this message translates to:
  /// **'{p0} kg × {p1}'**
  String setLabel(Object? p0, Object? p1);

  /// No description provided for @setLogged.
  ///
  /// In en, this message translates to:
  /// **'Set logged • 1RM {p0}'**
  String setLogged(Object? p0);

  /// No description provided for @setRow.
  ///
  /// In en, this message translates to:
  /// **'{p0} kg × {p1}  •  volume {p2}  •  1RM {p3}'**
  String setRow(Object? p0, Object? p1, Object? p2, Object? p3);

  /// No description provided for @setWord.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get setWord;

  /// No description provided for @sets7.
  ///
  /// In en, this message translates to:
  /// **'SETS / 7'**
  String get sets7;

  /// No description provided for @setsFull.
  ///
  /// In en, this message translates to:
  /// **'The set log is full — new sets are not accepted'**
  String get setsFull;

  /// No description provided for @setsKgLine.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 set} other{{n} sets}} • {p0} kg'**
  String setsKgLine(int n, Object? p0);

  /// No description provided for @setsNotInChronicle.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 set} other{{n} sets}} · {p0} kg — not in the chronicle yet'**
  String setsNotInChronicle(int n, Object? p0);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @setupBiometricsFirst.
  ///
  /// In en, this message translates to:
  /// **'First set up biometrics or a PIN on the device'**
  String get setupBiometricsFirst;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more ({p0})'**
  String showMore(Object? p0);

  /// No description provided for @sinceDate.
  ///
  /// In en, this message translates to:
  /// **'since {p0}'**
  String sinceDate(Object? p0);

  /// No description provided for @sixMonthChart.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses over 6 months: {p0}'**
  String sixMonthChart(Object? p0);

  /// No description provided for @sixMonthTrend.
  ///
  /// In en, this message translates to:
  /// **'6-MONTH TREND'**
  String get sixMonthTrend;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @sleepLastNight.
  ///
  /// In en, this message translates to:
  /// **'Sleep last night: {p0} · Health Connect'**
  String sleepLastNight(Object? p0);

  /// No description provided for @sleepValue.
  ///
  /// In en, this message translates to:
  /// **'sleep {p0}'**
  String sleepValue(Object? p0);

  /// No description provided for @snapshotOn.
  ///
  /// In en, this message translates to:
  /// **'snapshot {p0}'**
  String snapshotOn(Object? p0);

  /// No description provided for @sourceLine.
  ///
  /// In en, this message translates to:
  /// **'Source: {p0}'**
  String sourceLine(Object? p0);

  /// No description provided for @sourceAuto.
  ///
  /// In en, this message translates to:
  /// **'the app, from your records'**
  String get sourceAuto;

  /// No description provided for @specifiedIn.
  ///
  /// In en, this message translates to:
  /// **' (specified in {p0})'**
  String specifiedIn(Object? p0);

  /// No description provided for @specifiedInParen.
  ///
  /// In en, this message translates to:
  /// **'{p0} (specified in {p1} of {p2})'**
  String specifiedInParen(Object? p0, Object? p1, Object? p2);

  /// No description provided for @spending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get spending;

  /// No description provided for @spendingByCategory.
  ///
  /// In en, this message translates to:
  /// **'SPENDING BY CATEGORY'**
  String get spendingByCategory;

  /// No description provided for @sphereGym.
  ///
  /// In en, this message translates to:
  /// **'Body · workouts'**
  String get sphereGym;

  /// No description provided for @sphereHealth.
  ///
  /// In en, this message translates to:
  /// **'Body · health, rest'**
  String get sphereHealth;

  /// No description provided for @sphereMind.
  ///
  /// In en, this message translates to:
  /// **'Mind · meaning, goals'**
  String get sphereMind;

  /// No description provided for @sphereWealth.
  ///
  /// In en, this message translates to:
  /// **'Material · money, net worth'**
  String get sphereWealth;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @startCaps.
  ///
  /// In en, this message translates to:
  /// **'START'**
  String get startCaps;

  /// No description provided for @startFromScratch.
  ///
  /// In en, this message translates to:
  /// **'Start from a clean slate'**
  String get startFromScratch;

  /// No description provided for @startOn.
  ///
  /// In en, this message translates to:
  /// **'Start {p0}'**
  String startOn(Object? p0);

  /// No description provided for @startProcessHint.
  ///
  /// In en, this message translates to:
  /// **'Start a process: studying, a training cycle, saving up'**
  String get startProcessHint;

  /// No description provided for @startsOn.
  ///
  /// In en, this message translates to:
  /// **'starts {p0}'**
  String startsOn(Object? p0);

  /// No description provided for @statementExample.
  ///
  /// In en, this message translates to:
  /// **'Date; Amount; Description\n11/18/2026; -450.00; Coffee shop'**
  String get statementExample;

  /// No description provided for @statementImport.
  ///
  /// In en, this message translates to:
  /// **'Statement import'**
  String get statementImport;

  /// No description provided for @statementImportCsv.
  ///
  /// In en, this message translates to:
  /// **'Import statement (CSV)'**
  String get statementImportCsv;

  /// No description provided for @statementImportIntro.
  ///
  /// In en, this message translates to:
  /// **'Export a statement from your bank as CSV and choose the file. Transactions loaded earlier will not repeat. The file is read only on the phone.'**
  String get statementImportIntro;

  /// No description provided for @statementName.
  ///
  /// In en, this message translates to:
  /// **'Statement {p0}'**
  String statementName(Object? p0);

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

  /// No description provided for @statusLine.
  ///
  /// In en, this message translates to:
  /// **'Status: {p0}'**
  String statusLine(Object? p0);

  /// No description provided for @statusLogCaps.
  ///
  /// In en, this message translates to:
  /// **'STATUS LOG'**
  String get statusLogCaps;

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

  /// No description provided for @stepsGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily steps goal'**
  String get stepsGoalTitle;

  /// No description provided for @stepsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Steps per day'**
  String get stepsPerDay;

  /// No description provided for @stepsWeekCaps.
  ///
  /// In en, this message translates to:
  /// **'STEPS THIS WEEK'**
  String get stepsWeekCaps;

  /// No description provided for @todayOngoing.
  ///
  /// In en, this message translates to:
  /// **'today is not over yet'**
  String get todayOngoing;

  /// No description provided for @weekOngoing.
  ///
  /// In en, this message translates to:
  /// **'the last week is not over yet'**
  String get weekOngoing;

  /// No description provided for @stepsWeekChart.
  ///
  /// In en, this message translates to:
  /// **'Steps this week: {p0}'**
  String stepsWeekChart(Object? p0);

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @storageCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'The database check after encryption did not finish — changes are not saved. Restart the app; if that does not help, reset the storage and restore your data from a backup (Settings).'**
  String get storageCheckFailed;

  /// No description provided for @storageRecreated.
  ///
  /// In en, this message translates to:
  /// **'Storage created anew'**
  String get storageRecreated;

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

  /// No description provided for @storageUnavailableCaps.
  ///
  /// In en, this message translates to:
  /// **'STORAGE UNAVAILABLE'**
  String get storageUnavailableCaps;

  /// No description provided for @storageUnavailableShort.
  ///
  /// In en, this message translates to:
  /// **'Storage is unavailable — changes are not saved.'**
  String get storageUnavailableShort;

  /// No description provided for @strengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get strengthMedium;

  /// No description provided for @strengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strengthStrong;

  /// No description provided for @strengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get strengthWeak;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sync'**
  String get syncFailed;

  /// No description provided for @syncInProgress.
  ///
  /// In en, this message translates to:
  /// **'Sync is already in progress'**
  String get syncInProgress;

  /// No description provided for @syncShort.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncShort;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tagAdd.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get tagAdd;

  /// No description provided for @tagNew.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get tagNew;

  /// No description provided for @tagsAndNote.
  ///
  /// In en, this message translates to:
  /// **'Tags and note'**
  String get tagsAndNote;

  /// No description provided for @tagsCaption.
  ///
  /// In en, this message translates to:
  /// **'TAGS'**
  String get tagsCaption;

  /// No description provided for @tagsHelp.
  ///
  /// In en, this message translates to:
  /// **'What happened that day: “coffee after lunch”, “a walk”, “slept badly”'**
  String get tagsHelp;

  /// No description provided for @tagsLine.
  ///
  /// In en, this message translates to:
  /// **'Tags: {p0}'**
  String tagsLine(Object? p0);

  /// No description provided for @tapAgainToClear.
  ///
  /// In en, this message translates to:
  /// **'tap again to clear the goal'**
  String get tapAgainToClear;

  /// No description provided for @tapToRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap to record'**
  String get tapToRecord;

  /// No description provided for @task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @taskCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel task'**
  String get taskCancel;

  /// No description provided for @taskCancelMsg.
  ///
  /// In en, this message translates to:
  /// **'“{p0}” will leave the lists. The task and its history are kept.'**
  String taskCancelMsg(Object? p0);

  /// No description provided for @taskCancelQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel the task?'**
  String get taskCancelQ;

  /// No description provided for @taskCancelledShort.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get taskCancelledShort;

  /// No description provided for @taskDoneRecorded.
  ///
  /// In en, this message translates to:
  /// **'Done — the event is recorded in the log'**
  String get taskDoneRecorded;

  /// No description provided for @taskDoneShort.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get taskDoneShort;

  /// No description provided for @taskMarkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not mark the task'**
  String get taskMarkFailed;

  /// No description provided for @taskNew.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get taskNew;

  /// No description provided for @taskNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Task not saved: check the data'**
  String get taskNotSaved;

  /// No description provided for @tasksCount.
  ///
  /// In en, this message translates to:
  /// **'Tasks · {p0}'**
  String tasksCount(Object? p0);

  /// No description provided for @tasksIntro.
  ///
  /// In en, this message translates to:
  /// **'A task is an intention. “Done” records an event in the log: time, processes and goals are counted from it.'**
  String get tasksIntro;

  /// No description provided for @tasksToday.
  ///
  /// In en, this message translates to:
  /// **'Tasks for today · {p0}'**
  String tasksToday(Object? p0);

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'this month'**
  String get thisMonth;

  /// No description provided for @thisMonthShort.
  ///
  /// In en, this message translates to:
  /// **'this'**
  String get thisMonthShort;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get thisWeek;

  /// No description provided for @thisWeekShort.
  ///
  /// In en, this message translates to:
  /// **'this'**
  String get thisWeekShort;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @timeHours.
  ///
  /// In en, this message translates to:
  /// **'Time, hours'**
  String get timeHours;

  /// No description provided for @timeLine.
  ///
  /// In en, this message translates to:
  /// **'Time: {p0}'**
  String timeLine(Object? p0);

  /// No description provided for @timeMin.
  ///
  /// In en, this message translates to:
  /// **'Time, min'**
  String get timeMin;

  /// No description provided for @timeWithSpec.
  ///
  /// In en, this message translates to:
  /// **'time {p0}{p1}'**
  String timeWithSpec(Object? p0, Object? p1);

  /// No description provided for @timesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 time} other{{n} times}}'**
  String timesCount(int n);

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @toEvents.
  ///
  /// In en, this message translates to:
  /// **'To events'**
  String get toEvents;

  /// No description provided for @todayCaps.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get todayCaps;

  /// No description provided for @tomorrowCap.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrowCap;

  /// No description provided for @tooBigForClipboard.
  ///
  /// In en, this message translates to:
  /// **'{p0} does not fit in the clipboard, and saving to a file is not available here'**
  String tooBigForClipboard(Object? p0);

  /// No description provided for @tooFewDays.
  ///
  /// In en, this message translates to:
  /// **'Fewer than {p0} days with data in the period — too early to compare such numbers.'**
  String tooFewDays(Object? p0);

  /// No description provided for @tooManyAttemptsShort.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait and try again'**
  String get tooManyAttemptsShort;

  /// No description provided for @totalN.
  ///
  /// In en, this message translates to:
  /// **'total: {p0}'**
  String totalN(Object? p0);

  /// No description provided for @totalValue.
  ///
  /// In en, this message translates to:
  /// **'total {p0}'**
  String totalValue(Object? p0);

  /// No description provided for @touches.
  ///
  /// In en, this message translates to:
  /// **'Touches: {p0}'**
  String touches(Object? p0);

  /// No description provided for @transactionsCaps.
  ///
  /// In en, this message translates to:
  /// **'TRANSACTIONS'**
  String get transactionsCaps;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get turnOff;

  /// No description provided for @txAccounting.
  ///
  /// In en, this message translates to:
  /// **'Transaction log'**
  String get txAccounting;

  /// No description provided for @txAccountingHint.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses by category, monthly trend'**
  String get txAccountingHint;

  /// No description provided for @txAdded.
  ///
  /// In en, this message translates to:
  /// **'Transaction added'**
  String get txAdded;

  /// No description provided for @txAddedN.
  ///
  /// In en, this message translates to:
  /// **'Transactions added: {p0}'**
  String txAddedN(Object? p0);

  /// No description provided for @txChanged.
  ///
  /// In en, this message translates to:
  /// **'Transaction changed'**
  String get txChanged;

  /// No description provided for @txDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get txDeleted;

  /// No description provided for @txEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get txEdit;

  /// No description provided for @txJournalFull.
  ///
  /// In en, this message translates to:
  /// **'The transaction log is full — new transactions are not accepted'**
  String get txJournalFull;

  /// No description provided for @txMarkedAsEvent.
  ///
  /// In en, this message translates to:
  /// **'Transaction recorded as an event — it is in the event log'**
  String get txMarkedAsEvent;

  /// No description provided for @txNew.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get txNew;

  /// No description provided for @txRemovedN.
  ///
  /// In en, this message translates to:
  /// **'Transactions removed: {p0}'**
  String txRemovedN(Object? p0);

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @typeResetToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type RESET to confirm'**
  String get typeResetToConfirm;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Restore from archive'**
  String get unarchive;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @undoImport.
  ///
  /// In en, this message translates to:
  /// **'Undo import'**
  String get undoImport;

  /// No description provided for @undoImportMsg.
  ///
  /// In en, this message translates to:
  /// **'The transactions of the import “{p0}” ({p1}) will be removed from the log. The record of the import itself stays.'**
  String undoImportMsg(Object? p0, Object? p1);

  /// No description provided for @undoImportQ.
  ///
  /// In en, this message translates to:
  /// **'Undo the import?'**
  String get undoImportQ;

  /// No description provided for @undoneOn.
  ///
  /// In en, this message translates to:
  /// **'undone {p0}'**
  String undoneOn(Object? p0);

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @usualMinutes.
  ///
  /// In en, this message translates to:
  /// **'Usually lasts, min'**
  String get usualMinutes;

  /// No description provided for @usualMinutesHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. It is filled into the event entry — the time can be changed. Only what is recorded counts.'**
  String get usualMinutesHelp;

  /// No description provided for @valuesByDay.
  ///
  /// In en, this message translates to:
  /// **'Values by day. {p0}'**
  String valuesByDay(Object? p0);

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @versionBuild.
  ///
  /// In en, this message translates to:
  /// **'{p0} (build {p1})'**
  String versionBuild(Object? p0, Object? p1);

  /// No description provided for @versionLine.
  ///
  /// In en, this message translates to:
  /// **'event: {p0} · recorded: {p1}{p2}'**
  String versionLine(Object? p0, Object? p1, Object? p2);

  /// No description provided for @aboutRecord.
  ///
  /// In en, this message translates to:
  /// **'About this record'**
  String get aboutRecord;

  /// No description provided for @versionNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Could not save the new version'**
  String get versionNotSaved;

  /// No description provided for @versionSaved.
  ///
  /// In en, this message translates to:
  /// **'New version saved'**
  String get versionSaved;

  /// No description provided for @versionsSuffix.
  ///
  /// In en, this message translates to:
  /// **' · versions: {p0}'**
  String versionsSuffix(Object? p0);

  /// No description provided for @voidAction.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get voidAction;

  /// No description provided for @voidedShort.
  ///
  /// In en, this message translates to:
  /// **'voided'**
  String get voidedShort;

  /// No description provided for @voidedSuffix.
  ///
  /// In en, this message translates to:
  /// **' · voided {p0}'**
  String voidedSuffix(Object? p0);

  /// No description provided for @volume7.
  ///
  /// In en, this message translates to:
  /// **'VOLUME / 7'**
  String get volume7;

  /// No description provided for @volumeCaps.
  ///
  /// In en, this message translates to:
  /// **'TRAINING VOLUME (weight × reps, kg)'**
  String get volumeCaps;

  /// No description provided for @volumeChart.
  ///
  /// In en, this message translates to:
  /// **'Training volume by {p0}, kg: {p1}'**
  String volumeChart(Object? p0, Object? p1);

  /// No description provided for @volumeSplit7.
  ///
  /// In en, this message translates to:
  /// **'VOLUME SPLIT OVER 7 DAYS'**
  String get volumeSplit7;

  /// No description provided for @wasAmount.
  ///
  /// In en, this message translates to:
  /// **'amount {p0}{p1}'**
  String wasAmount(Object? p0, Object? p1);

  /// No description provided for @wasCategory.
  ///
  /// In en, this message translates to:
  /// **'category “{p0}”'**
  String wasCategory(Object? p0);

  /// No description provided for @wasDate.
  ///
  /// In en, this message translates to:
  /// **'date {p0}'**
  String wasDate(Object? p0);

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
  String wasNote(Object? p0);

  /// No description provided for @wasOutOfNetWorth.
  ///
  /// In en, this message translates to:
  /// **'outside net worth'**
  String get wasOutOfNetWorth;

  /// No description provided for @wasPrefix.
  ///
  /// In en, this message translates to:
  /// **'Was: {p0}'**
  String wasPrefix(Object? p0);

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @weekBefore.
  ///
  /// In en, this message translates to:
  /// **'The week before: {p0}'**
  String weekBefore(Object? p0);

  /// No description provided for @weekReview.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get weekReview;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'weekly'**
  String get weekly;

  /// No description provided for @weeks8Short.
  ///
  /// In en, this message translates to:
  /// **'8 wk'**
  String get weeks8Short;

  /// No description provided for @weightChart.
  ///
  /// In en, this message translates to:
  /// **'Weight, recent measurements, kg: {p0}'**
  String weightChart(Object? p0);

  /// No description provided for @weightGoal.
  ///
  /// In en, this message translates to:
  /// **'Weight goal'**
  String get weightGoal;

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight, kg'**
  String get weightKg;

  /// No description provided for @weightMeasurement.
  ///
  /// In en, this message translates to:
  /// **'Weight measurement'**
  String get weightMeasurement;

  /// No description provided for @weightMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Weight measurements'**
  String get weightMeasurements;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Catenna'**
  String get welcome;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'One place for your body, money, goals and the links between them. All data is stored on your device. The introduction takes a minute — everything can be changed later in Settings.'**
  String get welcomeBody;

  /// No description provided for @whatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get whatHappened;

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get whatToDo;

  /// No description provided for @whatToTrack.
  ///
  /// In en, this message translates to:
  /// **'WHAT TO TRACK'**
  String get whatToTrack;

  /// No description provided for @when.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get when;

  /// No description provided for @whenCaps.
  ///
  /// In en, this message translates to:
  /// **'WHEN'**
  String get whenCaps;

  /// No description provided for @why.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get why;

  /// No description provided for @whyCloseHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional: achieved, no longer relevant, dropped…'**
  String get whyCloseHelp;

  /// No description provided for @withSets.
  ///
  /// In en, this message translates to:
  /// **'with sets'**
  String get withSets;

  /// No description provided for @withoutLinks.
  ///
  /// In en, this message translates to:
  /// **'without links: {p0}'**
  String withoutLinks(Object? p0);

  /// No description provided for @workoutEventNote.
  ///
  /// In en, this message translates to:
  /// **'Sets: {p0} · volume {p1} kg (from the workout log)'**
  String workoutEventNote(Object? p0, Object? p1);

  /// No description provided for @workoutEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout: {p0}'**
  String workoutEventTitle(Object? p0);

  /// No description provided for @workoutLog.
  ///
  /// In en, this message translates to:
  /// **'Workout log'**
  String get workoutLog;

  /// No description provided for @workoutLogHint.
  ///
  /// In en, this message translates to:
  /// **'Set history, progression and volume'**
  String get workoutLogHint;

  /// No description provided for @workoutRecorded.
  ///
  /// In en, this message translates to:
  /// **'Workout recorded as an event'**
  String get workoutRecorded;

  /// No description provided for @workoutRecovery.
  ///
  /// In en, this message translates to:
  /// **'Workout {p0} · {p1} (estimate)'**
  String workoutRecovery(Object? p0, Object? p1);

  /// No description provided for @workoutToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workout'**
  String get workoutToday;

  /// No description provided for @writeBackupToFolder.
  ///
  /// In en, this message translates to:
  /// **'Write a backup to the folder'**
  String get writeBackupToFolder;

  /// No description provided for @yearAgo.
  ///
  /// In en, this message translates to:
  /// **'A year ago'**
  String get yearAgo;

  /// No description provided for @yearPeriod.
  ///
  /// In en, this message translates to:
  /// **'Year / period'**
  String get yearPeriod;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @youDecided.
  ///
  /// In en, this message translates to:
  /// **'You decided: {p0}'**
  String youDecided(Object? p0);

  /// No description provided for @yourConclusion.
  ///
  /// In en, this message translates to:
  /// **'YOUR CONCLUSION'**
  String get yourConclusion;

  /// No description provided for @fillIn.
  ///
  /// In en, this message translates to:
  /// **'Fill in this field'**
  String get fillIn;

  /// No description provided for @numberNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, for example {p0}'**
  String numberNeeded(Object? p0);

  /// No description provided for @rangeAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed: from {p0} to {p1}'**
  String rangeAllowed(Object? p0, Object? p1);

  /// No description provided for @discardQ.
  ///
  /// In en, this message translates to:
  /// **'Close without saving?'**
  String get discardQ;

  /// No description provided for @discardMsg.
  ///
  /// In en, this message translates to:
  /// **'What you entered will be lost.'**
  String get discardMsg;

  /// No description provided for @logCpRestored.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint restored: “{p0}”'**
  String logCpRestored(Object? p0);

  /// No description provided for @textTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least {p0} characters'**
  String textTooShort(Object? p0);

  /// No description provided for @textTooLong.
  ///
  /// In en, this message translates to:
  /// **'At most {p0} characters, now {p1}'**
  String textTooLong(Object? p0, Object? p1);

  /// No description provided for @billNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Not marked: this due date is already paid'**
  String get billNotPaid;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @rule.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get rule;

  /// No description provided for @recurringDeleted.
  ///
  /// In en, this message translates to:
  /// **'Rule deleted; the transactions it created stay'**
  String get recurringDeleted;

  /// No description provided for @txActions.
  ///
  /// In en, this message translates to:
  /// **'Transaction actions'**
  String get txActions;

  /// No description provided for @txToEvent.
  ///
  /// In en, this message translates to:
  /// **'Record as an event'**
  String get txToEvent;

  /// No description provided for @netWorthNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Net worth was not recorded on that day'**
  String get netWorthNotRecorded;

  /// No description provided for @salaryCur.
  ///
  /// In en, this message translates to:
  /// **'Salary, {p0}'**
  String salaryCur(Object? p0);

  /// No description provided for @salaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No points yet. Add a year and a salary, and the chart will appear here.'**
  String get salaryEmpty;

  /// No description provided for @accountActions.
  ///
  /// In en, this message translates to:
  /// **'Account actions'**
  String get accountActions;

  /// No description provided for @ruleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Rule deleted'**
  String get ruleDeleted;

  /// No description provided for @ruleText.
  ///
  /// In en, this message translates to:
  /// **'Text in the description'**
  String get ruleText;

  /// No description provided for @ruleTextHelp.
  ///
  /// In en, this message translates to:
  /// **'Transactions whose description contains it get this category. For example, “Starbucks”'**
  String get ruleTextHelp;

  /// No description provided for @caloriesActive.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get caloriesActive;

  /// No description provided for @weightGoalHelp.
  ///
  /// In en, this message translates to:
  /// **'A note to yourself: it does not affect any calculations'**
  String get weightGoalHelp;

  /// No description provided for @linkNeedsTwoNodes.
  ///
  /// In en, this message translates to:
  /// **'A link needs at least two nodes'**
  String get linkNeedsTwoNodes;

  /// No description provided for @linkSameNode.
  ///
  /// In en, this message translates to:
  /// **'Choose two different nodes'**
  String get linkSameNode;

  /// No description provided for @passwordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match'**
  String get passwordsDiffer;

  /// No description provided for @notCatennaBackupText.
  ///
  /// In en, this message translates to:
  /// **'This is not a Catenna backup: paste the whole text'**
  String get notCatennaBackupText;

  /// No description provided for @restoreFromClipboardQ.
  ///
  /// In en, this message translates to:
  /// **'Restore from the pasted backup?'**
  String get restoreFromClipboardQ;

  /// No description provided for @confirmation.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get confirmation;

  /// No description provided for @resetAdvice.
  ///
  /// In en, this message translates to:
  /// **'Save a backup first: without it, erased data cannot be recovered.'**
  String get resetAdvice;

  /// No description provided for @targetKg.
  ///
  /// In en, this message translates to:
  /// **'Target, kg'**
  String get targetKg;

  /// No description provided for @targetCur.
  ///
  /// In en, this message translates to:
  /// **'Target, {p0}'**
  String targetCur(Object? p0);

  /// No description provided for @deadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get deadline;

  /// No description provided for @checkpointDeleted.
  ///
  /// In en, this message translates to:
  /// **'Checkpoint deleted'**
  String get checkpointDeleted;

  /// No description provided for @chooseDimension.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one dimension'**
  String get chooseDimension;

  /// No description provided for @chooseProcess.
  ///
  /// In en, this message translates to:
  /// **'Choose a process'**
  String get chooseProcess;

  /// No description provided for @milestone.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get milestone;

  /// No description provided for @approxOptional.
  ///
  /// In en, this message translates to:
  /// **'Approximate, optional'**
  String get approxOptional;

  /// No description provided for @graphNothingToBuild.
  ///
  /// In en, this message translates to:
  /// **'No processes or goals yet. Add them, or create a node manually.'**
  String get graphNothingToBuild;

  /// No description provided for @recordNew.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get recordNew;

  /// No description provided for @tasksNoDate.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 more with no date} other{{n} more with no date}}'**
  String tasksNoDate(int n);

  /// No description provided for @tagsLimit.
  ///
  /// In en, this message translates to:
  /// **'No more than {p0} tags per day'**
  String tagsLimit(Object? p0);

  /// No description provided for @checkinNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to save: add a rating, a tag or a note'**
  String get checkinNothing;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @experimentEnded.
  ///
  /// In en, this message translates to:
  /// **'Experiment ended'**
  String get experimentEnded;

  /// No description provided for @ownCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Own categories'**
  String get ownCategoriesTitle;

  /// No description provided for @rulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement rules'**
  String get rulesTitle;

  /// No description provided for @salaryPoint.
  ///
  /// In en, this message translates to:
  /// **'Point'**
  String get salaryPoint;

  /// No description provided for @openExport.
  ///
  /// In en, this message translates to:
  /// **'Readable export'**
  String get openExport;

  /// No description provided for @openExportHint.
  ///
  /// In en, this message translates to:
  /// **'Chronicle, events, transactions and more — for Excel or a text editor; this is not a backup'**
  String get openExportHint;

  /// No description provided for @goalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No goals yet. A goal is a result your events and processes lead to.'**
  String get goalsEmpty;

  /// No description provided for @nodesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 node} other{{n} nodes}}'**
  String nodesCount(int n);

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String daysCount(int n);

  /// No description provided for @arrangedInCircle.
  ///
  /// In en, this message translates to:
  /// **'Nodes arranged in a circle'**
  String get arrangedInCircle;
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
