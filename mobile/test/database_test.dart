import 'package:brdysch_cards/data/local/app_database.dart';
import 'package:brdysch_cards/domain/csv_importer.dart';
import 'package:brdysch_cards/domain/srs.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('guest decks work offline and migrate cleanly to user account on sign-in', () async {
    await db.createPersonalDeck(
      id: 'guest-deck-1',
      ownerId: 'guest',
      title: 'My Offline Words',
      initialCards: const [
        (id: 'c-1', front: 'book', back: 'книга', example: ''),
        (id: 'c-2', front: 'pen', back: 'ручка', example: ''),
      ],
    );

    final guestDecks = await db.watchDecks('guest').first;
    expect(guestDecks.length, 1);
    expect(guestDecks.first.cardCount, 2);
    expect(guestDecks.first.dueCount, 2);

    await db.recordReview(
      reviewId: 'r-1',
      ownerId: 'guest',
      cardId: 'c-1',
      rating: ReviewRating.good,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );

    await db.attachGuestDataToUser('user-123');
    expect(await db.watchDecks('guest').first, isEmpty);

    final userDecks = await db.watchDecks('user-123').first;
    expect(userDecks.length, 1);
    expect(userDecks.first.dueCount, 1);

    final pending = await db.loadPendingMutations('user-123');
    expect(pending.decks.length, 1);
    expect(pending.cards.length, 2);
    expect(pending.reviews.length, 1);
  });

  test('read-only board deck can be copied locally into editable personal deck', () async {
    await db.applyServerSnapshot(
      userId: 'student-1',
      decks: [
        {
          'id': 'board-deck-1',
          'kind': 'board',
          'title': 'English B2',
          'description': '',
          'sourceDeckId': null,
          'boardId': 'b-1',
          'recipientMode': 'all_students',
          'canEdit': false,
          'updatedAt': 1000,
        },
      ],
      deletedDeckIds: const [],
      cards: [
        {
          'id': 'bc-1',
          'deckId': 'board-deck-1',
          'front': 'lucid',
          'back': 'ясный',
          'example': '',
          'position': 0,
          'updatedAt': 1000,
        },
      ],
      deletedCardIds: const [],
      fullRefresh: true,
    );

    var seq = 0;
    await db.copyDeckLocally(
      sourceDeckId: 'board-deck-1',
      newDeckId: 'personal-copy-1',
      ownerId: 'student-1',
      title: 'English B2 (Personal)',
      nextId: () => 'copied-card-${++seq}',
    );

    final decks = await db.watchDecks('student-1').first;
    expect(decks.length, 2);
    final copy = decks.firstWhere((d) => d.id == 'personal-copy-1');
    expect(copy.isBoard, false);
    expect(copy.canEdit, true);
    expect(copy.cardCount, 1);
  });

  test('rejects duplicate card fronts case-insensitively with trim and deduplicates imports', () async {
    await db.createPersonalDeck(
      id: 'dup-deck-1',
      ownerId: 'guest',
      title: 'German',
      initialCards: const [
        (id: 'dc-1', front: '  der Apfel ', back: 'яблоко', example: ''),
        (id: 'dc-2', front: 'DER APFEL', back: 'другое', example: ''),
      ],
    );

    var cards = await db.watchCardsForDeck('dup-deck-1', 'guest').first;
    expect(cards.length, 1);
    expect(cards.first.front, 'der Apfel');

    await expectLater(
      () => db.addCard(
        id: 'dc-dup',
        deckId: 'dup-deck-1',
        front: '  DER apfel  ',
        back: 'другой перевод',
      ),
      throwsA(
        isA<DuplicateCardException>().having(
          (e) => e.message,
          'message',
          'This word is already in the Deck',
        ),
      ),
    );

    // Different front with same translation is allowed
    await db.addCard(
      id: 'dc-3',
      deckId: 'dup-deck-1',
      front: 'die Birne',
      back: 'яблоко',
    );

    // Updating own card with changed casing succeeds; renaming to another card front fails
    await db.updateCard(
      cardId: 'dc-1',
      deckId: 'dup-deck-1',
      front: 'Der Apfel',
      back: 'яблоко',
    );

    await expectLater(
      () => db.updateCard(
        cardId: 'dc-3',
        deckId: 'dup-deck-1',
        front: '  der apfel ',
        back: 'груша',
      ),
      throwsA(isA<DuplicateCardException>()),
    );

    // Imported cards skip duplicates both against deck and within import batch
    final importedCount = await db.addImportedCards(
      deckId: 'dup-deck-1',
      rows: const [
        ImportedCardRow(front: 'der apfel', back: 'яблоко'),
        ImportedCardRow(front: 'die Orange', back: 'апельсин'),
        ImportedCardRow(front: '  DIE ORANGE  ', back: 'апельсин 2'),
      ],
      nextId: () => 'imp-${DateTime.now().microsecondsSinceEpoch}',
    );
    expect(importedCount, 1);

    cards = await db.watchCardsForDeck('dup-deck-1', 'guest').first;
    expect(cards.length, 3);

    // Same word in another deck is allowed
    await db.createPersonalDeck(id: 'dup-deck-2', ownerId: 'guest', title: 'Other');
    await db.addCard(id: 'dc-other', deckId: 'dup-deck-2', front: 'der Apfel', back: 'яблоко');
  });

  test("cards marked learned after 3 Easy ratings leave queues until unmarked", () async {
    await db.createPersonalDeck(
      id: "d-learned",
      ownerId: "guest",
      title: "German",
      language: "de-DE",
      initialCards: const [
        (id: "lc-1", front: "Apfel", back: "яблоко", example: ""),
      ],
    );

    final now = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0; i < 3; i++) {
      await db.recordReview(
        reviewId: "lr-$i",
        ownerId: "guest",
        cardId: "lc-1",
        rating: ReviewRating.easy,
        nowMs: now + i * 1000,
      );
    }

    expect(await db.loadStudyQueue("d-learned", "guest", dueOnly: true), isEmpty);
    expect(await db.loadStudyQueue("d-learned", "guest", dueOnly: false), isEmpty);
    final deck = await db.watchDeck("d-learned", "guest").first;
    expect(deck!.dueCount, 0);

    await db.setCardLearned(cardId: "lc-1", ownerId: "guest", learned: false);
    final queueAfter = await db.loadStudyQueue("d-learned", "guest", dueOnly: true);
    expect(queueAfter.length, 1);
  });
}
