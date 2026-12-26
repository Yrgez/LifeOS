import 'package:material_ui/material_ui.dart';

import '../../core/app_log.dart';
import '../../core/app_version.dart';
import '../../core/backup_schedule.dart';
import '../../core/currency.dart';
import '../../core/reminders.dart';
import '../../core/sections.dart';
import '../theme.dart';
import '../../core/open_export.dart';
import '../../core/utils.dart';
import '../../data/app_data.dart';
import '../../security/app_lock.dart';
import '../../data/backup_storage.dart';
import '../../security/auto_backup.dart';
import '../../security/biometric_authenticator.dart';
import '../../security/security_service.dart';
import '../../security/security_settings.dart';
import '../../security/sensitive_clipboard.dart';
import '../../state/app_controller.dart';
import '../../state/reminders.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/backup_actions.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/form_dialog.dart';
import '../widgets/health_actions.dart';
import '../widgets/progress_dialog.dart';
import '../widgets/toast.dart';
import 'statement_import_screen.dart';
import '../../l10n/l10n.dart';
import '../widgets/section_header.dart';

/// Настройки: профиль, цели дня, Health Connect, данные (резервная копия, примеры, сброс), о приложении.
class SettingsScreen extends StatefulWidget {
  final AppController controller;
  final SecurityService security;
  const SettingsScreen({super.key, required this.controller, required this.security});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AppController get c => widget.controller;
  SecurityService get security => widget.security;
  AppLock get lock => widget.security.lock;

  // ---------------- действия ----------------

  Future<void> _editName() async {
    await showFormDialog(
      context,
      title: tr.howToAddressYouTitle,
      actionLabel: tr.save,
      fields: [FieldSpec('n', tr.personName, help: tr.canBeEmpty, initial: c.userName, check: checkText(SettingsOps.maxUserName, optional: true))],
      onSubmit: (v) => c.setUserName(v['n']!) ? null : tr.notSavedCheckFields,
    );
  }

  /// Язык интерфейса: английский (по умолчанию) или русский. Записанное раньше остаётся на языке записи.
  Future<void> _editLanguage() async {
    await showFormDialog(
      context,
      title: tr.language,
      actionLabel: tr.save,
      fields: [FieldSpec('l', tr.language, help: tr.languageHint, initial: c.language, options: kLanguageNames)],
      onSubmit: (v) => v['l'] == c.language || c.setAppLanguage(v['l']!) ? null : tr.notSavedCheckFields,
    );
  }

  Future<void> _editCurrency() async {
    final before = c.currency;
    await showFormDialog(
      context,
      title: tr.mainCurrency,
      actionLabel: tr.save,
      fields: [
        FieldSpec('c', tr.currency, initial: c.currency, options: {for (final x in currencies) x.code: tr.currencyLine(x.symbol, x.name)}),
      ],
      onSubmit: (v) => v['c'] == c.currency || c.setCurrency(v['c']!) ? null : tr.notSavedCheckFields,
    );
    if (mounted && c.currency != before) showToast(context, tr.currencyChanged(cur));
  }

  /// Открытый экспорт: системный диалог «Сохранить как» — человек сам выбирает место (телефон, облако) и имя.
  Future<void> _export(String what, String text, String fileName) async {
    final dot = fileName.lastIndexOf('.');
    final name = 'catenna-${fileName.substring(0, dot)}-${dayKey(c.now)}${fileName.substring(dot)}';
    final storage = security.backup?.storage;
    String? message;
    if (storage != null && storage is! UnsupportedBackupStorage) {
      try {
        if (await storage.saveAs(name, exportFileBytes(name, text), exportMime(name))) {
          message = tr.fileSaved(what, name);
          AppLog.i('ui', 'file exported', {'file': name, 'chars': text.length});
        } else {
          AppLog.i('ui', 'file export cancelled', {'file': name});
        }
      } catch (e, st) {
        AppLog.e('ui', 'file export failed', e, st, {'file': name});
        message = tr.fileSaveFailed(name);
      }
    } else if (text.length > kClipboardLimit) {
      AppLog.w('ui', 'export does not fit the clipboard and saving files is unavailable', {'file': name, 'chars': text.length});
      message = tr.tooBigForClipboard(what);
    } else {
      try {
        await copySensitive(text);
        message = tr.copiedToClipboard(what);
      } catch (e, st) {
        AppLog.e('ui', 'copying an export to the clipboard failed', e, st, {'file': name});
        message = tr.copyFailed(what);
      }
    }
    if (message != null && mounted) showToast(context, message);
  }

