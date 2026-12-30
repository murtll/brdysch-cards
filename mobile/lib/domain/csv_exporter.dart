import 'package:csv/csv.dart';

import '../data/local/app_database.dart';

String buildCsvForDeck(List<CardView> cards) {
  final rows = <List<String>>[
    const ['word', 'translation', 'example'],
    for (final c in cards) [c.front, c.back, c.example],
  ];
  final csvBody = const ListToCsvConverter(eol: '\n').convert(rows);
  return '\uFEFF$csvBody';
}

String buildSafeCsvFilename(String deckTitle) {
  final sanitized = deckTitle
      .trim()
      .replaceAll(RegExp(r'[\\/:*?"<>|\r\n\s]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final base = sanitized.isEmpty ? 'deck' : sanitized;
  return base.toLowerCase().endsWith('.csv') ? base : '$base.csv';
}
