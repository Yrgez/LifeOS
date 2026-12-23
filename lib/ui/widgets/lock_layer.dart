import 'dart:async';

import 'package:flutter/services.dart' show SystemNavigator;
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../../security/app_lock.dart';
import '../../l10n/l10n.dart';

/// Слой защиты поверх всего приложения (включая открытые экраны и диалоги):
/// экран блокировки, когда приложение заблокировано, и «шторка» вместо содержимого в списке приложений.
class LockLayer extends StatefulWidget {
  final AppLock lock;
  final Widget child;
  const LockLayer({super.key, required this.lock, required this.child});

  @override
  State<LockLayer> createState() => _LockLayerState();
}

class _LockLayerState extends State<LockLayer> {
  bool _canPop = false; // есть ли что закрыть «Назад» у навигатора под слоем
  bool _locked = false; // последнее состояние, о котором знает система

  @override
  void initState() {
    super.initState();
    _locked = widget.lock.locked;
    widget.lock.addListener(_onLock);
  }

  @override
  void dispose() {
    widget.lock.removeListener(_onLock);
    super.dispose();
  }

  /// Жест «Назад» (Android 13+) система отдаёт приложению, только если оно просит. Под блокировкой — не просит:
  /// жест уводит из приложения, а не закрывает экраны под слоем. Кнопку на прежних версиях ловит [AppLock.didPopRoute].
  void _onLock() {
    if (_locked == widget.lock.locked) return;
    _locked = widget.lock.locked;
    unawaited(SystemNavigator.setFrameworkHandlesBack(!_locked && _canPop));
  }

  @override
  Widget build(BuildContext context) {
    final lock = widget.lock;
    return ListenableBuilder(
      listenable: lock,
      builder: (context, _) => Stack(
        fit: StackFit.expand,
        children: [
          // под блокировкой содержимое остаётся в дереве (состояние экранов сохраняется), но недоступно ничем:
          // ни специальным возможностям (TalkBack читал бы и нажимал элементы под экраном блокировки),
          // ни касаниям, ни фокусу клавиатуры, ни «Назад»
          ExcludeFocus(
            excluding: lock.locked,
            child: ExcludeSemantics(
              excluding: lock.locked,
              child: IgnorePointer(
                ignoring: lock.locked,
                child: NotificationListener<NavigationNotification>(
                  onNotification: (n) {
                    _canPop = n.canHandlePop;
                    return lock.locked; // под блокировкой дальше не идёт: иначе приложение снова попросило бы жест
                  },
                  child: widget.child,
                ),
              ),
            ),
          ),
          if (lock.locked) LockScreen(lock: lock) else if (lock.shielded) const ShieldCover(),
        ],
      ),
    );
  }
}

/// Непрозрачная шторка: в миниатюре приложения в списке недавних видна только она.
class ShieldCover extends StatelessWidget {
  const ShieldCover({super.key});

  @override
  Widget build(BuildContext context) {
    return const Material(
      color: AppColors.background,
      child: Center(child: Icon(Icons.lock_outline, size: 48, color: Colors.white24)),
    );
  }
}

/// Экран блокировки. При появлении сам запрашивает биометрию; если запрос отменён — остаётся кнопка.
class LockScreen extends StatefulWidget {
  final AppLock lock;
  const LockScreen({super.key, required this.lock});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(widget.lock.unlock());
    });
  }

  @override
  Widget build(BuildContext context) {
    final lock = widget.lock;
    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.12), shape: BoxShape.circle),
                  child: const Icon(Icons.lock, color: AppColors.accent, size: 36),
                ),
                const SizedBox(height: 20),
                Text(tr.catennaLocked, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(tr.confirmIdentity, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                if (lock.message != null) ...[
                  const SizedBox(height: 14),
                  Text(lock.message!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.text, fontSize: 13)),
                ],
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(200, 46)),
                  onPressed: lock.authenticating ? null : lock.unlock,
                  icon: const Icon(Icons.fingerprint, color: Colors.black),
                  label: Text(tr.unlock, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
