import 'package:material_ui/material_ui.dart';

import '../../state/app_controller.dart';
import '../theme.dart';

/// Сбой хранилища виден на любом экране, а не только на вкладках: человек, который вводит данные, должен знать, что они не
/// сохраняются. Предупреждение — текстом и значком, не цветом: причина и что делать.
class StorageBanner extends StatelessWidget {
  final AppController controller;
  final Widget child;
  const StorageBanner({super.key, required this.controller, required this.child});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        child: child,
        builder: (context, child) {
          final problem = controller.storageProblem;
          return Column(
            children: [
              if (problem != null)
                Material(
                  color: AppColors.raised,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      key: const ValueKey('storage_banner'),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.error_outline, size: 18, color: AppColors.text),
                          const SizedBox(width: 8),
                          Expanded(child: Text(problem, style: const TextStyle(fontSize: 13, color: AppColors.text))),
                        ],
                      ),
                    ),
                  ),
                ),
              Expanded(
                key: const ValueKey('app_body'), // полоса появляется и исчезает, а открытые экраны остаются
                child: MediaQuery.removePadding(context: context, removeTop: problem != null, child: child!),
              ),
            ],
          );
        },
      );
}
