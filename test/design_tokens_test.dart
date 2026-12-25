import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:catenna/ui/theme.dart';

/// Оформление держится на токенах темы (CLAUDE.md, «Дизайн»): иначе разнобой возвращается с каждым новым экраном.
void main() {
  final files = [
    for (final f in Directory('lib/ui').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart')) f,
    File('lib/ui/theme.dart'),
  ];

  List<String> offenders(RegExp rx, {bool Function(Match m)? bad}) => [
        for (final f in files)
          for (final (i, line) in f.readAsLinesSync().indexed)
            for (final m in rx.allMatches(line))
              if (bad == null || bad(m)) '${f.path}:${i + 1}: ${m.group(0)}',
      ];

  test('размеры шрифта — только из шкалы AppText.scale', () {
    expect(offenders(RegExp(r'fontSize: (\d+(?:\.\d+)?)'), bad: (m) => !AppText.scale.contains(double.parse(m.group(1)!))), isEmpty);
  });

  test('клавиатура не запоминает введённое: у каждого поля enableIMEPersonalizedLearning: false', () {
    var fields = 0;
    for (final f in files) {
      final text = f.readAsStringSync();
      for (final m in RegExp(r'\b(?:TextField|TextFormField|CupertinoTextField)\(\s*(\S+ \S+)').allMatches(text)) {
        fields++;
        expect(m[1], 'enableIMEPersonalizedLearning: false,', reason: f.path);
      }
    }
    expect(fields, greaterThan(15));
  });

  test('экран или лист с полем ввода спрашивает перед закрытием: UnsavedGuard или InputSheet', () {
    // поиск вводить заново нечего; знакомство «Назад» ведёт на шаг и введённое хранит
    const exempt = {'lib/ui/screens/search_screen.dart', 'lib/ui/screens/onboarding_screen.dart'};
    final unguarded = [
      for (final f in files)
        if (!exempt.contains(f.path) && f.readAsStringSync().contains(RegExp(r'\bTextField\(')) && !f.readAsStringSync().contains(RegExp(r'\b(?:UnsavedGuard|InputSheet)\('))) f.path,
    ];
    expect(unguarded, isEmpty);
  });

  test('радиусы — токены AppRadii, а не числа', () {
    expect(offenders(RegExp(r'(?:BorderRadius\.circular|tileDecoration\(radius:) ?\(?\d')), isEmpty);
  });

  test('сообщения — только через showToast: одна полоса, исчезает сама', () {
    expect(offenders(RegExp(r'\bshowSnackBar\(|\bSnackBar\(')).where((o) => !o.startsWith('lib/ui/widgets/toast.dart')), isEmpty);
  });

  test('название экрана и разделов — заголовки (ScreenTitle, Heading): Android узнаёт их по headingLevel, а не по header', () {
    expect(offenders(RegExp(r'\bheader: true')).where((o) => !o.startsWith('lib/ui/widgets/section_header.dart')), isEmpty);
    expect(offenders(RegExp(r'Text\(\s*tr\.\w+, style: AppText\.caption')), isEmpty);
    expect([for (final f in files) if (f.readAsStringSync().contains(RegExp(r'AppBar\(\s*title: (?:const )?Text\('))) f.path], isEmpty);
  });

  test('время выбирается через pickTime: 24 часа, как и показывается', () {
    expect(offenders(RegExp(r'\bshowTimePicker\(')).where((o) => !o.startsWith('lib/ui/widgets/form_dialog.dart')), isEmpty);
  });

  test('цвет текста — из палитры, а не полупрозрачный белый', () {
    expect(offenders(RegExp(r'Colors\.white(?:60|70)\b')), isEmpty);
  });
}
