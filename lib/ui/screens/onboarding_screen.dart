import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../../core/currency.dart';
import '../../core/utils.dart';
import '../../state/app_controller.dart';
import '../widgets/health_actions.dart';
import '../../l10n/l10n.dart';

/// Знакомство: имя, цели дня, деньги (по желанию), подключения и способ старта.
/// Показывается при первом запуске и по кнопке в настройках; данные пользователя не удаляет.
class OnboardingScreen extends StatefulWidget {
  final AppController controller;
  const OnboardingScreen({super.key, required this.controller});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = 4;

  AppController get c => widget.controller;

  final PageController _pageCtrl = PageController();
  int _page = 0;
  bool _demo = false;

  late final TextEditingController _name = TextEditingController(text: c.userName);
  late final TextEditingController _steps = TextEditingController(text: c.stepsGoal == null ? '' : '${c.stepsGoal}');
  late final TextEditingController _protein = TextEditingController(text: c.proteinGoal == null ? '' : '${c.proteinGoal}');
  late final TextEditingController _worth = TextEditingController(text: c.netWorthManual ? '${c.netWorth}' : '');
  late final TextEditingController _income = TextEditingController(text: c.monthlyIncome == 0 ? '' : '${c.monthlyIncome}');
  late final TextEditingController _expense = TextEditingController(text: c.monthlyExpense == 0 ? '' : '${c.monthlyExpense}');

  @override
  void dispose() {
    _pageCtrl.dispose();
    for (final t in [_name, _steps, _protein, _worth, _income, _expense]) {
      t.dispose();
    }
    super.dispose();
  }

  void _go(int page) {
    _pageCtrl.animateToPage(page, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  void _next() => _page < _pages - 1 ? _go(_page + 1) : _finish();

  void _skip() => c.completeOnboarding(userName: _name.text);

  void _finish() {
    c.completeOnboarding(
      userName: _name.text,
      stepsGoal: parseInt(_steps.text),
      proteinGoal: parseInt(_protein.text),
      netWorth: parseAmount(_worth.text),
      income: parseAmount(_income.text),
      expense: parseAmount(_expense.text),
      demo: _demo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _pages - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _skip, child: Text(tr.skip, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
            ),
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                onPageChanged: (i) => setState(() => _page = i),
                children: [_welcome(), _goals(), _money(), _startPage()],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: _page > 0 ? TextButton(onPressed: () => _go(_page - 1), child: Text(tr.back, style: const TextStyle(color: AppColors.muted))) : null,
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int i = 0; i < _pages; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _page ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(color: i == _page ? AppColors.accent : Colors.white24, borderRadius: BorderRadius.circular(AppRadii.bar)),
                          ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(minimumSize: const Size(96, 40)),
                    onPressed: _next,
                    child: Text(last ? tr.start : tr.next, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- страницы ----------------

  Widget _shell(IconData icon, String title, String subtitle, List<Widget> children) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadii.small)),
            child: Icon(icon, color: AppColors.accent, size: 28),
          ),
          const SizedBox(height: 18),
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.4)),
          const SizedBox(height: 22),
          ...children,
        ],
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, {bool numeric = false, int? maxLength}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        enableIMEPersonalizedLearning: false,
        controller: ctrl,
        maxLength: maxLength,
        keyboardType: numeric ? const TextInputType.numberWithOptions(signed: true) : TextInputType.text,
        decoration: InputDecoration(labelText: label, counterText: ''),
      ),
    );
  }

  Widget _welcome() => _shell(
        Icons.auto_awesome,
        tr.welcome,
        tr.welcomeBody,
        [
          // язык — первым: по умолчанию английский, русский выбирается здесь или в настройках
          Wrap(spacing: 8, children: [
            for (final l in kLanguages)
              ChoiceChip(
                key: ValueKey('lang_$l'),
                label: Text(kLanguageNames[l]!),
                selected: widget.controller.language == l,
                selectedColor: AppColors.accent.withValues(alpha: 0.3),
                onSelected: (_) => setState(() => widget.controller.setAppLanguage(l)),
              ),
          ]),
          const SizedBox(height: 8),
          _field(_name, tr.howToAddressYou, maxLength: 40),
        ],
      );

  Widget _goals() => _shell(
        Icons.flag,
        tr.dailyGoals,
        tr.dailyGoalsBody,
        [
          _field(_steps, tr.stepsPerDay, numeric: true),
          _field(_protein, tr.proteinPerDay, numeric: true),
        ],
      );

  Widget _money() => _shell(
        Icons.account_balance_wallet,
        tr.moneyOptional,
        tr.moneyOptionalBody,
        [
          _field(_worth, tr.netWorthCur(cur), numeric: true),
          _field(_income, tr.incomePerMonthCur(cur), numeric: true),
          _field(_expense, tr.expensesPerMonthCur(cur), numeric: true),
        ],
      );

  Widget _startPage() => _shell(
        Icons.rocket_launch,
        tr.almostDone,
        tr.almostDoneBody,
        [
          if (c.healthSupported) ...[
            OutlinedButton.icon(
              onPressed: c.healthSyncing ? null : () => syncHealthWithToast(context, c),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.accent, side: const BorderSide(color: AppColors.accent), minimumSize: const Size(double.infinity, 44)),
              icon: Icon(c.healthEnabled ? Icons.check_circle : Icons.monitor_heart, size: 18),
              label: Text(c.healthEnabled ? tr.healthConnected : tr.healthConnect),
            ),
            const SizedBox(height: 6),
            Text(healthStatusLine(c), style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          ] else
            Text(tr.healthOnAndroid, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          if (c.isBlank) ...[
            const SizedBox(height: 22),
            Text(tr.howToStart, style: AppText.caption),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(label: Text(tr.cleanStart), selected: !_demo, selectedColor: AppColors.accent.withValues(alpha: 0.3), onSelected: (_) => setState(() => _demo = false)),
                ChoiceChip(label: Text(tr.sampleData), selected: _demo, selectedColor: AppColors.accent.withValues(alpha: 0.3), onSelected: (_) => setState(() => _demo = true)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _demo ? tr.sampleDataBody : tr.cleanStartBody,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ],
        ],
      );
}
