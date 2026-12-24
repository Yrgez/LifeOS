import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:material_ui/material_ui.dart';

/// Закрылось окно, лист или экран — время двойного касания нажатия не проходят: закрывающееся окно их уже не ловит,
/// и второе касание по «Сохранить» нажало бы то, что оказалось под ним.
class TapShield extends NavigatorObserver {
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    late final OverlayEntry entry;
    entry = OverlayEntry(builder: (_) => _Shield(onDone: () => entry.remove()));
    navigator?.overlay?.insert(entry);
  }
}

class _Shield extends StatefulWidget {
  final VoidCallback onDone;
  const _Shield({required this.onDone});

  @override
  State<_Shield> createState() => _ShieldState();
}

class _ShieldState extends State<_Shield> with SingleTickerProviderStateMixin {
  // preserve — и при выключенных на телефоне анимациях: второе касание от них не зависит
  late final _time = AnimationController(vsync: this, duration: kDoubleTapTimeout, animationBehavior: AnimationBehavior.preserve);

  @override
  void initState() {
    super.initState();
    unawaited(_time.forward().whenComplete(widget.onDone));
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const AbsorbPointer();
}
