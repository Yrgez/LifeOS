import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../security/backup_cipher.dart';
import '../../state/app_controller.dart';
import '../../core/text_decoding.dart';
import '../../data/file_selector_source.dart';
import '../../data/file_source.dart';
import 'confirm_dialog.dart';
import 'form_dialog.dart';
import 'progress_dialog.dart';
import 'toast.dart';
import '../../l10n/l10n.dart';

/// Предел файла копии: десятилетия журналов — единицы мегабайт; больше — точно не наша копия.
const maxBackupFileBytes = 100 * 1024 * 1024;

/// Резервная копия: экспорт в буфер обмена (по желанию — с шифрованием паролем) и импорт.
/// Зашифрованная копия — JSON-контейнер AES-256-GCM; без пароля её не прочитать, а пароль не восстановить.
Future<void> exportBackup(BuildContext context, AppController c, {BackupCipher cipher = const BackupCipher(useIsolate: true)}) async {
  final r = await showFormDialog(
    context,
    title: tr.backupExport,
    actionLabel: tr.exportAction,
    fields: [
      FieldSpec('mode', tr.format, initial: 'enc', options: {
        'enc': tr.encryptWithPassword,
        'plain': tr.noEncryptionReadable,
      }),
      FieldSpec('p', tr.password, help: tr.passwordHelp, obscure: true),
      FieldSpec('p2', tr.repeatPassword, obscure: true),
    ],
    validate: (v) => v['mode'] == 'plain' || (v['p']!.length >= BackupCipher.minPassphraseLength && v['p'] == v['p2']),
  );
  if (r == null || !context.mounted) return;

  var text = c.exportBackup();
  final encrypted = r['mode'] == 'enc';
  if (encrypted) {
    try {
      text = await runWithProgress(context, tr.encryptingBackup, () => cipher.encrypt(text, r['p']!));
    } catch (_) {
      if (context.mounted) showToast(context, tr.encryptBackupFailed);
      return;
    }
    if (!context.mounted) return;
  }
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  showToast(context, encrypted ? tr.encryptedBackupCopied : tr.plainBackupCopied);
}

Future<void> importBackupDialog(BuildContext context, AppController c, {BackupCipher cipher = const BackupCipher(useIsolate: true)}) async {
  final r = await showFormDialog(
    context,
    title: tr.backupImport,
    actionLabel: tr.next,
    accent: AppColors.red,
    actionTextColor: Colors.white,
    fields: [FieldSpec('json', tr.pasteBackup, help: tr.plainOrEncrypted, lines: 6)],
    validate: (v) => v['json']!.isNotEmpty,
  );
  if (r == null || !context.mounted) return;
  await importBackupText(context, c, r['json']!, cipher: cipher);
}

/// Восстановление из файла копии (в том числе автокопии из папки). Файл выбирает человек.
Future<void> restoreFromFile(
  BuildContext context,
  AppController c, {
  FileSource files = const FileSelectorSource(maxBytes: maxBackupFileBytes),
  BackupCipher cipher = const BackupCipher(useIsolate: true),
}) async {
  PickedFile? f;
  try {
    f = await files.pickFile();
  } on FileTooLargeException {
    if (context.mounted) showToast(context, tr.fileTooBigForBackup);
    return;
  } catch (_) {
    if (context.mounted) showToast(context, tr.fileOpenFailedShort);
    return;
  }
  if (f == null || !context.mounted) return;
  final d = decodeStatementBytes(f.bytes);
  if (d == null) {
    showToast(context, tr.notCatennaBackup);
    return;
  }
  final ok = await confirmDialog(context,
      title: tr.restoreFromQ(f.name), message: tr.restoreReplaces, confirmLabel: tr.continueAction, danger: true);
  if (!ok || !context.mounted) return;
  await importBackupText(context, c, d.text, cipher: cipher);
}

/// Копия (обычная или зашифрованная) → замена данных. Для зашифрованной спрашивается пароль.
Future<void> importBackupText(BuildContext context, AppController c, String raw, {BackupCipher cipher = const BackupCipher(useIsolate: true)}) async {
  var text = raw.trim();
  if (BackupCipher.looksEncrypted(text)) {
    final pr = await showFormDialog(
      context,
      title: tr.backupEncrypted,
      actionLabel: tr.decryptAndReplace,
      accent: AppColors.red,
      actionTextColor: Colors.white,
      fields: [FieldSpec('p', tr.password, obscure: true)],
      validate: (v) => v['p']!.isNotEmpty,
    );
    if (pr == null || !context.mounted) return;
    try {
      text = await runWithProgress(context, tr.decryptingProgress, () => cipher.decrypt(text, pr['p']!));
    } on BackupDecryptException catch (e) {
      if (context.mounted) showToast(context, e.message);
      return;
    }
    if (!context.mounted) return;
  }

  final ok = c.importBackup(text);
  showToast(context, ok ? tr.dataRestored : tr.backupReadFailed);
}
