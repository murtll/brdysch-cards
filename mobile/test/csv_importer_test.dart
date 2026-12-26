import 'package:brdysch_cards/domain/csv_importer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses semicolon CSV with UTF-8 BOM and header', () {
    const raw = '\uFEFFWord;Translation;Example\napple;яблоко;Red apple\npear;груша;';
    final preview = parseCsvPreview(raw);
    expect(preview.delimiter, ';');
    expect(preview.rows.length, 3);

    final cards = extractCardsFromCsv(
      preview,
      frontCol: 0,
      backCol: 1,
      exampleCol: 2,
      skipHeader: true,
    );
    expect(cards.length, 2);
    expect(cards[0].front, 'apple');
    expect(cards[0].back, 'яблоко');
    expect(cards[0].example, 'Red apple');
    expect(cards[1].example, '');
  });

  test('detects tab-separated TSV rows', () {
    const raw = 'serendipity\tсчастливая случайность\nephemeral\tмимолетный';
    final preview = parseCsvPreview(raw);
    expect(preview.delimiter, '\t');
    final cards = extractCardsFromCsv(preview, frontCol: 0, backCol: 1);
    expect(cards.length, 2);
    expect(cards[1].back, 'мимолетный');
  });
}
