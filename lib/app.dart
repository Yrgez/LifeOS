import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'l10n/l10n.dart';
import 'security/security_service.dart';
import 'state/app_controller.dart';
import 'ui/app_shell.dart';
import 'ui/widgets/lock_layer.dart';

class CatennaApp extends StatelessWidget {
  final AppController controller;
  final SecurityService security;

  CatennaApp({super.key, required this.controller, SecurityService? security}) : security = security ?? SecurityService.disabled();

  @override
  Widget build(BuildContext context) {
    // язык приложения — и для системных текстов: календари, «Назад», «Показать меню»; их же читает TalkBack
    return ValueListenableBuilder<String>(
      valueListenable: languageListenable,
      builder: (context, language, _) => MaterialApp(
        title: 'Catenna',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        locale: Locale(language),
        supportedLocales: [for (final l in kLanguages) Locale(l)],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        // слой блокировки — над всем приложением, включая открытые экраны и диалоги
        builder: (context, child) => LockLayer(lock: security.lock, child: child ?? const SizedBox()),
        home: MainNavigationScreen(controller: controller, security: security),
      ),
    );
  }
}
