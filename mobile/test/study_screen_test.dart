import 'package:brdysch_cards/data/local/app_database.dart';
import 'package:brdysch_cards/domain/srs.dart';
import 'package:brdysch_cards/state/app_controller.dart';
import 'package:brdysch_cards/theme/brdysch_theme.dart';
import 'package:brdysch_cards/ui/screens/study_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<({AppDatabase db, AppController ctrl, DeckView deck})> _setupDeck({
  required bool endlessMode,
  required bool shuffle,
}) async {
  SharedPreferences.setMockInitialValues({});
  final db = AppDatabase(NativeDatabase.memory());
  final ctrl = AppController(db: db);
  await ctrl.init();

  await db.createPersonalDeck(
    id: 'd1',
    ownerId: 'guest',
    title: 'Test Deck',
    initialCards: const [
      (id: 'c1', front: 'eins', back: 'один', example: ''),
      (id: 'c2', front: 'zwei', back: 'два', example: ''),
    ],
  );
  await db.updateDeckSrsSettings(
    'd1',
    DeckSrsSettings(endlessMode: endlessMode, shuffle: shuffle),
  );
  final deck = (await db.watchDeck('d1', 'guest').first)!;
  return (db: db, ctrl: ctrl, deck: deck);
}

void main() {
  test('DeckSrsSettings encodes and decodes endlessMode and shuffle with defaults', () {
    expect(DeckSrsSettings.defaults.endlessMode, isTrue);
    expect(DeckSrsSettings.defaults.shuffle, isFalse);

    final decodedOld = DeckSrsSettings.fromJson({'againMinutes': 5});
    expect(decodedOld.againMinutes, 5);
    expect(decodedOld.endlessMode, isTrue);
    expect(decodedOld.shuffle, isFalse);

    const custom = DeckSrsSettings(endlessMode: false, shuffle: true);
    final roundTrip = DeckSrsSettings.decode(custom.encode());
    expect(roundTrip.endlessMode, isFalse);
    expect(roundTrip.shuffle, isTrue);
  });

  testWidgets('StudyScreen Finish button stops session early and shows summary', (tester) async {
    final env = (await tester.runAsync(() => _setupDeck(endlessMode: true, shuffle: false)))!;
    addTearDown(() => tester.runAsync(() => env.db.close()));

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBrdyschTheme(Brightness.light),
        home: StudyScreen(controller: env.ctrl, deck: env.deck, dueOnly: false),
      ),
    );
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('Finish'), findsOneWidget);
    expect(find.text('eins'), findsOneWidget);

    await tester.tap(find.text('Show translation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Good'));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('zwei'), findsOneWidget);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();

    expect(find.text('Session finished'), findsOneWidget);
    expect(find.text('Reviewed 1 of 2 cards · Progress saved.'), findsOneWidget);
    expect(find.text('Continue (1 left)'), findsOneWidget);
    expect(find.text('Back to deck'), findsOneWidget);

    await tester.tap(find.text('Continue (1 left)'));
    await tester.pumpAndSettle();
    expect(find.text('zwei'), findsOneWidget);
  });

  testWidgets('StudyScreen endlessMode off passes each card once even when rated Again', (tester) async {
    final env = (await tester.runAsync(() => _setupDeck(endlessMode: false, shuffle: false)))!;
    addTearDown(() => tester.runAsync(() => env.db.close()));

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBrdyschTheme(Brightness.light),
        home: StudyScreen(controller: env.ctrl, deck: env.deck, dueOnly: false),
      ),
    );
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Card 1 -> Again
    await tester.tap(find.text('Show translation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Again'));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Card 2 -> Good
    expect(find.text('zwei'), findsOneWidget);
    await tester.tap(find.text('Show translation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Good'));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Should finish immediately without repeating Card 1
    expect(find.text('Session complete'), findsOneWidget);
    expect(find.text('Reviewed 2 cards.'), findsOneWidget);
  });
}
