import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../domain/csv_importer.dart';
import '../../domain/languages.dart';
import '../../utils/file_reader.dart';
import '../../state/app_controller.dart';
import '../../theme/brdysch_theme.dart';
import '../widgets/apple_ui.dart';

class CsvImportScreen extends StatefulWidget {
  const CsvImportScreen({
    super.key,
    required this.controller,
    this.targetDeckId,
    this.targetDeckTitle,
    this.targetLanguage,
  });

  final AppController controller;
  final String? targetDeckId;
  final String? targetDeckTitle;
  final String? targetLanguage;

  @override
  State<CsvImportScreen> createState() => _CsvImportScreenState();
}

class _CsvImportScreenState extends State<CsvImportScreen> {
  final _titleCtrl = TextEditingController();
  final _pasteCtrl = TextEditingController();

  String _rawCsv = '';
  String _delimiter = ',';
  String _language = 'en-US';
  bool _hasHeader = true;
  bool _userCustomizedCols = false;
  int _frontCol = 0;
  int _backCol = 1;
  int? _exampleCol;
  bool _importing = false;
  ParsedCsvPreview? _preview;

  @override
  void initState() {
    super.initState();
    _titleCtrl.text = widget.targetDeckTitle ?? 'Imported deck';
    _language = widget.targetLanguage ?? 'en-US';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _pasteCtrl.dispose();
    super.dispose();
  }

  void _reparse({String? overrideDelimiter}) {
    final parsed = parseCsvPreview(_rawCsv, delimiter: overrideDelimiter);
    setState(() {
      _delimiter = parsed.delimiter;
      _preview = parsed;
      final cols = parsed.columnCount;
      if (!_userCustomizedCols) {
        _frontCol = 0;
        _backCol = cols >= 2 ? 1 : 0;
        _exampleCol = cols >= 3 ? 2 : null;
      } else {
        if (_frontCol >= cols) _frontCol = 0;
        if (_backCol >= cols) _backCol = cols >= 2 ? 1 : 0;
        if (_exampleCol != null && _exampleCol! >= cols) _exampleCol = null;
      }
    });
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'tsv', 'txt'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    String content = '';
    if (file.bytes != null) {
      content = utf8.decode(file.bytes!, allowMalformed: true);
    } else if (file.path != null) {
      content = await readTextFileFromPath(file.path!);
    }
    if (widget.targetDeckId == null && file.name.isNotEmpty) {
      _titleCtrl.text = file.name.replaceAll(RegExp(r'\.(csv|tsv|txt)$', caseSensitive: false), '');
    }
    _userCustomizedCols = false;
    _rawCsv = content;
    _pasteCtrl.text = content;
    _reparse();
  }

