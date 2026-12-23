import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/app_log.dart';
import '../../core/currency.dart';
import '../../core/finance_categories.dart';
import '../../core/statement_import.dart';
import '../../core/text_decoding.dart';
import '../theme.dart';
import '../../core/utils.dart';
import '../../data/system_file_source.dart';
import '../../data/file_source.dart';
import '../../state/app_controller.dart';
import '../widgets/adaptive_pair.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/form_dialog.dart';
import '../widgets/toast.dart';
import '../../l10n/l10n.dart';

/// Импорт банковской выписки (CSV): файл или текст из буфера → колонки → предпросмотр → импорт.
/// Внизу — прежние импорты с отменой. Файл читается только в память и никуда не отправляется.
class StatementImportScreen extends StatefulWidget {
  /// Больше — точно не выписка за разумный период (и не стоит держать в памяти).
  static const maxFileBytes = 5 * 1024 * 1024;

  final AppController controller;
  final FileSource files;
  const StatementImportScreen({super.key, required this.controller, this.files = const SystemFileSource(maxBytes: maxFileBytes)});

  @override
  State<StatementImportScreen> createState() => _StatementImportScreenState();
}

class _StatementImportScreenState extends State<StatementImportScreen> {
  AppController get c => widget.controller;
  final _text = TextEditingController();
  final _name = TextEditingController();
  ColumnMapping _mapping = const ColumnMapping();
  List<String> _header = const [];
  List<List<String>> _rows = const [];
  String _expenseCat = 'other_exp';
  String _incomeCat = 'other_inc';
  bool _affectsNetWorth = false;
  String? _source; // «файл.csv · Windows-1251» или «из буфера обмена»

