import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../data/local/app_database.dart';
import '../data/remote/api_client.dart';
import '../domain/csv_exporter.dart';
import '../domain/csv_importer.dart';
import '../domain/srs.dart';
import '../utils/csv_export_saver.dart';
import '../utils/deep_links.dart';
import '../utils/invite_link.dart';

class AppController extends ChangeNotifier {
  AppController({
    required this.db,
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'brdysch_session_token';
  static const _userKey = 'brdysch_cached_user';
  static const _themeKey = 'brdysch_theme';
  static const _idUrlKey = 'brdysch_id_url';
  static const _appUrlKey = 'brdysch_cards_url';
  static const _googleClientIdKey = 'brdysch_google_client_id';
  static const _syncCursorPrefix = 'brdysch_sync_cursor_';
  static const _pendingInviteKey = 'brdysch_pending_invite';

  static const defaultIdUrl = 'https://id.brdysch.online';
  static const defaultAppUrl = 'https://cards.brdysch.online';
  static const defaultGoogleServerClientId = '823591585216-m2gq1lcqm9kvuh59jkr4h9ae26c6jei5.apps.googleusercontent.com';

  static String get resolvedDefaultIdUrl => defaultIdUrl;
  static String get resolvedDefaultAppUrl => kIsWeb ? Uri.base.origin : defaultAppUrl;

  final AppDatabase db;
  final FlutterSecureStorage _storage;
  final Uuid _uuid = const Uuid();

  late BrdyschApiClient api;
  SharedPreferences? _prefs;

  BrdyschUser? _user;
  String? _token;
  ThemeMode _themeMode = ThemeMode.light;
  bool _initialized = false;
  bool _syncing = false;
  String? _lastSyncError;
  DateTime? _lastSyncedAt;
  String? _pendingInviteToken;
  final Map<String, DeckAccessInfo> _accessCache = {};

  BrdyschUser? get user => _user;
  bool get isSignedIn => kIsWeb ? _user != null : (_user != null && _token != null);
  String get activeOwnerId => _user?.id ?? 'guest';
  ThemeMode get themeMode => _themeMode;
  bool get initialized => _initialized;
  bool get syncing => _syncing;
  String? get lastSyncError => _lastSyncError;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String? get pendingInviteToken => _pendingInviteToken;
  DeckAccessInfo? cachedDeckAccess(String deckId) => _accessCache[deckId];
  String get idBaseUrl => api.idBaseUrl;
  String get appBaseUrl => api.appBaseUrl;
  String get googleServerClientId {
    final saved = _prefs?.getString(_googleClientIdKey);
    if (saved != null && saved.isNotEmpty) return saved;
    return defaultGoogleServerClientId;
  }

  String newId() => _uuid.v4();

  Future<String?> _readToken() async {
    try {
      final v = await _storage.read(key: _tokenKey);
      if (v != null && v.isNotEmpty) return v;
    } catch (e) {
      debugPrint('SecureStorage read fallback: $e');
    }
    return _prefs?.getString(_tokenKey);
  }

  Future<void> _writeToken(String token) async {
    try {
      await _storage.write(key: _tokenKey, value: token);
    } catch (e) {
      debugPrint('SecureStorage write fallback: $e');
    }
    await _prefs?.setString(_tokenKey, token);
  }

  Future<void> _deleteToken() async {
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {}
    await _prefs?.remove(_tokenKey);
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final idUrl = _prefs?.getString(_idUrlKey) ?? resolvedDefaultIdUrl;
    final appUrl = _prefs?.getString(_appUrlKey) ?? resolvedDefaultAppUrl;
    api = BrdyschApiClient(idBaseUrl: idUrl, appBaseUrl: appUrl);

    final themeStr = _prefs?.getString(_themeKey);
    if (themeStr == 'dark') _themeMode = ThemeMode.dark;

    final savedInvite = _prefs?.getString(_pendingInviteKey);
    if (savedInvite != null && savedInvite.isNotEmpty) {
      _pendingInviteToken = savedInvite;
    }

    final initialLink = await consumeInitialDeepLink();
    if (initialLink != null) {
      final tok = extractInviteToken(initialLink);
      if (tok != null) {
        _pendingInviteToken = tok;
        await _prefs?.setString(_pendingInviteKey, tok);
      }
    }
    listenToDeepLinks((link) {
      final tok = extractInviteToken(link);
      if (tok != null) {
        unawaited(setPendingInviteToken(tok));
      }
    });

    final cachedUserRaw = _prefs?.getString(_userKey);
    if (kIsWeb) {
      if (cachedUserRaw != null) {
        try {
          _user = BrdyschUser.fromJson(jsonDecode(cachedUserRaw) as Map<String, dynamic>);
        } catch (_) {}
      }
      _initialized = true;
      notifyListeners();

      unawaited(refreshWebSession());
      return;
    }

    final token = await _readToken();
    if (token != null && token.isNotEmpty) {
      _token = token;
      if (cachedUserRaw != null) {
        try {
          _user = BrdyschUser.fromJson(jsonDecode(cachedUserRaw) as Map<String, dynamic>);
        } catch (_) {}
      }
      _initialized = true;
      notifyListeners();

      // Refresh session & sync in background without blocking offline startup.
      unawaited(() async {
        try {
          final freshUser = await api.fetchMe(token);
          _user = freshUser;
          await _prefs?.setString(_userKey, jsonEncode(freshUser.toJson()));
          if (freshUser.theme == 'dark' || freshUser.theme == 'light') {
            _themeMode = freshUser.theme == 'dark' ? ThemeMode.dark : ThemeMode.light;
            await _prefs?.setString(_themeKey, freshUser.theme);
          }
          notifyListeners();
          await syncNow(fullRefresh: true);
        } on ApiException catch (e) {
          if (e.status == 401) {
            await _clearAuthOnly();
          }
        } catch (_) {
          // Offline at boot; keep cached user and local SQLite data.
        }
      }());
      return;
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> updateServerSettings({
    required String idUrl,
    required String appUrl,
    String googleClientId = '',
  }) async {
    final cleanId = idUrl.trim().isEmpty ? resolvedDefaultIdUrl : idUrl.trim();
    final cleanApp = appUrl.trim().isEmpty ? resolvedDefaultAppUrl : appUrl.trim();
    api.idBaseUrl = cleanId;
    api.appBaseUrl = cleanApp;
    await _prefs?.setString(_idUrlKey, cleanId);
    await _prefs?.setString(_appUrlKey, cleanApp);
    await _prefs?.setString(_googleClientIdKey, googleClientId.trim());
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    final next = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _themeMode = next;
    final themeStr = next == ThemeMode.dark ? 'dark' : 'light';
    await _prefs?.setString(_themeKey, themeStr);
    notifyListeners();

    if (isSignedIn) {
      try {
        _user = await api.updateTheme(_token, themeStr);
        await _prefs?.setString(_userKey, jsonEncode(_user!.toJson()));
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> loginWithPassword(String email, String password) async {
    final res = await api.loginWithPassword(email, password);
    await _completeAuth(res);
  }

  Future<void> register(String email, String name, String password) async {
    await api.register(email, name, password);
  }

  Future<void> verifyEmail(String email, String code) async {
    final res = await api.verifyEmail(email, code);
    await _completeAuth(res);
  }

  Future<void> resendVerification(String email) async {
    await api.resendVerification(email);
  }

  String buildWebSsoUrl({bool register = false}) {
    final base = idBaseUrl.endsWith('/') ? idBaseUrl.substring(0, idBaseUrl.length - 1) : idBaseUrl;
    final next = Uri.base.toString();
    final path = register ? 'register' : 'login';
    return '$base/$path?next=${Uri.encodeComponent(next)}';
  }

  Future<bool> refreshWebSession() async {
    try {
      final freshUser = await api.fetchSessionMe();
      _user = freshUser;
      await _prefs?.setString(_userKey, jsonEncode(freshUser.toJson()));
      if (freshUser.theme == 'dark' || freshUser.theme == 'light') {
        _themeMode = freshUser.theme == 'dark' ? ThemeMode.dark : ThemeMode.light;
        await _prefs?.setString(_themeKey, freshUser.theme);
      }
      await db.attachGuestDataToUser(freshUser.id);
      notifyListeners();
      await syncNow(fullRefresh: true);
      return true;
    } on ApiException catch (e) {
      if (e.status == 401) {
        await _clearAuthOnly();
      }
      return false;
    } catch (_) {
      // Offline; keep cached user if any.
      return _user != null;
    }
  }

  Future<void> signInWithGoogle() async {
    final serverClientId = googleServerClientId;
    final googleSignIn = GoogleSignIn(
      scopes: const ['email', 'profile'],
      serverClientId: serverClientId.isEmpty ? null : serverClientId,
    );
    final account = await googleSignIn.signIn();
    if (account == null) {
      throw ApiException('cancelled', 'Google sign-in was cancelled');
    }
    final auth = await account.authentication;
    final idToken = auth.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw ApiException('oauth_failed', 'Google did not return an ID token');
    }
    final res = await api.loginWithGoogleIdToken(idToken);
    await _completeAuth(res);
  }

  Future<void> _completeAuth(AuthSessionResult res) async {
    _user = res.user;
    _token = res.token;
    await _writeToken(res.token);
    await _prefs?.setString(_userKey, jsonEncode(res.user.toJson()));
    if (res.user.theme == 'dark' || res.user.theme == 'light') {
      _themeMode = res.user.theme == 'dark' ? ThemeMode.dark : ThemeMode.light;
      await _prefs?.setString(_themeKey, res.user.theme);
    }
    await db.attachGuestDataToUser(res.user.id);
    notifyListeners();
    await syncNow(fullRefresh: true);
  }

  Future<void> signOut() async {
    if (kIsWeb) {
      await api.logoutCookieSession();
    } else {
      final tok = _token;
      if (tok != null) {
        await api.logout(tok);
      }
    }
    await _clearAuthOnly();
  }

  Future<void> _clearAuthOnly() async {
    _user = null;
    _token = null;
    _lastSyncError = null;
    _accessCache.clear();
    await _deleteToken();
    await _prefs?.remove(_userKey);
    notifyListeners();
  }

  Future<void> syncNow({bool fullRefresh = false}) async {
    final tok = _token;
    final currentUser = _user;
    if (currentUser == null || (!kIsWeb && tok == null) || _syncing) return;

    _syncing = true;
    _lastSyncError = null;
    notifyListeners();

    try {
      final pending = await db.loadPendingMutations(currentUser.id);
      if (pending.decks.isNotEmpty || pending.cards.isNotEmpty || pending.reviews.isNotEmpty || pending.learnedOverrides.isNotEmpty) {
        final upsertDecks = <Map<String, dynamic>>[];
        final deleteDeckIds = <String>[];
        for (final d in pending.decks) {
          if (d.deletedAt != null) {
            deleteDeckIds.add(d.id);
          } else if (d.canEdit) {
            upsertDecks.add({
              'id': d.id,
              'title': d.title,
              'description': d.description,
              'language': d.language,
              'srsSettings': DeckSrsSettings.decode(d.srsSettingsJson).toJson(),
              'updatedAt': d.updatedAt,
            });
          }
        }

        final upsertCards = <Map<String, dynamic>>[];
        final deleteCardIds = <String>[];
        for (final c in pending.cards) {
          if (c.deletedAt != null) {
            deleteCardIds.add(c.id);
          } else {
            upsertCards.add({
              'id': c.id,
              'deckId': c.deckId,
              'front': c.front,
              'back': c.back,
              'example': c.example,
              'position': c.position,
              'updatedAt': c.updatedAt,
            });
          }
        }

        final reviews = pending.reviews
            .map((r) => {
                  'id': r.id,
                  'cardId': r.cardId,
                  'rating': r.rating,
                  'reviewedAt': r.reviewedAt,
                })
            .toList();

        await api.pushSync(tok, {
          if (upsertDecks.isNotEmpty) 'upsertDecks': upsertDecks,
          if (deleteDeckIds.isNotEmpty) 'deleteDeckIds': deleteDeckIds,
          if (upsertCards.isNotEmpty) 'upsertCards': upsertCards,
          if (deleteCardIds.isNotEmpty) 'deleteCardIds': deleteCardIds,
          if (reviews.isNotEmpty) 'reviews': reviews,
          if (pending.learnedOverrides.isNotEmpty)
            'setLearned': pending.learnedOverrides
                .map((p) => {'cardId': p.cardId, 'learned': p.learned, 'updatedAt': p.updatedAt})
                .toList(),
        });

        await db.markMutationsSynced(
          deckIds: pending.decks.map((d) => d.id).toList(),
          cardIds: pending.cards.map((c) => c.id).toList(),
          reviewIds: pending.reviews.map((r) => r.id).toList(),
          learnedCardIds: pending.learnedOverrides.map((p) => p.cardId).toList(),
        );
      }

      final cursorKey = '$_syncCursorPrefix${currentUser.id}';
      final since = fullRefresh ? 0 : (_prefs?.getInt(cursorKey) ?? 0);
      final pull = await api.pullSync(tok, since);

      await db.applyServerSnapshot(
        userId: currentUser.id,
        decks: (pull['decks'] as List).cast<Map<String, dynamic>>(),
        deletedDeckIds: (pull['deletedDeckIds'] as List).cast<String>(),
        cards: (pull['cards'] as List).cast<Map<String, dynamic>>(),
        deletedCardIds: (pull['deletedCardIds'] as List).cast<String>(),
        fullRefresh: since == 0,
      );

      final serverTime = (pull['serverTime'] as num).toInt();
      await _prefs?.setInt(cursorKey, serverTime);
      _lastSyncedAt = DateTime.now();
    } on ApiException catch (e) {
      if (e.status == 401) {
        await _clearAuthOnly();
      } else {
        _lastSyncError = e.message;
      }
    } catch (e) {
      _lastSyncError = 'Offline or server unreachable';
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  Future<String> createPersonalDeck({
    required String title,
    String description = '',
    String language = 'en-US',
    List<ImportedCardRow> importedCards = const [],
  }) async {
    final deckId = newId();
    await db.createPersonalDeck(
      id: deckId,
      ownerId: activeOwnerId,
      title: title,
      description: description,
      language: language,
      initialCards: importedCards
          .map((c) => (id: newId(), front: c.front, back: c.back, example: c.example))
          .toList(),
    );
    if (isSignedIn) unawaited(syncNow());
    return deckId;
  }

  Future<void> addCard({
    required String deckId,
    required String front,
    required String back,
    String example = '',
  }) async {
    await db.addCard(id: newId(), deckId: deckId, front: front, back: back, example: example);
    if (isSignedIn) unawaited(syncNow());
  }

  Future<int> importIntoDeck({
    required String deckId,
    required List<ImportedCardRow> rows,
  }) async {
    final added = await db.addImportedCards(deckId: deckId, rows: rows, nextId: newId);
    if (added > 0 && isSignedIn) unawaited(syncNow());
    return added;
  }

  Future<void> updateCard({
    required String cardId,
    required String deckId,
    required String front,
    required String back,
    String example = '',
  }) async {
    await db.updateCard(cardId: cardId, deckId: deckId, front: front, back: back, example: example);
    if (isSignedIn) unawaited(syncNow());
  }

  Future<void> deleteCard(String cardId, String deckId) async {
    await db.softDeleteCard(cardId, deckId);
    if (isSignedIn) unawaited(syncNow());
  }

  Future<void> setDeckSrsSettings(DeckView deck, DeckSrsSettings settings) async {
    await db.updateDeckSrsSettings(deck.id, settings, markPending: deck.canEdit);
    if (deck.canEdit && isSignedIn) unawaited(syncNow());
  }

  Future<void> setCardLearned(String cardId, bool learned) async {
    await db.setCardLearned(cardId: cardId, ownerId: activeOwnerId, learned: learned);
    if (isSignedIn) unawaited(syncNow());
  }

  Future<void> setDeckLanguage(DeckView deck, String language) async {
    await db.updateDeckLanguage(deck.id, language, markPending: deck.canEdit);
    if (deck.canEdit && isSignedIn) unawaited(syncNow());
  }

  Future<void> renameDeck(String deckId, String title) async {
    await db.renameDeck(deckId, title);
    if (isSignedIn) unawaited(syncNow());
  }

  Future<void> deleteDeck(String deckId) async {
    await db.softDeleteDeck(deckId);
    if (isSignedIn) unawaited(syncNow());
  }

  Future<String> copyDeckToPersonal(DeckView source) async {
    final newDeckId = newId();
    await db.copyDeckLocally(
      sourceDeckId: source.id,
      newDeckId: newDeckId,
      ownerId: activeOwnerId,
      title: '${source.title} (Personal)',
      language: source.language,
      nextId: newId,
    );
    if (isSignedIn) unawaited(syncNow());
    return newDeckId;
  }

  Future<SrsState> submitCardReview(String cardId, ReviewRating rating) async {
    final next = await db.recordReview(
      reviewId: newId(),
      ownerId: activeOwnerId,
      cardId: cardId,
      rating: rating,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );
    if (isSignedIn) unawaited(syncNow());
    return next;
  }

  Future<void> setPendingInviteToken(String? token) async {
    _pendingInviteToken = token;
    if (token == null || token.isEmpty) {
      await _prefs?.remove(_pendingInviteKey);
    } else {
      await _prefs?.setString(_pendingInviteKey, token);
    }
    notifyListeners();
  }

  Future<({String deckId, String title, String role})> acceptInviteToken(String rawInput) async {
    final token = extractInviteToken(rawInput);
    if (token == null) {
      throw ApiException('validation_error', 'Invalid invite link or code.');
    }
    if (!isSignedIn) {
      await setPendingInviteToken(token);
      throw ApiException('unauthenticated', 'Please sign in with your Brdysch account to join this deck.');
    }
    final res = await api.acceptDeckInvite(_token, token);
    if (_pendingInviteToken == token) {
      await setPendingInviteToken(null);
    }
    await syncNow(fullRefresh: true);
    await refreshDeckAccess(res.deckId).catchError((_) => null);
    return res;
  }

  Future<({String deckId, String title, String role})?> consumePendingInvite() async {
    final tok = _pendingInviteToken;
    if (tok == null || tok.isEmpty || !isSignedIn) return null;
    await setPendingInviteToken(null);
    final res = await api.acceptDeckInvite(_token, tok);
    await syncNow(fullRefresh: true);
    await refreshDeckAccess(res.deckId).catchError((_) => null);
    return res;
  }

  Future<DeckAccessInfo?> refreshDeckAccess(String deckId) async {
    if (!isSignedIn) return null;
    // Ensure a newly created local deck is pushed to the server before requesting access info.
    final pending = await db.loadPendingMutations(activeOwnerId);
    if (pending.decks.any((d) => d.id == deckId)) {
      await syncNow();
    }
    final info = await api.fetchDeckAccess(_token, deckId);
    _accessCache[deckId] = info;
    await db.updateDeckAccessPreview(
      deckId,
      memberCount: info.members.length,
      preview: info.members
          .take(6)
          .map((m) => DeckMemberPreviewItem(userId: m.userId, name: m.name, role: m.role))
          .toList(),
      accessRole: info.myRole,
      isOwner: info.myRole == 'owner',
    );
    notifyListeners();
    return info;
  }

  Future<DeckInviteInfo> getOrCreateDeckInvite(
    String deckId,
    String role, {
    bool reset = false,
  }) async {
    final pending = await db.loadPendingMutations(activeOwnerId);
    if (pending.decks.any((d) => d.id == deckId)) {
      await syncNow();
    }
    final invite = await api.createDeckInvite(_token, deckId, role, reset: reset);
    await refreshDeckAccess(deckId).catchError((_) => null);
    return invite;
  }

  Future<void> revokeDeckInvite(String deckId, String role) async {
    await api.revokeDeckInvite(_token, deckId, role);
    await refreshDeckAccess(deckId).catchError((_) => null);
  }

  Future<DeckAccessInfo> updateMemberRole(String deckId, String userId, String role) async {
    final info = await api.updateDeckMemberRole(_token, deckId, userId, role);
    _accessCache[deckId] = info;
    await db.updateDeckAccessPreview(
      deckId,
      memberCount: info.members.length,
      preview: info.members
          .take(6)
          .map((m) => DeckMemberPreviewItem(userId: m.userId, name: m.name, role: m.role))
          .toList(),
      accessRole: info.myRole,
      isOwner: info.myRole == 'owner',
    );
    notifyListeners();
    return info;
  }

  Future<void> removeMember(String deckId, String userId) async {
    await api.removeDeckMember(_token, deckId, userId);
    await refreshDeckAccess(deckId).catchError((_) => null);
  }

  Future<({bool shared, String filename, String csv})> exportDeckCsv(DeckView deck) async {
    final cards = await db.watchCardsForDeck(deck.id, activeOwnerId).first;
    final csv = buildCsvForDeck(cards);
    final filename = buildSafeCsvFilename(deck.title);
    final shared = await exportCsvFile(filename: filename, content: csv);
    return (shared: shared, filename: filename, csv: csv);
  }
}