  Future<void> _pickDelimiter() async {
    final picked = await showCupertinoModalPopup<String>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('CSV delimiter'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(','),
            child: const Text('Comma (,)'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop(';'),
            child: const Text('Semicolon (;)'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.of(ctx).pop('\t'),
            child: const Text('Tab'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
    if (picked != null) _reparse(overrideDelimiter: picked);
  }

  String _columnName(int col, ParsedCsvPreview? preview) {
    if (_hasHeader && preview != null && preview.rows.isNotEmpty && col < preview.rows.first.length) {
      final header = preview.rows.first[col].trim();
      if (header.isNotEmpty) return 'Col ${col + 1} ($header)';
    }
    return 'Col ${col + 1}';
  }

  Future<int?> _pickColumn(String title, int? current, int colCount, ParsedCsvPreview preview, {bool allowNone = false}) {
    return showCupertinoModalPopup<int?>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(title),
        actions: [
          if (allowNone)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop(-1),
              child: Text(current == null ? '✓  None' : 'None'),
            ),
          for (var i = 0; i < colCount; i++)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(ctx).pop(i),
              child: Text(current == i ? '✓  ${_columnName(i, preview)}' : _columnName(i, preview)),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  Future<void> _import() async {
    final preview = _preview;
    if (preview == null) return;
    final cards = extractCardsFromCsv(
      preview,
      frontCol: _frontCol,
      backCol: _backCol,
      exampleCol: _exampleCol,
      skipHeader: _hasHeader,
    );
    if (cards.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No valid word rows found.')),
      );
      return;
    }

    setState(() => _importing = true);
    try {
      if (widget.targetDeckId != null) {
        await widget.controller.importIntoDeck(deckId: widget.targetDeckId!, rows: cards);
      } else {
        final title = _titleCtrl.text.trim().isEmpty ? 'Imported deck' : _titleCtrl.text.trim();
        await widget.controller.createPersonalDeck(
          title: title,
          language: _language,
          importedCards: cards,
        );
      }
      if (mounted) Navigator.of(context).pop(cards.length);
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  String _delimLabel(String d) {
    if (d == ';') return 'Semicolon (;)';
    if (d == '\t') return 'Tab';
    return 'Comma (,)';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final preview = _preview;
    final colCount = preview?.columnCount ?? 0;
    final mappedCards = preview == null
        ? const <ImportedCardRow>[]
        : extractCardsFromCsv(
            preview,
            frontCol: _frontCol,
            backCol: _backCol,
            exampleCol: _exampleCol,
            skipHeader: _hasHeader,
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.targetDeckId == null ? 'Import CSV deck' : 'Import CSV into deck',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.targetDeckId == null) ...[
            AppleField(controller: _titleCtrl, label: 'Deck title', placeholder: 'Imported deck'),
            const SizedBox(height: 12),
            AppleSelectRow(
              label: 'Pronunciation language',
              valueText: findDeckLanguage(_language).name,
              onTap: () async {
                final picked = await showAppleLanguagePicker(context, _language);
                if (picked != null) setState(() => _language = picked);
              },
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            onPressed: _pickFile,
            icon: const Icon(LucideIcons.fileSpreadsheet, size: 16),
            label: const Text('Choose CSV / TSV file'),
          ),
          const SizedBox(height: 12),
          AppleField(
            controller: _pasteCtrl,
            label: 'Or paste CSV rows',
            placeholder: 'word,translation,example',
            maxLines: 5,
            onChanged: (v) {
              _rawCsv = v;
              _reparse();
            },
          ),
          if (preview != null && preview.rows.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Column mapping', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink)),
                        const Spacer(),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: _pickDelimiter,
                          child: Text(_delimLabel(_delimiter), style: TextStyle(fontSize: 13, color: c.accent)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text('First row is header', style: TextStyle(fontSize: 13, color: c.ink)),
                        const Spacer(),
                        CupertinoSwitch(
                          value: _hasHeader,
                          activeTrackColor: c.accent,
                          onChanged: (v) => setState(() => _hasHeader = v),
                        ),
                      ],
                    ),
                    if (colCount > 0) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: AppleSelectRow(
                              label: 'Word',
                              valueText: 'Col ${_frontCol + 1}',
                              onTap: () async {
                                final p = await _pickColumn('Word column', _frontCol, colCount, preview);
                                if (p != null) {
                                  setState(() {
                                    _userCustomizedCols = true;
                                    _frontCol = p;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppleSelectRow(
                              label: 'Translation',
                              valueText: 'Col ${_backCol + 1}',
                              onTap: () async {
                                final p = await _pickColumn('Translation column', _backCol, colCount, preview);
                                if (p != null) {
                                  setState(() {
                                    _userCustomizedCols = true;
                                    _backCol = p;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppleSelectRow(
                              label: 'Example',
                              valueText: _exampleCol == null ? 'None' : 'Col ${_exampleCol! + 1}',
                              onTap: () async {
                                final p = await _pickColumn('Example column', _exampleCol, colCount, preview, allowNone: true);
                                if (p != null) {
                                  setState(() {
                                    _userCustomizedCols = true;
                                    _exampleCol = p < 0 ? null : p;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      'Cards to import (${mappedCards.length})',
                      style: TextStyle(fontSize: 12, color: c.inkMuted),
                    ),
                    if (_hasHeader) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Header skipped: ${preview.rows.first.join(' · ')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: c.inkFaint),
                      ),
                    ],
                    const SizedBox(height: 6),
                    if (mappedCards.isEmpty)
                      Text(
                        'No complete word + translation rows found.',
                        style: TextStyle(fontSize: 12, color: c.warn),
                      )
                    else
                      for (final card in mappedCards.take(5))
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: c.surfaceSunken,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: c.line),
                          ),
                          child: Text(
                            card.example.isEmpty
                                ? '${card.front}  →  ${card.back}'
                                : '${card.front}  →  ${card.back}  (${card.example})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: c.inkSoft),
                          ),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _importing || mappedCards.isEmpty ? null : _import,
              icon: const Icon(LucideIcons.check, size: 16),
              label: Text(_importing ? 'Importing...' : 'Import ${mappedCards.length} cards'),
            ),
          ],
        ],
      ),
    );
  }
}