  @override
  void dispose() {
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  void _analyze() {
    final t = parseCsvTable(_text.text);
    setState(() {
      _header = t.header;
      _rows = t.rows;
      _mapping = detectMapping(t.header, t.rows);
    });
  }

  Future<void> _pickFile() async {
    PickedFile? f;
    try {
      f = await widget.files.pickFile();
    } on FileTooLargeException {
      AppLog.w('import', 'statement file rejected: too large');
      if (mounted) showToast(context, tr.fileTooBig);
      return;
    } catch (e, st) {
      AppLog.e('import', 'statement file could not be opened', e, st);
      if (mounted) showToast(context, tr.fileOpenFailed);
      return;
    }
    if (f == null) return AppLog.i('import', 'statement file selection cancelled');
    if (!mounted) return;
    if (f.bytes.length > StatementImportScreen.maxFileBytes) {
      AppLog.w('import', 'statement file rejected: too large', {'bytes': f.bytes.length});
      showToast(context, tr.fileTooBig);
      return;
    }
    final d = decodeStatementBytes(f.bytes);
    if (d == null) {
      AppLog.w('import', 'statement file rejected: not text', {'bytes': f.bytes.length});
      showToast(context, tr.notTextCsv);
      return;
    }
    _text.text = d.text;
    final dot = f.name.lastIndexOf('.');
    _name.text = (dot > 0 ? f.name.substring(0, dot) : f.name).trim();
    if (_name.text.isEmpty) _name.text = tr.statementName(fmtDate(c.now));
    _source = '${f.name} · ${d.encoding}';
    _analyze();
    AppLog.i('import', 'statement file read', {
      'bytes': f.bytes.length, 'encoding': d.encoding, 'columns': _header.length, 'mappingComplete': _mapping.isComplete,
    });
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final s = data?.text ?? '';
    if (s.trim().isEmpty) {
      AppLog.w('import', 'statement paste: clipboard has no text');
      if (mounted) showToast(context, tr.clipboardEmpty);
      return;
    }
    _text.text = s;
    if (_name.text.trim().isEmpty) _name.text = tr.statementName(fmtDate(c.now));
    _source = tr.fromClipboard;
    _analyze();
  }

  void _import() {
    final id = c.importStatement(_text.text, _mapping,
        name: _name.text, expenseCategory: _expenseCat, incomeCategory: _incomeCat, affectsNetWorth: _affectsNetWorth);
    if (id == null) {
      showToast(context, tr.importFailed);
      return;
    }
    final imp = c.statementImports.firstWhere((x) => x.id == id);
    showToast(context, tr.txAddedN(imp.added));
    setState(() {
      _text.clear();
      _source = null;
      _header = const [];
      _rows = const [];
      _mapping = const ColumnMapping();
    });
  }

  /// Правило из частого описания: «Пятёрочка» → выбранная категория. Применяется к этому и будущим импортам.
  Future<void> _ruleFor(String pattern) async {
    final r = await showFormDialog(
      context,
      title: tr.ruleFor(pattern),
      actionLabel: tr.remember,
      accent: AppColors.accent,
      fields: [
        FieldSpec('p', tr.ruleIfContains, initial: pattern),
        FieldSpec('c', tr.category, initial: 'food', options: {
          for (final x in pickableFinCategories()) x.id: '${x.isIncome ? tr.income : tr.expense} • ${x.name}',
        }),
      ],
      validate: (v) => v['p']!.trim().length >= 2,
    );
    if (r == null || !mounted) return;
    if (c.addImportRule(r['p']!, r['c']!) == null) {
      showToast(context, tr.ruleNotSaved);
      return;
    }
    setState(() {});
  }

  Future<void> _undo(String id, String name, int added) async {
    final ok = await confirmDialog(context,
        title: tr.undoImportQ,
        message: tr.undoImportMsg(name, added),
        confirmLabel: tr.undoImport,
        danger: true);
    if (!ok || !mounted) return;
    final n = c.undoImport(id);
    if (n != null) showToast(context, tr.txRemovedN(n));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr.statementImport), backgroundColor: AppColors.panel, elevation: 0),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text(
              tr.statementImportIntro,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const ValueKey('import_file'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(46)),
              onPressed: _pickFile,
              icon: const Icon(Icons.folder_open_outlined),
              label: Text(tr.chooseFile),
            ),
            TextButton.icon(
              key: const ValueKey('import_paste'),
              onPressed: _paste,
              icon: const Icon(Icons.content_paste, size: 18),
              label: Text(tr.orPasteFromClipboard),
            ),
            if (_source != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(tr.sourceLine(_source), key: const ValueKey('import_source'), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ),
            TextField(
              enableIMEPersonalizedLearning: false,
              key: const ValueKey('import_text'),
              controller: _text,
              minLines: 3,
              maxLines: 6,
              style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
              decoration: InputDecoration(hintText: tr.statementExample),
              onChanged: (_) {
                _source = null; // текст правят руками — источник уже не файл
                _analyze();
              },
            ),
            if (_header.isNotEmpty) ..._mappingSection(),
            if (_mapping.isComplete) ..._previewSection(),
            ..._history(),
          ],
        ),
      ),
    );
  }

  // ---------------- колонки ----------------

  /// Подпись и выбор в строку; при крупном шрифте подпись — над выбором, иначе её слова рвались бы посередине.
  Widget _pickerRow(String label, Widget picker) {
    final text = Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13));
    if (largeText(context)) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [const SizedBox(height: 8), text, picker]);
    return Row(children: [SizedBox(width: 110, child: text), Expanded(child: picker)]);
  }

  Widget _columnPicker(String label, int? value, ValueChanged<int?> onChanged, {Key? key}) => _pickerRow(
        label,
        DropdownButton<int?>(
          key: key,
          isExpanded: true,
          value: value != null && value < _header.length ? value : null,
          items: [
            const DropdownMenuItem<int?>(value: null, child: Text('—')),
            for (var i = 0; i < _header.length; i++)
              DropdownMenuItem<int?>(value: i, child: Text(_header[i].isEmpty ? tr.columnN(i + 1) : _header[i], overflow: TextOverflow.ellipsis)),
          ],
          onChanged: onChanged,
        ),
      );

  List<Widget> _mappingSection() => [
        const SizedBox(height: 16),
        Text(tr.columnsCaps, style: AppText.caption),
        Text(tr.columnsRecognized, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        _columnPicker(
            tr.columnDate,
            _mapping.date,
            (v) => setState(() => _mapping = _mapping.copyWith(date: () => v, monthFirst: detectMonthFirst(columnValues(_rows, v)))),
            key: const ValueKey('map_date')),
        if (hasOrderedDates(columnValues(_rows, _mapping.date)))
          _pickerRow(
            tr.dateOrder,
            DropdownButton<bool>(
              key: const ValueKey('map_date_order'),
              isExpanded: true,
              value: _mapping.monthFirst,
              items: [DropdownMenuItem(value: false, child: Text(tr.dateDayFirst)), DropdownMenuItem(value: true, child: Text(tr.dateMonthFirst))],
              onChanged: (v) => setState(() => _mapping = _mapping.copyWith(monthFirst: v)),
            ),
          ),
        _columnPicker(tr.columnAmountSigned, _mapping.amount,
            (v) => setState(() => _mapping = _mapping.copyWith(amount: () => v, income: v == null ? null : () => null, expense: v == null ? null : () => null)),
            key: const ValueKey('map_amount')),
        if (_mapping.amount == null) ...[
          _columnPicker(tr.columnIncoming, _mapping.income, (v) => setState(() => _mapping = _mapping.copyWith(income: () => v))),
          _columnPicker(tr.columnOutgoing, _mapping.expense, (v) => setState(() => _mapping = _mapping.copyWith(expense: () => v))),
        ],
        _columnPicker(tr.columnDescription, _mapping.note, (v) => setState(() => _mapping = _mapping.copyWith(note: () => v))),
        if (!_mapping.isComplete)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(tr.chooseDateAmount, style: const TextStyle(color: AppColors.text, fontSize: 13)),
          ),
      ];

  // ---------------- предпросмотр ----------------

  List<Widget> _previewSection() {
    final p = c.previewStatement(_text.text, _mapping);
    final income = p.fresh.where((r) => r.signed > 0).fold<int>(0, (a, r) => a + r.signed);
    final expense = p.fresh.where((r) => r.signed < 0).fold<int>(0, (a, r) => a - r.signed);
    final fits = p.fresh.length <= c.transactionCapacityLeft;
    final expCats = pickableFinCategories(income: false);
    final incCats = pickableFinCategories(income: true);
    final ruleHits = c.statementRuleHits(p.fresh);
    final unmatched = c.statementUnmatched(p.fresh);
    return [
      const SizedBox(height: 16),
      Text(tr.previewCaps, style: AppText.caption),
      const SizedBox(height: 6),
      Container(
        key: const ValueKey('import_preview'),
        padding: const EdgeInsets.all(14),
        decoration: tileDecoration(radius: AppRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.newTxN(p.fresh.length), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            if (p.fresh.isNotEmpty)
              Text(tr.inOutLine(fmtCur(income), fmtCur(expense)), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            if (p.duplicates.isNotEmpty)
              Text(tr.alreadyLoaded(p.duplicates.length), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            if (p.parsed.rejected.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(tr.rowsNotRecognized(p.parsed.rejected.length), style: const TextStyle(color: AppColors.text, fontSize: 13)),
              for (final r in p.parsed.rejected.take(5))
                Text(tr.rowReason(r.line, r.reason), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              if (p.parsed.rejected.length > 5) Text(tr.andMore(p.parsed.rejected.length - 5), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ],
            if (p.fresh.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (final r in p.fresh.take(5))
                Text('${fmtDate(r.at)}  ${r.signed > 0 ? '+' : '−'}${fmtCur(r.signed.abs())}  ${r.note}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
              if (p.fresh.length > 5) Text(tr.andMore(p.fresh.length - 5), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ],
          ],
        ),
      ),
      if (p.fresh.isNotEmpty) ...[
        const SizedBox(height: 12),
        _pickerRow(
          tr.outgoing,
          DropdownButton<String>(
            isExpanded: true,
            value: _expenseCat,
            items: [for (final x in expCats) DropdownMenuItem(value: x.id, child: Text(x.name))],
            onChanged: (v) => setState(() => _expenseCat = v ?? _expenseCat),
          ),
        ),
        _pickerRow(
          tr.incoming,
          DropdownButton<String>(
            isExpanded: true,
            value: _incomeCat,
            items: [for (final x in incCats) DropdownMenuItem(value: x.id, child: Text(x.name))],
            onChanged: (v) => setState(() => _incomeCat = v ?? _incomeCat),
          ),
        ),
        Text(
          ruleHits > 0
              ? tr.rulesWillSort(ruleHits, p.fresh.length)
              : tr.categoryFixLater,
          key: const ValueKey('import_rule_hits'),
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        if (unmatched.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(tr.frequentNoRuleCaps, style: AppText.caption),
          for (final (pattern, n) in unmatched)
            Row(
              children: [
                Expanded(child: Text('${quoted(pattern)} · $n', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
                TextButton(
                  key: ValueKey('rule_for_$pattern'),
                  onPressed: () => _ruleFor(pattern),
                  child: Text(tr.categoryEllipsis),
                ),
              ],
            ),
        ],
        if (!c.netWorthFromAccounts)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _affectsNetWorth,
            onChanged: (v) => setState(() => _affectsNetWorth = v),
            title: Text(tr.changeNetWorth, style: const TextStyle(fontSize: 13)),
            subtitle: Text(tr.changeNetWorthHint, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ),
        TextField(
          enableIMEPersonalizedLearning: false,
          key: const ValueKey('import_name'),
          controller: _name,
          maxLength: 120,
          decoration: InputDecoration(labelText: tr.importName, hintText: tr.importNameHint, counterText: ''),
          onChanged: (_) => setState(() {}),
        ),
        if (!fits)
          Text(tr.doesNotFit(c.transactionCapacityLeft), style: const TextStyle(color: AppColors.text, fontSize: 13)),
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('import_run'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(48)),
          onPressed: fits && _name.text.trim().isNotEmpty ? _import : null,
          child: Text(tr.importN(p.fresh.length)),
        ),
      ],
    ];
  }

  // ---------------- история ----------------

  List<Widget> _history() {
    final list = c.statementImports.reversed.toList();
    if (list.isEmpty) return const [];
    return [
      const SizedBox(height: 24),
      Text(tr.previousImportsCaps, style: AppText.caption),
      const SizedBox(height: 6),
      for (final x in list)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          decoration: tileDecoration(radius: AppRadii.card),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(x.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      [
                        tr.importLine(fmtDate(x.at), x.added),
                        if (x.duplicates > 0) tr.duplicatesN(x.duplicates),
                        if (x.rejected > 0) tr.rejectedN(x.rejected),
                        if (x.undoneAt != null) tr.undoneOn(fmtDate(x.undoneAt!)),
                      ].join(' · '),
                      style: const TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (x.undoneAt == null)
                IconButton(
                  key: ValueKey('import_undo_${x.id}'),
                  tooltip: tr.undoImport,
                  icon: const Icon(Icons.undo, color: AppColors.muted, size: 20),
                  onPressed: () => _undo(x.id, x.name, x.added),
                ),
            ],
          ),
        ),
    ];
  }
}