  /// Открытый экспорт одним списком: читается без Catenna — Excel, LibreOffice, любой текстовый редактор. Это не резервная копия.
  Future<void> _openExport() async {
    final files = <(String, String, String, String Function())>[
      ('chronicle.md', tr.chronicleMarkdown, tr.chronicleMarkdownHint, c.exportChronicleMarkdown),
      for (final (id, name, hint) in [
        ('events', tr.exportEvents, tr.exportEventsHint),
        ('checkins', tr.exportCheckins, tr.exportCheckinsHint),
        ('transactions', tr.exportTransactions, tr.exportTransactionsHint),
        ('days', tr.exportDays, tr.exportDaysHint),
        ('weights', tr.exportWeight, tr.exportWeightHint),
        ('sets', tr.exportSets, tr.exportSetsHint),
      ])
        ('$id.csv', name, hint, () => c.exportCsv(id)!),
    ];
    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: AppColors.card,
        insetPadding: const EdgeInsets.all(16),
        title: Text(tr.openExport, style: const TextStyle(fontSize: 16)),
        children: [
          for (final (i, f) in files.indexed)
            SimpleDialogOption(
              key: ValueKey('export_${f.$1}'),
              onPressed: () => Navigator.pop(ctx, i),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  Text(f.$3, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                ],
              ),
            ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    final f = files[picked];
    await _exportData(f.$2, f.$4, f.$1);
  }

  Future<void> _exportData(String what, String Function() text, String fileName) async {
    if (!await _confirmed(tr.lockConfirmExport) || !mounted) return;
    if (await confirmExportable(context, c)) await _export(what, text(), fileName);
  }

  Future<void> _editStepsGoal() async {
    await showFormDialog(
      context,
      title: tr.stepsGoalTitle,
      actionLabel: tr.save,
      fields: [FieldSpec('v', tr.stepsPerDay, initial: '${c.stepsGoal ?? ''}', help: tr.emptyNoGoal, numeric: true, check: checkInt(1, 100000, optional: true))],
      onSubmit: (v) => c.setStepsGoal(parseInt(v['v']!)) ? null : tr.notSavedCheckFields,
    );
  }

  Future<void> _editProteinGoal() async {
    await showFormDialog(
      context,
      title: tr.proteinGoalTitle,
      actionLabel: tr.save,
      fields: [FieldSpec('v', tr.gramsPerDay, initial: '${c.proteinGoal ?? ''}', help: tr.emptyNoGoal, numeric: true, check: checkInt(1, 1000, optional: true))],
      onSubmit: (v) => c.setProteinGoal(parseInt(v['v']!)) ? null : tr.notSavedCheckFields,
    );
  }

  // ---------------- напоминания ----------------

  Future<ReminderTime?> _pickTime(ReminderTime t) async {
    final r = await pickTime(context, TimeOfDay(hour: t.hour, minute: t.minute));
    return r == null ? null : ReminderTime(r.hour, r.minute);
  }

  Widget _reminderRow(Reminders r, {required String id, required String title, required String hint, required bool on, required ReminderTime time,
      required ReminderPrefs Function(bool on, ReminderTime t) build}) {
    return SwitchListTile(
      key: ValueKey('reminder_$id'),
      value: on,
      onChanged: (v) => r.update(build(v, time)),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      subtitle: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Text(hint, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          if (on)
            TextButton(
              key: ValueKey('reminder_${id}_time'),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6), minimumSize: const Size(0, 28)),
              onPressed: () async {
                final t = await _pickTime(time);
                if (t != null) await r.update(build(on, t));
              },
              child: Text(tr.atTime(time.label)),
            ),
        ],
      ),
    );
  }

  List<Widget> _reminderTiles(Reminders r) {
    final p = r.prefs;
    final next = r.scheduled.isEmpty ? null : r.scheduled.first;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(tr.remindersIntro,
            style: const TextStyle(color: AppColors.muted, fontSize: 13)),
      ),
      _reminderRow(r,
          id: 'checkin',
          title: tr.checkIn,
          hint: tr.remCheckinWhen,
          on: p.checkIn,
          time: p.checkInTime,
          build: (on, t) => ReminderPrefs(checkIn: on, checkInTime: t, bills: p.bills, billsTime: p.billsTime, review: p.review, reviewTime: p.reviewTime)),
      _reminderRow(r,
          id: 'bills',
          title: tr.billDeadlines,
          hint: tr.remBillsWhen,
          on: p.bills,
          time: p.billsTime,
          build: (on, t) => ReminderPrefs(checkIn: p.checkIn, checkInTime: p.checkInTime, bills: on, billsTime: t, review: p.review, reviewTime: p.reviewTime)),
      _reminderRow(r,
          id: 'review',
          title: tr.weekReview,
          hint: tr.remReviewWhen,
          on: p.review,
          time: p.reviewTime,
          build: (on, t) => ReminderPrefs(checkIn: p.checkIn, checkInTime: p.checkInTime, bills: p.bills, billsTime: p.billsTime, review: on, reviewTime: t)),
      if (p.any && !r.permitted)
        ListTile(
          key: const ValueKey('reminders_denied'),
          leading: const Icon(Icons.notifications_off_outlined, color: AppColors.text, size: 20),
          title: Text(tr.notificationsDenied, style: const TextStyle(fontSize: 13, color: AppColors.text)),
          subtitle: Text(tr.allowNotificationsHint, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          trailing: TextButton(onPressed: r.requestPermission, child: Text(tr.allow)),
        )
      else if (next != null)
        Padding(
          key: const ValueKey('reminders_next'),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Text(tr.nextReminder(fmtDate(next.at), fmtTime(next.at), next.title), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        ),
    ];
  }

  // ---------------- автоматическая резервная копия ----------------

  static Map<int, String> get _intervalLabels => {1: tr.daily, 7: tr.weekly, 30: tr.monthly};

  Future<void> _backupPassword(AutoBackup b) async {
    final r = await showFormDialog(context, title: tr.backupPassword, actionLabel: tr.save, fields: passwordFields());
    if (r == null || !mounted) return;
    await b.setPassword(r['p']!);
    if (mounted) showToast(context, tr.passwordSaved);
  }

  Future<void> _backupNow(AutoBackup b) async {
    final r = await runWithProgress(context, tr.backingUp, b.runNow);
    if (!mounted) return;
    showToast(context, switch (r) {
      BackupOutcome.done => tr.backupWritten(b.lastFile),
      BackupOutcome.notConfigured => tr.chooseFolderAndPassword,
      BackupOutcome.noAccess => tr.noFolderAccess,
      BackupOutcome.failed => tr.backupNotWritten(b.error ?? tr.errorShort),
    });
  }

  Future<void> _backupDisable(AutoBackup b) async {
    if (!await _confirmed(tr.lockConfirmProtection) || !mounted) return;
    final ok = await confirmDialog(context,
        title: tr.disableAutoBackupQ,
        message: tr.disableAutoBackupMsg,
        confirmLabel: tr.turnOff,
        danger: true);
    if (ok) await b.disable();
  }

  List<Widget> _backupTiles(AutoBackup? b) {
    final save = _tile(Icons.upload_file, tr.backupExport, tr.backupExportHint, onTap: () async {
      if (!await _confirmed(tr.lockConfirmExport) || !mounted) return;
      await exportBackup(context, c, cipher: security.backupCipher, storage: security.backup?.storage);
    });
    final paste = _tile(Icons.content_paste, tr.copyFromClipboard, tr.copyFromClipboardHint, onTap: () async {
      if (await _confirmed(tr.lockConfirmReplace) && mounted) await importBackupDialog(context, c, cipher: security.backupCipher);
    });
    final restore = _tile(Icons.settings_backup_restore, tr.restoreFromFile, tr.restoreFromFileHint,
        onTap: () async {
      if (await _confirmed(tr.lockConfirmReplace) && mounted) await restoreFromFile(context, c, cipher: security.backupCipher);
    });
    if (b == null || !b.supported) return [save, restore, paste];
    final now = c.now;
    final days = daysSinceBackup(b.lastAt, now);
    final status = b.lastAt == null
        ? tr.noBackupsYet
        : tr.lastBackupLine(fmtDate(b.lastAt!), fmtTime(b.lastAt!), days != null && days > 0 ? tr.daysAgoParen(days) : '');
    return [
      save,
      restore,
      paste,
      Padding(
        key: const ValueKey('backup_status'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr.autoBackupIntro(backupKeepCount),
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(status, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            if (b.error != null) Text(tr.failedWith(b.error), style: const TextStyle(color: AppColors.text, fontSize: 13)),
          ],
        ),
      ),
      _tile(Icons.folder_outlined, tr.backupFolder, b.folder == null ? tr.notChosen : (b.folderName ?? tr.chosen),
          onTap: () async {
        if (!await _confirmed(tr.lockConfirmProtection)) return;
        final ok = await b.chooseFolder();
        if (!mounted) return;
        if (ok == null) showToast(context, tr.folderChoiceFailed);
        if (ok == true && b.configured && b.lastAt == null) await _backupNow(b);
      }),
      _tile(Icons.password, tr.backupPasswordShort, b.hasPassword ? tr.passwordSet : tr.passwordNotSet,
          onTap: () async {
        if (!await _confirmed(tr.lockConfirmProtection)) return;
        await _backupPassword(b);
        if (mounted && b.configured && b.lastAt == null) await _backupNow(b);
      }),
      _tile(
        Icons.schedule,
        tr.howOften,
        tr.onAppOpen,
        trailing: DropdownButton<int>(
          key: const ValueKey('backup_interval'),
          value: b.intervalDays,
          underline: const SizedBox.shrink(),
          items: [for (final d in backupIntervalOptions) DropdownMenuItem(value: d, child: Text(_intervalLabels[d]!, style: const TextStyle(fontSize: 13)))],
          onChanged: (v) => v == null ? null : b.setInterval(v),
        ),
      ),
      _tile(Icons.backup_outlined, tr.backupNow, b.configured ? tr.writeBackupToFolder : tr.needFolderAndPassword,
          onTap: b.configured && !b.running ? () => _backupNow(b) : null),
      if (b.folder != null || b.hasPassword) _tile(Icons.cloud_off_outlined, tr.disableAutoBackup, tr.forgetFolderAndPassword, onTap: () => _backupDisable(b)),
    ];
  }

  Future<void> _loadDemo() async {
    if (!await _confirmed(tr.lockConfirmReplace) || !mounted) return;
    final ok = await confirmDialog(
      context,
      title: tr.loadSampleDataQ,
      message: tr.loadSampleDataMsg,
      confirmLabel: tr.replace,
      danger: true,
    );
    if (!ok || !mounted) return;
    c.resetAllData(demo: true);
    showToast(context, tr.sampleDataLoaded);
  }

  /// Стереть всё — только набрав слово целиком: случайное касание не пройдёт.
  FieldSpec _resetWordField(String help) =>
      FieldSpec('w', tr.confirmation, help: help, check: (v) => v.toUpperCase() == tr.resetWord ? null : tr.typeResetToConfirm);

  Future<void> _reset() async {
    if (!await _confirmed(tr.lockConfirmReplace) || !mounted) return;
    final r = await showFormDialog(
      context,
      title: tr.resetAllData,
      actionLabel: tr.reset,
      danger: true,
      footer: tr.resetAdvice,
      fields: [_resetWordField(tr.typeResetToConfirm)],
    );
    if (r == null || !mounted) return;
    c.resetAllData();
    showToast(context, tr.dataReset);
  }

  static const _optionPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 14); // строка выбора — не ниже 48 px

  /// Журнал диагностики: сохранить файлом (или в буфер, где файлом нельзя) либо очистить.
  Future<void> _logActions() async {
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: AppColors.card,
        title: Text(tr.diagnosticLog, style: const TextStyle(fontSize: 16)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(tr.logActionsHint, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ),
          SimpleDialogOption(padding: _optionPadding, onPressed: () => Navigator.pop(ctx, 'save'), child: Text(tr.logSaveFile)),
          SimpleDialogOption(padding: _optionPadding, onPressed: () => Navigator.pop(ctx, 'clear'), child: Text(tr.logClear)),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'save') {
      AppLog.i('ui', 'diagnostic log exported', {'lines': AppLog.recent.length});
      await _export(tr.diagnosticLog, AppLog.export(), 'diagnostics.txt');
    } else {
      AppLog.clear();
      setState(() {});
      showToast(context, tr.logCleared);
    }
  }

  void _restartOnboarding() {
    Navigator.of(context).pop(); // закрыть настройки: знакомство показывается поверх основной оболочки
    c.restartOnboarding();
  }

  // ---------------- безопасность ----------------

  Future<void> _toggleLock(bool value) async {
    final out = await lock.setEnabled(value);
    if (!mounted) return;
    switch (out) {
      case AuthOutcome.success:
        showToast(context, value ? tr.lockEnabled : tr.lockDisabled);
        // момент, когда человек выбрал приватность: блокировка закрывает экран, а не данные — предложить и шифрование
        if (value && security.encryptionSupported && !security.encrypted) {
          final ok = await confirmDialog(context, title: tr.encryptAlsoQ, message: tr.encryptAlsoMsg, confirmLabel: tr.encrypt);
          AppLog.i('crypto', ok ? 'encryption accepted after enabling the lock' : 'encryption declined after enabling the lock');
          if (ok && mounted) await _runEncryption(true);
        }
      case AuthOutcome.notAvailable:
        showToast(context, lock.message ?? tr.setupBiometricsFirst);
      case AuthOutcome.lockedOut || AuthOutcome.failed || AuthOutcome.cancelled:
        _authRefused(out);
    }
  }

  void _authRefused(AuthOutcome out) {
    if (out == AuthOutcome.lockedOut) showToast(context, tr.tooManyAttemptsShort);
    if (out == AuthOutcome.failed) showToast(context, tr.authFailedShort);
  }

  /// Личность подтверждена (или блокировка выключена): можно выносить данные или ослаблять защиту.
  Future<bool> _confirmed(String reason) async {
    final out = await lock.confirm(reason);
    if (!mounted) return false;
    _authRefused(out);
    return out == AuthOutcome.success;
  }

  static String _timeoutLabel(int sec) {
    switch (sec) {
      case 0:
        return tr.lockImmediately;
      case 30:
        return tr.lockAfter30s;
      case 60:
        return tr.lockAfter1m;
      case 300:
        return tr.lockAfter5m;
      default:
        return tr.secondsShort(sec);
    }
  }

  Future<void> _pickTimeout() async {
    final r = await showFormDialog(
      context,
      title: tr.lockApp,
      actionLabel: tr.save,
      fields: [
        FieldSpec('t', tr.afterBackground, initial: '${lock.timeoutSec}', options: {
          for (final t in SecuritySettings.timeoutOptions) '$t': _timeoutLabel(t),
        }),
      ],
    );
    if (r == null || !mounted) return;
    final sec = int.parse(r['t']!);
    if (sec > lock.timeoutSec && !await _confirmed(tr.lockConfirmProtection)) return; // позже — значит слабее
    if (!await lock.setTimeout(sec) && mounted) showToast(context, tr.lockNotSaved);
  }

  Future<void> _toggleScreenProtection(bool value) async {
    if (!await lock.setScreenProtection(value) && mounted) showToast(context, tr.lockNotSaved);
  }

  Future<void> _toggleEncryption(bool value) async {
    final ok = await confirmDialog(
      context,
      title: value ? tr.encryptDbQ : tr.decryptDbQ,
      message: value
          ? tr.encryptDbMsg
          : tr.decryptDbMsg,
      confirmLabel: value ? tr.encrypt : tr.decrypt,
      danger: !value,
    );
    if (!ok || !mounted) return;
    if (!value && !await _confirmed(tr.lockConfirmProtection)) return;
    await _runEncryption(value);
  }

  Future<void> _runEncryption(bool value) async {
    final res = await runWithProgress(context, value ? tr.encrypting : tr.decrypting, () => security.setEncryption(value));
    if (!mounted) return;
    showToast(context, res.ok ? (value ? tr.dbEncrypted : tr.encryptionRemoved) : (res.message ?? tr.encChangeFailedShort));
  }

  Future<void> _resetStorage() async {
    if (!await _confirmed(tr.lockConfirmReplace) || !mounted) return;
    final r = await showFormDialog(
      context,
      title: tr.resetStorage,
      actionLabel: tr.deleteAndStartOver,
      danger: true,
      fields: [_resetWordField(tr.resetStorageField)],
    );
    if (r == null || !mounted) return;
    final res = await runWithProgress(context, tr.resettingStorage, security.resetStorage);
    if (!mounted) return;
    showToast(context, res.ok ? tr.storageRecreated : (res.message ?? tr.resetFailed));
  }

  // ---------------- построение ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(tr.settings),
        backgroundColor: AppColors.panel,
        elevation: 0,
      ),
      body: ListenableBuilder(listenable: Listenable.merge([c, security, lock, if (security.backup != null) security.backup!, if (security.reminders != null) security.reminders!]), builder: (context, _) => _content()),
    );
  }

  Widget _content() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (c.loadFailed && security.encryptionSupported)
          _section(tr.storageUnavailableCaps, [
            _tile(Icons.error_outline, tr.resetStorage, tr.resetStorageHint, danger: true, onTap: _resetStorage),
          ]),
        _section(tr.profileCaps, [
          _tile(Icons.person, tr.personName, c.userName.isEmpty ? tr.notSet : c.userName, onTap: _editName),
          _tile(Icons.translate, tr.language, kLanguageNames[c.language]!, onTap: _editLanguage),
          _tile(Icons.currency_exchange, tr.currency, tr.currencyLine(currentCurrency.symbol, currentCurrency.name), onTap: _editCurrency),
        ]),
        _section(tr.dailyGoalsCaps, [
          _tile(Icons.directions_walk, tr.steps, c.stepsGoal == null ? tr.notSet : fmtMoney(c.stepsGoal!), onTap: _editStepsGoal),
          _tile(Icons.restaurant, tr.proteinG, c.proteinGoal == null ? tr.notSet : '${c.proteinGoal}', onTap: _editProteinGoal),
        ]),
        _section(tr.healthCaps, [
          if (!c.healthSupported)
            _tile(Icons.monitor_heart, 'Health Connect', tr.healthAndroidOnly)
          else ...[
            _tile(
              Icons.monitor_heart,
              'Health Connect',
              healthStatusLine(c),
              trailing: c.healthSyncing
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent))
                  : Text(c.healthEnabled ? tr.syncShort : tr.connectAction, style: const TextStyle(color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.bold)),
              onTap: c.healthSyncing ? null : () => syncHealthWithToast(context, c),
            ),
            if (c.healthEnabled) _tile(Icons.link_off, tr.disableSync, tr.permissionStays, onTap: c.disconnectHealth),
          ],
        ]),
        if (security.reminders != null && security.reminders!.supported) _section(tr.remindersCaps, _reminderTiles(security.reminders!)),
        _section(tr.securityCaps, [
          _switchTile(
            Icons.lock,
            tr.appLock,
            lock.enabled ? tr.appLockOnHint : tr.appLockOffHint,
            lock.enabled,
            _toggleLock,
          ),
          if (lock.enabled) _tile(Icons.timer, tr.lockAfter, _timeoutLabel(lock.timeoutSec), onTap: _pickTimeout),
          if (lock.enabled) _tile(Icons.lock_clock, tr.lockNow, tr.lockNowHint, onTap: lock.lockNow),
          _switchTile(
            Icons.visibility_off,
            tr.hideContent,
            tr.hideContentHint,
            lock.screenProtection,
            _toggleScreenProtection,
          ),
          if (security.encryptionSupported)
            _switchTile(
              Icons.enhanced_encryption,
              tr.encryptDb,
              security.encrypted ? tr.encryptOnHint : tr.encryptOffHint,
              security.encrypted,
              security.busy ? null : _toggleEncryption,
            ),
        ]),
        // всё о копиях — вместе: сохранить, восстановить, автокопия
        _section(tr.backupCaps, _backupTiles(security.backup)),
        _section(tr.dataCaps, [
          _tile(Icons.file_download_outlined, tr.importBankStatement, tr.importBankStatementHint,
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StatementImportScreen(controller: c)))),
          _tile(Icons.table_chart_outlined, tr.openExport, tr.openExportHint, onTap: _openExport),
          _tile(Icons.auto_awesome, tr.loadSampleData, tr.loadSampleDataHint, onTap: _loadDemo),
          _tile(Icons.delete_forever, tr.resetAllData, tr.startFromScratch, danger: true, onTap: _reset),
        ]),
        _section(tr.sectionsCaps, [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(tr.sectionsHelp,
                style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ),
          for (final s in Sections.all)
            adaptiveSwitchTile(
              context,
              key: ValueKey('section_${s.id}'),
              value: c.isShown(s.id),
              onChanged: (v) => c.setSectionShown(s.id, v),
              title: Text(s.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: Text(s.where, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
            ),
        ]),
        _section(tr.aboutCaps, [
          _tile(Icons.info_outline, tr.version, appVersionLabel()),
          _tile(Icons.waving_hand, tr.redoOnboarding, tr.redoOnboardingHint, onTap: _restartOnboarding),
          _tile(Icons.storage, tr.dataFormat, tr.dataFormatLine(kSchemaVersion)),
          _tile(Icons.bug_report, tr.diagnosticLog, tr.diagnosticLogHint(AppLog.recent.length, AppLog.warnings, AppLog.errors), onTap: _logActions),
        ]),
      ],
    );
  }

  Widget _section(String title, List<Widget> tiles) {
    return HeadedBlock(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: Heading(title),
            ),
            Material(
              color: AppColors.card,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.small),
                side: const BorderSide(color: Colors.white10),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < tiles.length; i++) ...[
                    if (i > 0) const Divider(height: 1, color: Colors.white10, indent: 16, endIndent: 16),
                    tiles[i],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchTile(IconData icon, String title, String subtitle, bool value, ValueChanged<bool>? onChanged) {
    return adaptiveSwitchTile(
      context,
      // значок — украшение: при крупном шрифте его место нужнее тексту
      secondary: tightLayout(context) ? null : Icon(icon, color: AppColors.muted, size: 20),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
      value: value,
      activeThumbColor: AppColors.accent,
      onChanged: onChanged,
    );
  }

  Widget _tile(IconData icon, String title, String subtitle, {VoidCallback? onTap, Widget? trailing, bool danger = false}) {
    final color = danger ? AppColors.red : Colors.white;
    final text = Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 11));
    final below = trailing != null && tightLayout(context); // тесно — значение под названием: справа оно рвало бы слова
    return ListTile(
      leading: tightLayout(context) ? null : Icon(icon, color: danger ? AppColors.red : AppColors.muted, size: 20),
      title: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
      subtitle: below ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: 4), trailing]) : text,
      trailing: below ? null : trailing ?? (onTap != null ? const Icon(Icons.chevron_right, color: AppColors.muted) : null),
      onTap: onTap,
    );
  }
}
