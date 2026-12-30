import 'package:brdysch_cards/data/local/app_database.dart';
import 'package:brdysch_cards/domain/csv_exporter.dart';
import 'package:brdysch_cards/domain/csv_importer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('buildCsvForDeck exports BOM + header + properly quoted rows and round-trips with importer', () {
    const cards = [
      CardView(
        id: '1',
        deckId: 'd1',
        front: 'der Apfel',
        back: 'яблоко',
        example: 'Ich esse, gerne, "frische" Äpfel.',
        position: 0,
        updatedAt: 1,
      ),
      CardView(
        id: '2',
        deckId: 'd1',
        front: 'die Brücke',
        back: 'мост',
        example: '',
        position: 1,
        updatedAt: 2,
      ),
    ];

    final csv = buildCsvForDeck(cards);
    expect(csv.startsWith('\uFEFF'), isTrue);

    final preview = parseCsvPreview(csv);
    expect(preview.rows.length, 3);
    expect(preview.rows[0], ['word', 'translation', 'example']);

    final imported = extractCardsFromCsv(
      preview,
      frontCol: 0,
      backCol: 1,
      exampleCol: 2,
      skipHeader: true,
    );
    expect(imported.length, 2);
    expect(imported[0].front, 'der Apfel');
    expect(imported[0].back, 'яблоко');
    expect(imported[0].example, 'Ich esse, gerne, "frische" Äpfel.');
    expect(imported[1].front, 'die Brücke');
    expect(imported[1].example, '');
  });

  test('buildSafeCsvFilename sanitizes invalid characters and ensures .csv extension', () {
    expect(buildSafeCsvFilename('German B1 / Travel: 2026'), 'German_B1_Travel_2026.csv');
    expect(buildSafeCsvFilename('   '), 'deck.csv');
    expect(buildSafeCsvFilename('Vocab.csv'), 'Vocab.csv');
  });
}
