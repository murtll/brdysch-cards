import 'dart:convert';

import 'package:brdysch_cards/data/local/app_database.dart';
import 'package:brdysch_cards/data/remote/api_client.dart';
import 'package:brdysch_cards/state/app_controller.dart';
import 'package:brdysch_cards/theme/brdysch_theme.dart';
import 'package:brdysch_cards/ui/screens/deck_detail_screen.dart';
import 'package:brdysch_cards/ui/screens/decks_screen.dart';
import 'package:brdysch_cards/ui/widgets/deck_access_sheet.dart';
import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<({AppDatabase db, AppController ctrl, String deckId})> _setupSignedInDeck({
  bool signedIn = true,
  List<Map<String, dynamic>>? extraMembers,
}) async {
  final userJson = jsonEncode({
    'id': 'u1',
    'email': 'ivan@example.com',
    'name': 'Ivan Kozhukhov',
    'role': 'user',
    'theme': 'light',
  });
  SharedPreferences.setMockInitialValues(
    signedIn
        ? {
            'brdysch_session_token': 'tok-123',
            'brdysch_cached_user': userJson,
          }
        : {},
  );

  final db = AppDatabase(NativeDatabase.memory());
  final ctrl = AppController(db: db);
  await ctrl.init();

  final members = [
    {
      'userId': 'u1',
      'name': 'Ivan Kozhukhov',
      'email': 'ivan@example.com',
      'role': 'owner',
      'source': 'owner',
      'isSelf': true,
      'joinedAt': 1000,
    },
    ...?extraMembers,
  ];

  ctrl.api = BrdyschApiClient(
    idBaseUrl: 'https://id.brdysch.online',
    appBaseUrl: 'https://cards.brdysch.online',
    httpClient: MockClient((req) async {
      if (req.url.path.endsWith('/access')) {
        return http.Response(
          jsonEncode({
            'deck': {'id': 'd1'},
            'myRole': 'owner',
            'members': members,
            'invites': {
              'viewer': {
                'id': 'inv-v',
                'role': 'viewer',
                'token': 'view-tok',
                'createdAt': 1000,
              },
              'editor': {
                'id': 'inv-e',
                'role': 'editor',
                'token': 'edit-tok',
                'createdAt': 1000,
              },
            },
          }),
          200,
        );
      }
      if (req.url.path.endsWith('/sync')) {
        return http.Response(
          jsonEncode({
            'serverTime': 2000,
            'decks': [],
            'cards': [],
            'progress': [],
            'deletedDeckIds': [],
            'deletedCardIds': [],
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'user': jsonDecode(userJson)}), 200);
    }),
  );

  final ownerId = signedIn ? 'u1' : 'guest';
  await db.createPersonalDeck(
    id: 'd1',
    ownerId: ownerId,
    title: 'German B1',
    initialCards: const [
      (id: 'c1', front: 'der Apfel', back: 'яблоко', example: ''),
    ],
  );
  await db.updateDeckAccessPreview(
    'd1',
    accessRole: 'owner',
    isOwner: true,
    memberCount: members.length,
    preview: members
        .map(
          (m) => DeckMemberPreviewItem(
            userId: m['userId'] as String,
            name: m['name'] as String,
            role: m['role'] as String,
          ),
        )
        .toList(),
  );

  return (db: db, ctrl: ctrl, deckId: 'd1');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('DecksScreen hides refresh button in AppBar even when signed in', (tester) async {
    final env = (await tester.runAsync(() => _setupSignedInDeck(signedIn: true)))!;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBrdyschTheme(Brightness.light),
        home: DecksScreen(controller: env.ctrl),
      ),
    );
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byIcon(LucideIcons.refreshCw), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    final closeFuture = env.db.close();
    await tester.pump(const Duration(milliseconds: 50));
    await closeFuture;
  });

  testWidgets('DecksScreen hides join shared deck button', (tester) async {
    final env = (await tester.runAsync(() => _setupSignedInDeck(signedIn: false)))!;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBrdyschTheme(Brightness.light),
        home: DecksScreen(controller: env.ctrl),
      ),
    );
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Join shared deck by invite link'), findsNothing);
    expect(find.text('New deck'), findsOneWidget);
    expect(find.text('Import CSV'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    final closeFuture = env.db.close();
    await tester.pump(const Duration(milliseconds: 50));
    await closeFuture;
  });

  testWidgets('DeckDetailScreen hides language pill, shows avatars + share pill when signed in, and opens DeckAccessSheet without removed copy', (
    tester,
  ) async {
    final sharedShareCalls = <Map<String, dynamic>>[];
    const channel = MethodChannel('brdysch_cards/platform');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'shareText') {
        sharedShareCalls.add(Map<String, dynamic>.from(call.arguments as Map));
        return true;
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

    final env = (await tester.runAsync(
      () => _setupSignedInDeck(
        signedIn: true,
        extraMembers: [
          {
            'userId': 'u2',
            'name': 'Anna M',
            'email': 'anna@example.com',
            'role': 'editor',
            'source': 'invite',
            'isSelf': false,
            'joinedAt': 1100,
          },
        ],
      ),
    ))!;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBrdyschTheme(Brightness.light),
        home: DeckDetailScreen(controller: env.ctrl, deckId: env.deckId),
      ),
    );
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Old strip is completely gone.
    expect(find.textContaining('people have access'), findsNothing);
    expect(find.text('Only you have access'), findsNothing);

    // Language pill is removed from AppBar; avatars + share2 icon appear together.
    final langFinder = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('EN'),
    );
    expect(langFinder, findsNothing);

    final avatarFinder = find.descendant(
      of: find.byType(AppBar),
      matching: find.byType(DeckAvatar),
    );
    expect(avatarFinder, findsNWidgets(2));

    final shareIconFinder = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(LucideIcons.share2),
    );
    expect(shareIconFinder, findsOneWidget);
    expect(
      tester.getTopRight(avatarFinder.last).dx,
      lessThan(tester.getTopLeft(shareIconFinder).dx),
    );

    final settingsIconFinder = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(LucideIcons.settings),
    );
    final ellipsisIconFinder = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(LucideIcons.ellipsis),
    );
    expect(settingsIconFinder, findsOneWidget);
    expect(ellipsisIconFinder, findsOneWidget);
    expect(
      tester.getTopRight(shareIconFinder).dx,
      lessThan(tester.getTopLeft(settingsIconFinder).dx),
    );
    expect(
      tester.getTopRight(settingsIconFinder).dx,
      lessThan(tester.getTopLeft(ellipsisIconFinder).dx),
    );

    // Tap avatars to open Deck access sheet.
    await tester.tap(avatarFinder.first);
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Deck access'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);

    // Removed elements & captions.
    expect(find.text('Close'), findsNothing);
    expect(find.text('Account required'), findsNothing);
    expect(find.text('Permission for invited users'), findsNothing);
    expect(find.textContaining('Anyone with a Brdysch account'), findsNothing);
    expect(find.textContaining('Tap a member\'s role badge'), findsNothing);
    expect(find.text('Viewer (read-only)'), findsNothing);
    expect(find.text('Editor (can edit)'), findsNothing);
    expect(find.text('Copy'), findsNothing);

    // Clean labels & Lucide copy icon.
    expect(find.text('Viewer'), findsWidgets);
    expect(find.text('Editor'), findsWidgets);
    expect(find.byIcon(LucideIcons.copy), findsOneWidget);

    // Tapping Share sends only the invite URL without extra text.
    await tester.tap(find.byIcon(LucideIcons.share2).last);
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 30)));
    await tester.pump();
    expect(sharedShareCalls, hasLength(1));
    expect(sharedShareCalls.single['text'], 'https://cards.brdysch.online/join/view-tok');
    expect(sharedShareCalls.single['title'], '');

    // Tapping member role badge opens role sheet without parenthetical descriptions.
    await tester.tap(find.text('Editor').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('can edit cards'), findsNothing);
    expect(find.textContaining('read-only'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    final closeFuture = env.db.close();
    await tester.pump(const Duration(milliseconds: 50));
    await closeFuture;
  });

  testWidgets('DeckDetailScreen shows simplified menu labels and keeps Add word sheet open with red banner on duplicate', (
    tester,
  ) async {
    final env = (await tester.runAsync(() => _setupSignedInDeck(signedIn: true)))!;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBrdyschTheme(Brightness.light),
        home: DeckDetailScreen(controller: env.ctrl, deckId: env.deckId),
      ),
    );
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Open deck actions menu and check simplified labels
    await tester.tap(find.byIcon(LucideIcons.ellipsis));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Share & access'), findsOneWidget);
    expect(find.text('Deck settings'), findsOneWidget);
    expect(find.text('Import CSV'), findsOneWidget);
    expect(find.text('Export to CSV'), findsOneWidget);

    // Import CSV and Export to CSV are adjacent (right after Rename deck)
    expect(
      tester.getTopLeft(find.text('Rename deck')).dy,
      lessThan(tester.getTopLeft(find.text('Import CSV')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Import CSV')).dy,
      lessThan(tester.getTopLeft(find.text('Export to CSV')).dy),
    );

    expect(find.textContaining('Share & access ('), findsNothing);
    expect(find.text('Export deck to CSV'), findsNothing);
    expect(find.text('Deck settings (language & intervals)'), findsNothing);
    expect(find.text('Import CSV into deck'), findsNothing);

    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Open Add word sheet via FAB
    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Add word'), findsOneWidget);

    // Enter duplicate word with spaces & different case
    final fields = find.byType(CupertinoTextField);
    // index 0 is the search field on DeckDetailScreen; sheet fields start at index 1
    await tester.enterText(fields.at(1), '  DER APFEL  ');
    await tester.enterText(fields.at(2), 'яблоко');
    await tester.tap(find.text('Save'));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    // Red banner appears and dialog stays open
    expect(find.text('This word is already in the Deck'), findsOneWidget);
    expect(find.text('Add word'), findsOneWidget);

    // Editing word clears banner and allows saving a new word
    await tester.enterText(fields.at(1), 'die Birne');
    await tester.pump();
    expect(find.text('This word is already in the Deck'), findsNothing);

    await tester.tap(find.text('Save'));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Add word'), findsNothing);
    expect(find.text('die Birne'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    final closeFuture = env.db.close();
    await tester.pump(const Duration(milliseconds: 50));
    await closeFuture;
  });

  testWidgets('DeckDetailScreen hides members + share pill when signed out', (tester) async {
    final env = (await tester.runAsync(() => _setupSignedInDeck(signedIn: false)))!;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBrdyschTheme(Brightness.light),
        home: DeckDetailScreen(controller: env.ctrl, deckId: env.deckId),
      ),
    );
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byType(DeckAvatar)),
      findsNothing,
    );
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byIcon(LucideIcons.share2)),
      findsNothing,
    );
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('EN')),
      findsNothing,
    );
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byIcon(LucideIcons.ellipsis)),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    final closeFuture = env.db.close();
    await tester.pump(const Duration(milliseconds: 50));
    await closeFuture;
  });

  testWidgets('DeckSettingsSheet puts Review intervals at the bottom collapsed by default', (tester) async {
    final env = (await tester.runAsync(() => _setupSignedInDeck(signedIn: true)))!;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBrdyschTheme(Brightness.light),
        home: DeckDetailScreen(controller: env.ctrl, deckId: env.deckId),
      ),
    );
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.byIcon(LucideIcons.settings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Review intervals'), findsOneWidget);
    expect(find.text('Auto-mark as Learned'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Auto-mark as Learned')).dy,
      lessThan(tester.getTopLeft(find.text('Review intervals')).dy),
    );

    // Collapsed by default: interval fields are hidden
    expect(find.text('Again (min)'), findsNothing);
    expect(find.text('Reset defaults'), findsNothing);

    // Tapping Review intervals expands the section
    await tester.tap(find.text('Review intervals'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Again (min)'), findsOneWidget);
    expect(find.text('Reset defaults'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    final closeFuture = env.db.close();
    await tester.pump(const Duration(milliseconds: 50));
    await closeFuture;
  });

  testWidgets('DecksScreen shows presentation icon instead of Board: prefix in board label', (tester) async {
    final env = (await tester.runAsync(() => _setupSignedInDeck(signedIn: true)))!;
    await env.db.applyServerSnapshot(
      userId: 'u1',
      decks: [
        {
          'id': 'd-board',
          'kind': 'board',
          'title': 'German B1',
          'description': '',
          'language': 'de-DE',
          'boardId': 'b-1',
          'boardTitle': 'German',
          'recipientMode': 'all_students',
          'canEdit': false,
          'updatedAt': 1000,
        },
      ],
      deletedDeckIds: const [],
      cards: const [],
      deletedCardIds: const [],
      fullRefresh: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildBrdyschTheme(Brightness.light),
        home: DecksScreen(controller: env.ctrl),
      ),
    );
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byIcon(LucideIcons.presentation), findsOneWidget);
    expect(find.text('German'), findsOneWidget);
    expect(find.textContaining('Board:'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    final closeFuture = env.db.close();
    await tester.pump(const Duration(milliseconds: 50));
    await closeFuture;
  });
}
