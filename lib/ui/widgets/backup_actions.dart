import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/app_log.dart';
import '../../core/backup_schedule.dart';
import '../../data/backup_storage.dart';
import '../../security/sensitive_clipboard.dart';
import '../../security/backup_cipher.dart';
import '../../state/app_controller.dart';
import '../../core/text_decoding.dart';
import '../../data/system_file_source.dart';
import '../../data/file_source.dart';
import 'confirm_dialog.dart';
import 'form_dialog.dart';
import 'progress_dialog.dart';
import 'toast.dart';
import '../../l10n/l10n.dart';

/// Предел файла копии: десятилетия журналов — единицы мегабайт; больше — точно не наша копия.
const maxBackupFileBytes = 100 * 1024 * 1024;

/// Можно ли выгружать данные: непрочитанные — нет (файл вышел бы пустым, а выглядел бы как копия); если часть записей
/// повреждена — только когда человек знает, что в файле их не будет.
Future<bool> confirmExportable(BuildContext context, AppController c) async {
  if (!c.loaded) {
    AppLog.w('backup', 'export refused: data was not read');
    showToast(context, tr.exportNotRead);
    return false;
  }
  if (!c.dataDamaged) return true;
  final ok = await confirmDialog(context, title: tr.exportPartialQ, message: tr.exportPartialMsg, confirmLabel: tr.exportPartialAction);
  AppLog.w('backup', ok ? 'exporting partially read data: confirmed' : 'exporting partially read data: declined');
  return ok;
}

/// Новый пароль копии и его повтор: почему не подходит — под своим полем, введённое остаётся.
List<FieldSpec> passwordFields({bool Function(Map<String, String> v)? visibleIf}) {
  String typed = '';
  return [
    FieldSpec('p', tr.password, help: tr.passwordRule, obscure: true, visibleIf: visibleIf, check: (v) {
      typed = v;
      return BackupCipher.isStrongPassphrase(v) ? null : tr.passwordRejected;
    }),
    FieldSpec('p2', tr.repeatPassword, obscure: true, visibleIf: visibleIf, check: (v) => v == typed ? null : tr.passwordsDiffer),
  ];
}

/// Резервная копия: экспорт файлом через системное «Сохранить как» (по умолчанию, где оно есть) или в буфер обмена,
/// по желанию — с шифрованием паролем. Зашифрованная копия — JSON-контейнер AES-256-GCM; без пароля её не прочитать,
/// а пароль не восстановить. Файл не проходит через буфер обмена: его не сохранит история клавиатуры.
Future<void> exportBackup(
  BuildContext context,
  AppController c, {
  BackupCipher cipher = const BackupCipher(useIsolate: true),
  BackupStorage? storage,
}) async {
  if (!await confirmExportable(context, c) || !context.mounted) return;
  final canSave = storage != null && storage is! UnsupportedBackupStorage;
  final r = await showFormDialog(
    context,
    title: tr.backupExport,
    actionLabel: tr.exportAction,
    fields: [
      if (canSave) FieldSpec('dest', tr.backupDestination, initial: 'file', options: {'file': tr.backupToFile, 'clip': tr.backupToClipboard}),
      FieldSpec('mode', tr.format, initial: 'enc', options: {
        'enc': tr.encryptWithPassword,
        'plain': tr.noEncryptionReadable,
      }),
      ...passwordFields(visibleIf: (v) => v['mode'] == 'enc'),
    ],
  );
  if (r == null || !context.mounted) return;

  var text = c.exportBackup();
  final encrypted = r['mode'] == 'enc';
  if (encrypted) {
    try {
      text = await runWithProgress(context, tr.encryptingBackup, () => cipher.encrypt(text, r['p']!));
    } catch (e, st) {
      AppLog.e('backup', 'backup encryption failed', e, st);
      if (context.mounted) showToast(context, tr.encryptBackupFailed);
      return;
    }
    if (!context.mounted) return;
  }
  if (canSave && r['dest'] != 'clip') {
    // неполная копия — под другим именем: полную она не вытеснит из хранимых и через год за полную не сойдёт
    final name = c.dataDamaged ? backupFileName(c.now).replaceFirst('-backup-', '-partial-') : backupFileName(c.now);
    String message;
    try {
      if (!await storage.saveAs(name, utf8.encode(text), 'application/octet-stream')) {
        AppLog.i('backup', 'backup file save cancelled');
        return;
      }
      AppLog.i('backup', 'backup saved to a file', {'encrypted': encrypted, 'chars': text.length});
      message = encrypted ? tr.backupFileSavedEncrypted(name) : tr.backupFileSaved(name);
    } catch (e, st) {
      AppLog.e('backup', 'saving the backup file failed', e, st);
      message = tr.backupSaveFailed;
    }
    if (context.mounted) showToast(context, message);
    return;
  }
  if (text.length > kClipboardLimit) {
    AppLog.w('backup', 'backup does not fit the clipboard', {'chars': text.length, 'limit': kClipboardLimit});
    showToast(context, tr.backupTooBigForClipboard);
    return;
  }
  await copySensitive(text);
  AppLog.i('backup', 'backup copied to the clipboard', {'encrypted': encrypted, 'chars': text.length});
  if (!context.mounted) return;
  showToast(context, encrypted ? tr.encryptedBackupCopied : tr.plainBackupCopied);
}

