import 'package:csv/csv.dart';

class ParsedCsvPreview {
  const ParsedCsvPreview({
    required this.delimiter,
    required this.rows,
  });

  final String delimiter;
  final List<List<String>> rows;

  int get columnCount => rows.isEmpty ? 0 : rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);
}

class ImportedCardRow {
  const ImportedCardRow({
    required this.front,
    required this.back,
    this.example = '',
  });

  final String front;
  final String back;
  final String example;
}

String stripBom(String raw) {
  if (raw.startsWith('\uFEFF')) return raw.substring(1);
  return raw;
}

String detectDelimiter(String raw) {
  final firstLine = stripBom(raw).split(RegExp(r'\r?\n')).firstWhere(
        (l) => l.trim().isNotEmpty,
        orElse: () => '',
      );
  final counts = <String, int>{
    ',': ','.allMatches(firstLine).length,
    ';': ';'.allMatches(firstLine).length,
    '\t': '\t'.allMatches(firstLine).length,
  };
  var best = ',';
  var bestCount = -1;
  for (final entry in counts.entries) {
    if (entry.value > bestCount) {
      best = entry.key;
      bestCount = entry.value;
    }
  }
  return bestCount > 0 ? best : ',';
}

ParsedCsvPreview parseCsvPreview(String rawText, {String? delimiter}) {
  final cleaned = stripBom(rawText).trim();
  if (cleaned.isEmpty) {
    return const ParsedCsvPreview(delimiter: ',', rows: []);
  }
  final delim = delimiter ?? detectDelimiter(cleaned);
  final converter = CsvToListConverter(
    fieldDelimiter: delim,
    eol: cleaned.contains('\r\n') ? '\r\n' : '\n',
    shouldParseNumbers: false,
  );
  final parsed = converter.convert(cleaned);
  final rows = parsed
      .map((row) => row.map((cell) => cell.toString().trim()).toList())
      .where((row) => row.any((cell) => cell.isNotEmpty))
      .toList();
  return ParsedCsvPreview(delimiter: delim, rows: rows);
}

List<ImportedCardRow> extractCardsFromCsv(
  ParsedCsvPreview preview, {
  required int frontCol,
  required int backCol,
  int? exampleCol,
  bool skipHeader = false,
}) {
  final start = skipHeader ? 1 : 0;
  final out = <ImportedCardRow>[];
  for (var i = start; i < preview.rows.length; i++) {
    final row = preview.rows[i];
    final front = frontCol >= 0 && frontCol < row.length ? row[frontCol].trim() : '';
    final back = backCol >= 0 && backCol < row.length ? row[backCol].trim() : '';
    if (front.isEmpty || back.isEmpty) continue;
    final example = (exampleCol != null && exampleCol >= 0 && exampleCol < row.length)
        ? row[exampleCol].trim()
        : '';
    out.add(ImportedCardRow(front: front, back: back, example: example));
  }
  return out;
}
