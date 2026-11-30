import 'package:flutter/services.dart';

import '../core/app_log.dart';

/// Личные данные (резервная копия, экспорт) — в буфер обмена с пометкой «конфиденциально»: на Android 13+ система
/// не показывает содержимое в превью буфера, клавиатуры, учитывающие пометку, не держат его в своей истории.
/// Нативная часть — канал `catenna/clipboard` в MainActivity; без неё (тесты, другие платформы, Android до 13) —
/// обычный буфер. Предел размера проверяет вызывающий: большой текст буфер не принимает.
const kClipboardLimit = 200000;

Future<void> copySensitive(String text) async {
  try {
    if (await const MethodChannel('catenna/clipboard').invokeMethod<bool>('copySensitive', {'text': text}) == true) return;
  } on MissingPluginException {
    // нет нативной части — обычный буфер ниже
  } on PlatformException catch (e, st) {
    AppLog.e('ui', 'sensitive clipboard copy failed, falling back to the plain clipboard', e, st, {'code': e.code});
  }
  await Clipboard.setData(ClipboardData(text: text));
}