Future<void> importBackupDialog(BuildContext context, AppController c, {BackupCipher cipher = const BackupCipher(useIsolate: true)}) async {
  final r = await showFormDialog(
    context,
    title: tr.backupImport,
    actionLabel: tr.next,
    fields: [
      FieldSpec('json', tr.pasteBackup, help: tr.plainOrEncrypted, lines: 6,
          check: (v) => v.isEmpty ? tr.fillIn : (v.startsWith('{') ? null : tr.notCatennaBackupText)),
    ],
  );
  if (r == null || !context.mounted) return;
  final ok = await confirmDialog(context, title: tr.restoreFromClipboardQ, message: tr.restoreReplaces, confirmLabel: tr.continueAction, danger: true);
  if (!ok) AppLog.i('backup', 'restore from the clipboard cancelled at confirmation');
  if (!ok || !context.mounted) return;
  await importBackupText(context, c, r['json']!, cipher: cipher);
}

/// Восстановление из файла копии (в том числе автокопии из папки). Файл выбирает человек.
Future<void> restoreFromFile(
  BuildContext context,
  AppController c, {
  FileSource files = const SystemFileSource(maxBytes: maxBackupFileBytes),
  BackupCipher cipher = const BackupCipher(useIsolate: true),
}) async {
  PickedFile? f;
  try {
    f = await files.pickFile();
  } on FileTooLargeException {
    AppLog.w('backup', 'restore file rejected: too large', {'limitBytes': maxBackupFileBytes});
    if (context.mounted) showToast(context, tr.fileTooBigForBackup);
    return;
  } catch (e, st) {
    AppLog.e('backup', 'restore file could not be opened', e, st);
    if (context.mounted) showToast(context, tr.fileOpenFailedShort);
    return;
  }
  if (f == null) return AppLog.i('backup', 'restore file selection cancelled');
  if (!context.mounted) return;
  final d = decodeStatementBytes(f.bytes);
  if (d == null) {
    AppLog.w('backup', 'restore file rejected: not text', {'bytes': f.bytes.length});
    showToast(context, tr.notCatennaBackup);
    return;
  }
  final ok = await confirmDialog(context,
      title: tr.restoreFromQ(f.name), message: tr.restoreReplaces, confirmLabel: tr.continueAction, danger: true);
  if (!ok) AppLog.i('backup', 'restore from file cancelled at confirmation');
  if (!ok || !context.mounted) return;
  await importBackupText(context, c, d.text, cipher: cipher);
}

/// Копия (обычная или зашифрованная) → замена данных. Для зашифрованной спрашивается пароль.
Future<void> importBackupText(BuildContext context, AppController c, String raw, {BackupCipher cipher = const BackupCipher(useIsolate: true)}) async {
  if (c.restoreBlocked) return showToast(context, c.storageProblem ?? tr.storageCheckFailed);
  var text = raw.trim();
  if (BackupCipher.looksEncrypted(text)) {
    String? opened;
    final pr = await showFormDialog(
      context,
      title: tr.backupEncrypted,
      actionLabel: tr.decryptAndReplace,
      danger: true,
      fields: [FieldSpec('p', tr.password, obscure: true, check: checkFilled)],
      // пароль с опечаткой — окно остаётся: файл не приходится выбирать заново
      onSubmit: (v) async {
        try {
          opened = await runWithProgress(context, tr.decryptingProgress, () => cipher.decrypt(text, v['p']!));
          return null;
        } on BackupDecryptException catch (e) {
          AppLog.w('import', 'encrypted backup not opened', {'reason': e.reason.name});
          return switch (e.reason) {
            DecryptFailure.notBackup => tr.backupNotEncrypted,
            DecryptFailure.otherVersion => tr.backupOtherVersion,
            DecryptFailure.badHeader => tr.backupBadHeader,
            DecryptFailure.wrongPassword => tr.backupWrongPassword,
          };
        }
      },
    );
    if (pr == null) return AppLog.i('import', 'encrypted backup: password entry cancelled');
    if (!context.mounted) return;
    text = opened!;
  }

  if (!c.importBackup(text)) return showToast(context, tr.backupReadFailed);
  await c.flush(); // «восстановлено» — только когда записано
  if (context.mounted) showToast(context, c.storageProblem ?? tr.dataRestored);
}
