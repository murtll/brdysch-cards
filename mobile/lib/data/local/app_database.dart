import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/csv_importer.dart';
import 'connection/connection.dart';
import '../../domain/srs.dart';

part 'app_database.g.dart';

class DuplicateCardException implements Exception {
  const DuplicateCardException([this.message = 'This word is already in the Deck']);

  final String message;

  @override
  String toString() => message;
}

String normalizeCardFront(String front) => front.trim().toLowerCase();

class LocalDecks extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()(); // 'personal' | 'board'
  TextColumn get ownerId => text()(); // 'guest' or userId
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get language => text().withDefault(const Constant('en-US'))();
  TextColumn get srsSettingsJson => text().withDefault(const Constant('{}'))();
  TextColumn get sourceDeckId => text().nullable()();
  TextColumn get boardId => text().nullable()();
  TextColumn get boardTitle => text().nullable()();
  TextColumn get recipientMode => text().withDefault(const Constant('custom'))();
  BoolColumn get canEdit => boolean().withDefault(const Constant(true))();
  BoolColumn get isOwner => boolean().withDefault(const Constant(true))();
  TextColumn get accessRole => text().withDefault(const Constant('owner'))();
  IntColumn get memberCount => integer().withDefault(const Constant(1))();
  TextColumn get membersPreviewJson => text().withDefault(const Constant('[]'))();
  BoolColumn get syncPending => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalCards extends Table {
  TextColumn get id => text()();
  TextColumn get deckId => text()();
  TextColumn get front => text()();
  TextColumn get back => text()();
  TextColumn get example => text().withDefault(const Constant(''))();
  IntColumn get position => integer().withDefault(const Constant(0))();
  BoolColumn get syncPending => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalProgress extends Table {
  TextColumn get cardId => text()();
  TextColumn get ownerId => text()();
  TextColumn get state => text().withDefault(const Constant('new'))();
  IntColumn get dueAt => integer()();
  RealColumn get intervalDays => real().withDefault(const Constant(0))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  IntColumn get easyStreak => integer().withDefault(const Constant(0))();
  BoolColumn get learned => boolean().withDefault(const Constant(false))();
  BoolColumn get learnedSyncPending => boolean().withDefault(const Constant(false))();
  IntColumn get lastReviewedAt => integer().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {cardId, ownerId};
}

class LocalReviewLogs extends Table {
  TextColumn get id => text()();
  TextColumn get ownerId => text()();
  TextColumn get cardId => text()();
  IntColumn get rating => integer()();
  IntColumn get reviewedAt => integer()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class DeckMemberPreviewItem {
  const DeckMemberPreviewItem({
    required this.userId,
    required this.name,
    required this.role,
  });

  final String userId;
  final String name;
  final String role; // 'owner' | 'editor' | 'viewer'

  factory DeckMemberPreviewItem.fromJson(Map<String, dynamic> json) {
    return DeckMemberPreviewItem(
      userId: (json['userId'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Member',
      role: (json['role'] as String?) ?? 'viewer',
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'name': name,
        'role': role,
      };

  static List<DeckMemberPreviewItem> decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((m) => DeckMemberPreviewItem.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static String encodeList(List<DeckMemberPreviewItem> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());
}

class DeckView {
  const DeckView({
    required this.id,
    required this.kind,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.language,
    this.srsSettings = DeckSrsSettings.defaults,
    required this.sourceDeckId,
    required this.boardId,
    this.boardTitle,
    required this.recipientMode,
    required this.canEdit,
    this.isOwner = true,
    this.accessRole = 'owner',
    this.memberCount = 1,
    this.membersPreview = const [],
    required this.updatedAt,
    required this.cardCount,
    required this.dueCount,
  });

  final String id;
  final String kind;
  final String ownerId;
  final String title;
  final String description;
  final String language;
  final DeckSrsSettings srsSettings;
  final String? sourceDeckId;
  final String? boardId;
  final String? boardTitle;
  final String recipientMode;
  final bool canEdit;
  final bool isOwner;
  final String accessRole;
  final int memberCount;
  final List<DeckMemberPreviewItem> membersPreview;
  final int updatedAt;
  final int cardCount;
  final int dueCount;

  bool get isBoard => kind == 'board';
  bool get isShared => memberCount > 1 || !isOwner;
}

class CardView {
  const CardView({
    required this.id,
    required this.deckId,
    required this.front,
    required this.back,
    required this.example,
    required this.position,
    required this.updatedAt,
    this.progress,
  });

  final String id;
  final String deckId;
  final String front;
  final String back;
  final String example;
  final int position;
  final int updatedAt;
  final SrsState? progress;
}

@DriftDatabase(tables: [LocalDecks, LocalCards, LocalProgress, LocalReviewLogs])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openAppDatabaseConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(localDecks, localDecks.language);
          }
          if (from < 3) {
            await m.addColumn(localDecks, localDecks.srsSettingsJson);
            await m.addColumn(localProgress, localProgress.easyStreak);
            await m.addColumn(localProgress, localProgress.learned);
            await m.addColumn(localProgress, localProgress.learnedSyncPending);
          }
          if (from < 4) {
            await m.addColumn(localDecks, localDecks.boardTitle);
          }
          if (from < 5) {
            await m.addColumn(localDecks, localDecks.isOwner);
            await m.addColumn(localDecks, localDecks.accessRole);
            await m.addColumn(localDecks, localDecks.memberCount);
            await m.addColumn(localDecks, localDecks.membersPreviewJson);
          }
        },
      );

  Stream<List<DeckView>> watchDecks(String ownerId) {
    final trigger = customSelect(
      'SELECT 1',
      readsFrom: {localDecks, localCards, localProgress},
    ).watch();

    return trigger.asyncMap((_) async {
      final decks = await (select(localDecks)
            ..where((d) => d.ownerId.equals(ownerId) & d.deletedAt.isNull())
            ..orderBy([(d) => OrderingTerm.desc(d.updatedAt)]))
          .get();
      final now = DateTime.now().millisecondsSinceEpoch;
      final out = <DeckView>[];
      for (final d in decks) {
        final cards = await (select(localCards)
              ..where((c) => c.deckId.equals(d.id) & c.deletedAt.isNull()))
            .get();
        var due = 0;
        if (cards.isNotEmpty) {
          final cardIds = cards.map((c) => c.id).toList();
          final progs = await (select(localProgress)
                ..where((pr) => pr.ownerId.equals(ownerId) & pr.cardId.isIn(cardIds)))
              .get();
          final progById = {for (final pr in progs) pr.cardId: pr};
          for (final c in cards) {
            final pr = progById[c.id];
            if (pr == null || (!pr.learned && pr.dueAt <= now)) due += 1;
          }
        }
        out.add(
          DeckView(
            id: d.id,
            kind: d.kind,
            ownerId: d.ownerId,
            title: d.title,
            description: d.description,
            language: d.language,
            srsSettings: DeckSrsSettings.decode(d.srsSettingsJson),
            sourceDeckId: d.sourceDeckId,
            boardId: d.boardId,
            boardTitle: d.boardTitle,
            recipientMode: d.recipientMode,
            canEdit: d.canEdit,
            isOwner: d.isOwner,
            accessRole: d.accessRole,
            memberCount: d.memberCount,
            membersPreview: DeckMemberPreviewItem.decodeList(d.membersPreviewJson),
            updatedAt: d.updatedAt,
            cardCount: cards.length,
            dueCount: due,
          ),
        );
      }
      return out;
    });
  }

  Stream<DeckView?> watchDeck(String deckId, String ownerId) {
    return watchDecks(ownerId).map((list) {
      for (final item in list) {
        if (item.id == deckId) return item;
      }
      return null;
    });
  }

  Stream<List<CardView>> watchCardsForDeck(String deckId, String ownerId) {
    final trigger = customSelect(
      'SELECT 1',
      readsFrom: {localCards, localProgress},
    ).watch();

    return trigger.asyncMap((_) async {
      final cards = await (select(localCards)
            ..where((c) => c.deckId.equals(deckId) & c.deletedAt.isNull())
            ..orderBy([
              (c) => OrderingTerm.asc(c.position),
              (c) => OrderingTerm.asc(c.updatedAt),
            ]))
          .get();
      if (cards.isEmpty) return const [];
      final ids = cards.map((c) => c.id).toList();
      final progs = await (select(localProgress)
            ..where((pr) => pr.ownerId.equals(ownerId) & pr.cardId.isIn(ids)))
          .get();
      final byId = {for (final pr in progs) pr.cardId: pr};
      return cards.map((c) {
        final pr = byId[c.id];
        return CardView(
          id: c.id,
          deckId: c.deckId,
          front: c.front,
          back: c.back,
          example: c.example,
          position: c.position,
          updatedAt: c.updatedAt,
          progress: pr == null
              ? null
              : SrsState(
                  state: pr.state,
                  dueAt: pr.dueAt,
                  intervalDays: pr.intervalDays,
                  easeFactor: pr.easeFactor,
                  reps: pr.reps,
                  lapses: pr.lapses,
                  easyStreak: pr.easyStreak,
                  learned: pr.learned,
                  lastReviewedAt: pr.lastReviewedAt,
                ),
        );
      }).toList();
    });
  }

  Future<List<CardView>> loadStudyQueue(String deckId, String ownerId, {required bool dueOnly}) async {
    final cards = await watchCardsForDeck(deckId, ownerId).first;
    final now = DateTime.now().millisecondsSinceEpoch;
    final active = cards.where((c) => !(c.progress?.learned ?? false)).toList();
    if (!dueOnly) return active;
    return active.where((c) => c.progress == null || c.progress!.dueAt <= now).toList();
  }

  Future<void> createPersonalDeck({
    required String id,
    required String ownerId,
    required String title,
    String description = '',
    String language = 'en-US',
    List<({String id, String front, String back, String example})> initialCards = const [],
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await into(localDecks).insert(
        LocalDecksCompanion.insert(
          id: id,
          kind: 'personal',
          ownerId: ownerId,
          title: title.trim(),
          description: Value(description.trim()),
          language: Value(language),
          canEdit: const Value(true),
          syncPending: const Value(true),
          updatedAt: now,
        ),
      );
      final seenFronts = <String>{};
      var pos = 0;
      for (final c in initialCards) {
        final trimmedFront = c.front.trim();
        final trimmedBack = c.back.trim();
        final norm = normalizeCardFront(trimmedFront);
        if (norm.isEmpty || trimmedBack.isEmpty || seenFronts.contains(norm)) continue;
        seenFronts.add(norm);
        await into(localCards).insert(
          LocalCardsCompanion.insert(
            id: c.id,
            deckId: id,
            front: trimmedFront,
            back: trimmedBack,
            example: Value(c.example.trim()),
            position: Value(pos++),
            syncPending: const Value(true),
            updatedAt: now,
          ),
        );
      }
    });
  }

  Future<void> updateDeckLanguage(String deckId, String language, {bool markPending = true}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (update(localDecks)..where((d) => d.id.equals(deckId))).write(
      LocalDecksCompanion(
        language: Value(language),
        syncPending: markPending ? const Value(true) : const Value.absent(),
        updatedAt: markPending ? Value(now) : const Value.absent(),
      ),
    );
  }

  Future<void> updateDeckSrsSettings(
    String deckId,
    DeckSrsSettings settings, {
    bool markPending = true,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (update(localDecks)..where((d) => d.id.equals(deckId))).write(
      LocalDecksCompanion(
        srsSettingsJson: Value(settings.encode()),
        syncPending: markPending ? const Value(true) : const Value.absent(),
        updatedAt: markPending ? Value(now) : const Value.absent(),
      ),
    );
  }

  Future<void> setCardLearned({
    required String cardId,
    required String ownerId,
    required bool learned,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await (select(localProgress)
          ..where((p) => p.cardId.equals(cardId) & p.ownerId.equals(ownerId)))
        .getSingleOrNull();
    await into(localProgress).insertOnConflictUpdate(
      LocalProgressCompanion.insert(
        cardId: cardId,
        ownerId: ownerId,
        state: Value(existing?.state ?? 'new'),
        dueAt: learned ? (existing?.dueAt ?? now) : now,
        intervalDays: Value(existing?.intervalDays ?? 0),
        easeFactor: Value(existing?.easeFactor ?? 2.5),
        reps: Value(existing?.reps ?? 0),
        lapses: Value(existing?.lapses ?? 0),
        easyStreak: Value(learned ? (existing?.easyStreak ?? 0) : 0),
        learned: Value(learned),
        learnedSyncPending: const Value(true),
        lastReviewedAt: Value(existing?.lastReviewedAt),
        updatedAt: now,
      ),
    );
  }

  Future<void> updateDeckAccessPreview(
    String deckId, {
    required int memberCount,
    required List<DeckMemberPreviewItem> preview,
    required String accessRole,
    required bool isOwner,
  }) async {
    await (update(localDecks)..where((d) => d.id.equals(deckId))).write(
      LocalDecksCompanion(
        memberCount: Value(memberCount),
        membersPreviewJson: Value(DeckMemberPreviewItem.encodeList(preview)),
        accessRole: Value(accessRole),
        isOwner: Value(isOwner),
        canEdit: Value(accessRole == 'owner' || accessRole == 'editor'),
      ),
    );
  }

  Future<void> renameDeck(String deckId, String title) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (update(localDecks)..where((d) => d.id.equals(deckId))).write(
      LocalDecksCompanion(
        title: Value(title.trim()),
        syncPending: const Value(true),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> softDeleteDeck(String deckId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (update(localDecks)..where((d) => d.id.equals(deckId))).write(
      LocalDecksCompanion(
        deletedAt: Value(now),
        syncPending: const Value(true),
        updatedAt: Value(now),
      ),
    );
  }

  Future<bool> hasDuplicateCardFront({
    required String deckId,
    required String front,
    String? excludeCardId,
  }) async {
    final norm = normalizeCardFront(front);
    if (norm.isEmpty) return false;
    final existing = await (select(localCards)
          ..where((c) => c.deckId.equals(deckId) & c.deletedAt.isNull()))
        .get();
    return existing.any(
      (c) => c.id != excludeCardId && normalizeCardFront(c.front) == norm,
    );
  }

  Future<void> addCard({
    required String id,
    required String deckId,
    required String front,
    required String back,
    String example = '',
  }) async {
    final trimmedFront = front.trim();
    final trimmedBack = back.trim();
    final norm = normalizeCardFront(trimmedFront);
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      final existing = await (select(localCards)
            ..where((c) => c.deckId.equals(deckId) & c.deletedAt.isNull()))
          .get();
      if (existing.any((c) => normalizeCardFront(c.front) == norm)) {
        throw const DuplicateCardException();
      }
      await into(localCards).insert(
        LocalCardsCompanion.insert(
          id: id,
          deckId: deckId,
          front: trimmedFront,
          back: trimmedBack,
          example: Value(example.trim()),
          position: Value(existing.length),
          syncPending: const Value(true),
          updatedAt: now,
        ),
      );
      await (update(localDecks)..where((d) => d.id.equals(deckId))).write(
        LocalDecksCompanion(updatedAt: Value(now)),
      );
    });
  }

  Future<int> addImportedCards({
    required String deckId,
    required List<ImportedCardRow> rows,
    required String Function() nextId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    var addedCount = 0;
    await transaction(() async {
      final existing = await (select(localCards)
            ..where((c) => c.deckId.equals(deckId) & c.deletedAt.isNull()))
          .get();
      final seenFronts = existing.map((c) => normalizeCardFront(c.front)).toSet();
      var pos = existing.length;
      for (final r in rows) {
        final trimmedFront = r.front.trim();
        final trimmedBack = r.back.trim();
        final norm = normalizeCardFront(trimmedFront);
        if (norm.isEmpty || trimmedBack.isEmpty || seenFronts.contains(norm)) continue;
        seenFronts.add(norm);
        await into(localCards).insert(
          LocalCardsCompanion.insert(
            id: nextId(),
            deckId: deckId,
            front: trimmedFront,
            back: trimmedBack,
            example: Value(r.example.trim()),
            position: Value(pos++),
            syncPending: const Value(true),
            updatedAt: now,
          ),
        );
        addedCount++;
      }
      if (addedCount > 0) {
        await (update(localDecks)..where((d) => d.id.equals(deckId))).write(
          LocalDecksCompanion(updatedAt: Value(now)),
        );
      }
    });
    return addedCount;
  }

  Future<void> updateCard({
    required String cardId,
    required String deckId,
    required String front,
    required String back,
    String example = '',
  }) async {
    final trimmedFront = front.trim();
    final trimmedBack = back.trim();
    final norm = normalizeCardFront(trimmedFront);
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      final existing = await (select(localCards)
            ..where((c) => c.deckId.equals(deckId) & c.deletedAt.isNull()))
          .get();
      if (existing.any((c) => c.id != cardId && normalizeCardFront(c.front) == norm)) {
        throw const DuplicateCardException();
      }
      await (update(localCards)..where((c) => c.id.equals(cardId))).write(
        LocalCardsCompanion(
          front: Value(trimmedFront),
          back: Value(trimmedBack),
          example: Value(example.trim()),
          syncPending: const Value(true),
          updatedAt: Value(now),
        ),
      );
      await (update(localDecks)..where((d) => d.id.equals(deckId))).write(
        LocalDecksCompanion(updatedAt: Value(now)),
      );
    });
  }

  Future<void> softDeleteCard(String cardId, String deckId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await (update(localCards)..where((c) => c.id.equals(cardId))).write(
        LocalCardsCompanion(
          deletedAt: Value(now),
          syncPending: const Value(true),
          updatedAt: Value(now),
        ),
      );
      await (update(localDecks)..where((d) => d.id.equals(deckId))).write(
        LocalDecksCompanion(updatedAt: Value(now)),
      );
    });
  }

  Future<SrsState> recordReview({
    required String reviewId,
    required String ownerId,
    required String cardId,
    required ReviewRating rating,
    required int nowMs,
  }) async {
    return transaction(() async {
      final existing = await (select(localProgress)
            ..where((p) => p.cardId.equals(cardId) & p.ownerId.equals(ownerId)))
          .getSingleOrNull();
      final cardRow = await (select(localCards)..where((c) => c.id.equals(cardId))).getSingleOrNull();
      final deckRow = cardRow == null
          ? null
          : await (select(localDecks)..where((d) => d.id.equals(cardRow.deckId))).getSingleOrNull();
      final settings = deckRow == null
          ? DeckSrsSettings.defaults
          : DeckSrsSettings.decode(deckRow.srsSettingsJson);

      final prev = existing == null
          ? null
          : SrsState(
              state: existing.state,
              dueAt: existing.dueAt,
              intervalDays: existing.intervalDays,
              easeFactor: existing.easeFactor,
              reps: existing.reps,
              lapses: existing.lapses,
              easyStreak: existing.easyStreak,
              learned: existing.learned,
              lastReviewedAt: existing.lastReviewedAt,
            );
      final next = computeNextReview(prev, rating, nowMs, settings);

      await into(localReviewLogs).insert(
        LocalReviewLogsCompanion.insert(
          id: reviewId,
          ownerId: ownerId,
          cardId: cardId,
          rating: rating.value,
          reviewedAt: nowMs,
        ),
      );
      await into(localProgress).insertOnConflictUpdate(
        LocalProgressCompanion.insert(
          cardId: cardId,
          ownerId: ownerId,
          state: Value(next.state),
          dueAt: next.dueAt,
          intervalDays: Value(next.intervalDays),
          easeFactor: Value(next.easeFactor),
          reps: Value(next.reps),
          lapses: Value(next.lapses),
          easyStreak: Value(next.easyStreak),
          learned: Value(next.learned),
          learnedSyncPending: const Value(false),
          lastReviewedAt: Value(next.lastReviewedAt),
          updatedAt: nowMs,
        ),
      );
      return next;
    });
  }

  Future<void> copyDeckLocally({
    required String sourceDeckId,
    required String newDeckId,
    required String ownerId,
    required String title,
    String language = 'en-US',
    required String Function() nextId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      final srcCards = await (select(localCards)
            ..where((c) => c.deckId.equals(sourceDeckId) & c.deletedAt.isNull())
            ..orderBy([(c) => OrderingTerm.asc(c.position)]))
          .get();

      await into(localDecks).insert(
        LocalDecksCompanion.insert(
          id: newDeckId,
          kind: 'personal',
          ownerId: ownerId,
          title: title.trim(),
          language: Value(language),
          sourceDeckId: Value(sourceDeckId),
          canEdit: const Value(true),
          syncPending: const Value(true),
          updatedAt: now,
        ),
      );

      for (var i = 0; i < srcCards.length; i++) {
        final src = srcCards[i];
        final newCardId = nextId();
        await into(localCards).insert(
          LocalCardsCompanion.insert(
            id: newCardId,
            deckId: newDeckId,
            front: src.front,
            back: src.back,
            example: Value(src.example),
            position: Value(i),
            syncPending: const Value(true),
            updatedAt: now,
          ),
        );
        final prog = await (select(localProgress)
              ..where((p) => p.cardId.equals(src.id) & p.ownerId.equals(ownerId)))
            .getSingleOrNull();
        if (prog != null) {
          await into(localProgress).insert(
            LocalProgressCompanion.insert(
              cardId: newCardId,
              ownerId: ownerId,
              state: Value(prog.state),
              dueAt: prog.dueAt,
              intervalDays: Value(prog.intervalDays),
              easeFactor: Value(prog.easeFactor),
              reps: Value(prog.reps),
              lapses: Value(prog.lapses),
              lastReviewedAt: Value(prog.lastReviewedAt),
              updatedAt: now,
            ),
          );
        }
      }
    });
  }

  /// Reassigns all guest decks, progress, and review logs to `userId` on sign-in so they sync up.
  Future<void> attachGuestDataToUser(String userId) async {
    await transaction(() async {
      final guestDecks = await (select(localDecks)..where((d) => d.ownerId.equals('guest'))).get();
      if (guestDecks.isNotEmpty) {
        final deckIds = guestDecks.map((d) => d.id).toList();
        await (update(localDecks)..where((d) => d.ownerId.equals('guest'))).write(
          LocalDecksCompanion(
            ownerId: Value(userId),
            syncPending: const Value(true),
          ),
        );
        await (update(localCards)..where((c) => c.deckId.isIn(deckIds))).write(
          const LocalCardsCompanion(syncPending: Value(true)),
        );
      }

      final guestProgs = await (select(localProgress)..where((p) => p.ownerId.equals('guest'))).get();
      for (final pRow in guestProgs) {
        await into(localProgress).insertOnConflictUpdate(
          LocalProgressCompanion.insert(
            cardId: pRow.cardId,
            ownerId: userId,
            state: Value(pRow.state),
            dueAt: pRow.dueAt,
            intervalDays: Value(pRow.intervalDays),
            easeFactor: Value(pRow.easeFactor),
            reps: Value(pRow.reps),
            lapses: Value(pRow.lapses),
            easyStreak: Value(pRow.easyStreak),
            learned: Value(pRow.learned),
            learnedSyncPending: Value(pRow.learnedSyncPending),
            lastReviewedAt: Value(pRow.lastReviewedAt),
            updatedAt: pRow.updatedAt,
          ),
        );
      }
      await (delete(localProgress)..where((p) => p.ownerId.equals('guest'))).go();

      await (update(localReviewLogs)..where((r) => r.ownerId.equals('guest'))).write(
        LocalReviewLogsCompanion(ownerId: Value(userId)),
      );
    });
  }

  Future<({List<LocalDeck> decks, List<LocalCard> cards, List<LocalReviewLog> reviews, List<LocalProgressData> learnedOverrides})> loadPendingMutations(
    String userId,
  ) async {
    final decks = await (select(localDecks)
          ..where((d) => d.ownerId.equals(userId) & d.syncPending.equals(true)))
        .get();
    final userDecks = await (select(localDecks)..where((d) => d.ownerId.equals(userId))).get();
    final deckIds = userDecks.map((d) => d.id).toList();
    final cards = deckIds.isEmpty
        ? <LocalCard>[]
        : await (select(localCards)..where((c) => c.deckId.isIn(deckIds) & c.syncPending.equals(true))).get();
    final reviews = await (select(localReviewLogs)
          ..where((r) => r.ownerId.equals(userId) & r.synced.equals(false)))
        .get();
    final learnedOverrides = await (select(localProgress)
          ..where((p) => p.ownerId.equals(userId) & p.learnedSyncPending.equals(true)))
        .get();
    return (decks: decks, cards: cards, reviews: reviews, learnedOverrides: learnedOverrides);
  }

  Future<void> markMutationsSynced({
    required List<String> deckIds,
    required List<String> cardIds,
    required List<String> reviewIds,
    List<String> learnedCardIds = const [],
  }) async {
    await transaction(() async {
      if (deckIds.isNotEmpty) {
        await (update(localDecks)..where((d) => d.id.isIn(deckIds))).write(
          const LocalDecksCompanion(syncPending: Value(false)),
        );
      }
      if (cardIds.isNotEmpty) {
        await (update(localCards)..where((c) => c.id.isIn(cardIds))).write(
          const LocalCardsCompanion(syncPending: Value(false)),
        );
      }
      if (reviewIds.isNotEmpty) {
        await (update(localReviewLogs)..where((r) => r.id.isIn(reviewIds))).write(
          const LocalReviewLogsCompanion(synced: Value(true)),
        );
      }
      if (learnedCardIds.isNotEmpty) {
        await (update(localProgress)..where((p) => p.cardId.isIn(learnedCardIds))).write(
          const LocalProgressCompanion(learnedSyncPending: Value(false)),
        );
      }
    });
  }

  Future<void> applyServerSnapshot({
    required String userId,
    required List<Map<String, dynamic>> decks,
    required List<String> deletedDeckIds,
    required List<Map<String, dynamic>> cards,
    required List<String> deletedCardIds,
    required bool fullRefresh,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      if (fullRefresh) {
        // Remove board decks the user no longer belongs to when doing a full refresh
        final serverDeckIds = decks.map((d) => d['id'] as String).toSet();
        final localUserDecks = await (select(localDecks)
              ..where((d) => d.ownerId.equals(userId) & d.syncPending.equals(false) & d.deletedAt.isNull()))
            .get();
        for (final ld in localUserDecks) {
          if (!serverDeckIds.contains(ld.id)) {
            await (delete(localDecks)..where((d) => d.id.equals(ld.id))).go();
          }
        }
      }

      for (final d in decks) {
        final id = d['id'] as String;
        final existing = await (select(localDecks)..where((row) => row.id.equals(id))).getSingleOrNull();
        if (existing != null && existing.syncPending) continue;
        await into(localDecks).insertOnConflictUpdate(
          LocalDecksCompanion.insert(
            id: id,
            kind: d['kind'] as String,
            ownerId: userId,
            title: d['title'] as String,
            description: Value((d['description'] as String?) ?? ''),
            language: Value((d['language'] as String?) ?? 'en-US'),
            srsSettingsJson: Value(DeckSrsSettings.fromJson(d['srsSettings'] as Map<String, dynamic>?).encode()),
            sourceDeckId: Value(d['sourceDeckId'] as String?),
            boardId: Value(d['boardId'] as String?),
            boardTitle: Value(d['boardTitle'] as String?),
            recipientMode: Value((d['recipientMode'] as String?) ?? 'custom'),
            canEdit: Value((d['canEdit'] as bool?) ?? false),
            isOwner: Value((d['isOwner'] as bool?) ?? ((d['kind'] as String) == 'personal')),
            accessRole: Value((d['accessRole'] as String?) ?? (((d['canEdit'] as bool?) ?? false) ? 'owner' : 'viewer')),
            memberCount: Value((d['memberCount'] as num?)?.toInt() ?? 1),
            membersPreviewJson: Value(
              jsonEncode((d['membersPreview'] as List?) ?? const []),
            ),
            syncPending: const Value(false),
            updatedAt: (d['updatedAt'] as num).toInt(),
            deletedAt: const Value(null),
          ),
        );
      }

      for (final id in deletedDeckIds) {
        await (update(localDecks)..where((d) => d.id.equals(id))).write(
          LocalDecksCompanion(deletedAt: Value(now), syncPending: const Value(false)),
        );
      }

      for (final c in cards) {
        final id = c['id'] as String;
        final existing = await (select(localCards)..where((row) => row.id.equals(id))).getSingleOrNull();
        if (existing != null && existing.syncPending) continue;
        final deckId = c['deckId'] as String;
        final normFront = normalizeCardFront(c['front'] as String);
        final sameDeckCards = await (select(localCards)
              ..where((row) =>
                  row.deckId.equals(deckId) &
                  row.syncPending.equals(false) &
                  row.deletedAt.isNull()))
            .get();
        for (final other in sameDeckCards) {
          if (other.id != id && normalizeCardFront(other.front) == normFront) {
            await (delete(localCards)..where((row) => row.id.equals(other.id))).go();
          }
        }
        await into(localCards).insertOnConflictUpdate(
          LocalCardsCompanion.insert(
            id: id,
            deckId: c['deckId'] as String,
            front: c['front'] as String,
            back: c['back'] as String,
            example: Value((c['example'] as String?) ?? ''),
            position: Value((c['position'] as num?)?.toInt() ?? 0),
            syncPending: const Value(false),
            updatedAt: (c['updatedAt'] as num).toInt(),
          ),
        );

        final prog = c['progress'] as Map<String, dynamic>?;
        if (prog != null) {
          await into(localProgress).insertOnConflictUpdate(
            LocalProgressCompanion.insert(
              cardId: id,
              ownerId: userId,
              state: Value(prog['state'] as String),
              dueAt: (prog['dueAt'] as num).toInt(),
              intervalDays: Value((prog['intervalDays'] as num).toDouble()),
              easeFactor: Value((prog['easeFactor'] as num).toDouble()),
              reps: Value((prog['reps'] as num).toInt()),
              lapses: Value((prog['lapses'] as num).toInt()),
              easyStreak: Value((prog['easyStreak'] as num?)?.toInt() ?? 0),
              learned: Value((prog['learned'] as bool?) ?? false),
              learnedSyncPending: const Value(false),
              lastReviewedAt: Value((prog['lastReviewedAt'] as num?)?.toInt()),
              updatedAt: (prog['updatedAt'] as num).toInt(),
            ),
          );
        }
      }

      for (final id in deletedCardIds) {
        await (update(localCards)..where((c) => c.id.equals(id))).write(
          LocalCardsCompanion(deletedAt: Value(now), syncPending: const Value(false)),
        );
      }
    });
  }
}
