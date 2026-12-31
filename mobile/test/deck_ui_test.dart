import 'dart:convert';

import 'package:brdysch_cards/data/local/app_database.dart';
import 'package:brdysch_cards/data/remote/api_client.dart';
import 'package:brdysch_cards/state/app_controller.dart';
import 'package:brdysch_cards/theme/brdysch_theme.dart';
import 'package:brdysch_cards/ui/screens/deck_detail_screen.dart';
import 'package:brdysch_cards/ui/screens/decks_screen.dart';
import 'package:brdysch_cards/ui/widgets/deck_access_sheet.dart';
import 'package:drift/native.dart';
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

  testWidgets('DeckDetailScreen shows avatars next to language and opens DeckAccessSheet without removed copy', (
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

    // Avatars appear in the AppBar to the left of the language pill.
    final avatarFinder = find.descendant(
      of: find.byType(AppBar),
      matching: find.byType(DeckAvatar),
    );
    expect(avatarFinder, findsNWidgets(2));
    final langFinder = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('EN'),
    );
    expect(langFinder, findsOneWidget);
    expect(
      tester.getTopRight(avatarFinder.last).dx,
      lessThan(tester.getTopLeft(langFinder).dx),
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
    await tester.tap(find.byIcon(LucideIcons.share2));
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
}
