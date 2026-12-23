import 'dart:ffi';
import 'dart:io' show Platform;

import '../core/app_log.dart';

/// Время с включения устройства, со сном (`CLOCK_BOOTTIME`): в отличие от часов его нельзя перевести в настройках.
/// Нужны только разности. Синхронно: блокировка решается до первого кадра после возврата.
Duration deviceUptime() {
  if (_native) {
    try {
      final t = Struct.create<_Timespec>();
      if (_clockGettime(_clockBoottime, t.address) == 0) return Duration(seconds: t.seconds, microseconds: t.nanoseconds ~/ 1000);
      AppLog.w('lock', 'device uptime unavailable: the system refused the clock');
    } catch (e, st) {
      AppLog.e('lock', 'device uptime unavailable', e, st);
    }
    _native = false;
  }
  return _fallback.elapsed;
}

bool _native = Platform.isAndroid || Platform.isLinux;

// shortcut: вне Android и Linux — секундомер процесса (может не считать сон устройства); заменить, когда появится iOS или Windows.
final Stopwatch _fallback = Stopwatch()..start();

const _clockBoottime = 7;

final class _Timespec extends Struct {
  @Long()
  external int seconds;
  @Long()
  external int nanoseconds;
}

@Native<Int Function(Int, Pointer<_Timespec>)>(symbol: 'clock_gettime', isLeaf: true)
external int _clockGettime(int clock, Pointer<_Timespec> out);
