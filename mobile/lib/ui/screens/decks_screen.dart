import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/local/app_database.dart';
import '../../data/remote/api_client.dart';
import '../../domain/languages.dart';
import '../../state/app_controller.dart';
import '../../theme/brdysch_theme.dart';
import '../widgets/apple_ui.dart';
import '../widgets/brdysch_logo.dart';
import 'auth_screen.dart';
import 'csv_import_screen.dart';
import 'deck_detail_screen.dart';
import 'study_screen.dart';

enum _DeckFilter { all, personal, board }

class DecksScreen extends StatefulWidget {
  const DecksScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<DecksScreen> createState() => _DecksScreenState();
}

class _DecksScreenState extends State<DecksScreen> {
  _DeckFilter _filter = _DeckFilter.all;
  bool _handlingInvite = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeConsumePendingInvite());
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    _maybeConsumePendingInvite();
  }

  Future<void> _maybeConsumePendingInvite() async {
    if (_handlingInvite || !mounted) return;
    if (!widget.controller.isSignedIn || widget.controller.pendingInviteToken == null) return;
    _handlingInvite = true;
    try {
      final res = await widget.controller.consumePendingInvite();
      if (!mounted || res == null) return;
      final roleName = res.role == 'owner' ? 'owner' : res.role;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Joined “${res.title}” as $roleName.')),
      );
      Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (_) => DeckDetailScreen(controller: widget.controller, deckId: res.deckId),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not join deck: $e')),
        );
      }
    } finally {
      _handlingInvite = false;
    }
  }

  Future<void> _joinByLinkDialog() async {
    final linkCtrl = TextEditingController();
    final raw = await showAppleFormSheet<String>(
      context: context,
      title: 'Join shared deck',
      saveLabel: 'Join',
      bodyBuilder: (ctx) {
        final c = ctx.bc;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppleField(
              controller: linkCtrl,
              label: 'Invite link or code',
              placeholder: 'https://cards.brdysch.online/join/...',
              autofocus: true,
              autocorrect: false,
            ),
            const SizedBox(height: 8),
            Text(
              'A Brdysch account is required to join shared decks.',
              style: TextStyle(fontSize: 12, color: c.inkMuted),
            ),
          ],
        );
      },
      onSave: () {
        final v = linkCtrl.text.trim();
        return v.isEmpty ? null : v;
      },
    );
    if (raw == null || !mounted) return;
    try {
      final res = await widget.controller.acceptInviteToken(raw);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Joined “${res.title}” as ${res.role}.')),
      );
      Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (_) => DeckDetailScreen(controller: widget.controller, deckId: res.deckId),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'unauthenticated') {
        Navigator.of(context).push(
          CupertinoPageRoute(builder: (_) => AuthScreen(controller: widget.controller)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _createDeckDialog() async {
    final titleCtrl = TextEditingController();
    var selectedLang = 'en-US';

    final res = await showAppleFormSheet<({String title, String language})>(
      context: context,
      title: 'New deck',
      saveLabel: 'Create',
      bodyBuilder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppleField(
              controller: titleCtrl,
              label: 'Deck title',
              placeholder: 'e.g. German B1',
              autofocus: true,
            ),
            const SizedBox(height: 12),
            AppleSelectRow(
              label: 'Pronunciation language',
              valueText: findDeckLanguage(selectedLang).name,
              onTap: () async {
                final picked = await showAppleLanguagePicker(ctx, selectedLang);
                if (picked != null) setSheetState(() => selectedLang = picked);
              },
            ),
          ],
        ),
      ),
      onSave: () {
        final t = titleCtrl.text.trim();
        if (t.isEmpty) return null;
        return (title: t, language: selectedLang);
      },
    );

    if (res != null) {
      final id = await widget.controller.createPersonalDeck(
        title: res.title,
        language: res.language,
      );
      if (mounted) {
        Navigator.of(context).push(
          CupertinoPageRoute(
            builder: (_) => DeckDetailScreen(controller: widget.controller, deckId: id),
          ),
        );
      }
    }
  }

  void _openAccountMenu() {
    final user = widget.controller.user;
    if (user == null) {
      Navigator.of(context).push(
        CupertinoPageRoute(builder: (_) => AuthScreen(controller: widget.controller)),
      );
      return;
    }

    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(user.name),
        message: Text(user.email),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.of(ctx).pop();
              await widget.controller.signOut();
            },
            child: const Text('Sign out'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final ctrl = widget.controller;

    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final isDark = ctrl.themeMode == ThemeMode.dark;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const BrdyschLogo(height: 18),
                const SizedBox(width: 8),
                Text('Cards', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.ink)),
              ],
            ),
            actions: [
              if (ctrl.isSignedIn)
                CupertinoButton(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  onPressed: ctrl.syncing ? null : () => ctrl.syncNow(fullRefresh: true),
                  child: ctrl.syncing
                      ? const CupertinoActivityIndicator(radius: 8)
                      : Icon(LucideIcons.refreshCw, size: 18, color: c.inkSoft),
                ),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                onPressed: ctrl.toggleTheme,
                child: Icon(isDark ? LucideIcons.sun : LucideIcons.moon, size: 18, color: c.inkSoft),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 10, left: 2),
                child: OutlinedButton.icon(
                  onPressed: _openAccountMenu,
                  icon: Icon(LucideIcons.user, size: 14, color: ctrl.isSignedIn ? c.accent : c.inkMuted),
                  label: Text(
                    ctrl.user?.name.split(' ').first ?? 'Sign in',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          body: StreamBuilder<List<DeckView>>(
            stream: ctrl.db.watchDecks(ctrl.activeOwnerId),
            builder: (context, snap) {
              final all = snap.data ?? const [];
              final filtered = all.where((d) {
                switch (_filter) {
                  case _DeckFilter.all:
                    return true;
                  case _DeckFilter.personal:
                    return !d.isBoard;
                  case _DeckFilter.board:
                    return d.isBoard;
                }
              }).toList();

              return RefreshIndicator.adaptive(
                onRefresh: () => ctrl.syncNow(fullRefresh: true),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (!ctrl.isSignedIn && ctrl.pendingInviteToken != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: c.accentSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: c.accent.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Invite link to a shared deck',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.accentInk),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sign in with your Brdysch account to join this deck. Guests do not have access.',
                              style: TextStyle(fontSize: 12, color: c.inkSoft),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                FilledButton(
                                  onPressed: () => Navigator.of(context).push(
                                    CupertinoPageRoute(builder: (_) => AuthScreen(controller: ctrl)),
                                  ),
                                  child: const Text('Sign in to join'),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: () => unawaited(ctrl.setPendingInviteToken(null)),
                                  child: const Text('Dismiss'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ] else if (!ctrl.isSignedIn) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(LucideIcons.cloudOff, size: 18, color: c.inkMuted),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Guest mode: decks are stored offline. Sign in with Brdysch ID to sync and share decks.',
                                  style: TextStyle(fontSize: 12, color: c.inkSoft),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: () => Navigator.of(context).push(
                                  CupertinoPageRoute(builder: (_) => AuthScreen(controller: ctrl)),
                                ),
                                child: const Text('Sign in'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (ctrl.lastSyncError != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: c.warnSoft,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.warn.withValues(alpha: 0.4)),
                        ),
                        child: Text(ctrl.lastSyncError!, style: TextStyle(fontSize: 12, color: c.warn)),
                      ),
                    ],
                    CupertinoSlidingSegmentedControl<_DeckFilter>(
                      groupValue: _filter,
                      backgroundColor: c.surfaceMuted,
                      thumbColor: c.surface,
                      onValueChanged: (v) {
                        if (v != null) setState(() => _filter = v);
                      },
                      children: {
                        _DeckFilter.all: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text('All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.ink)),
                        ),
                        _DeckFilter.personal: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text('My decks', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.ink)),
                        ),
                        _DeckFilter.board: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text('From boards', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.ink)),
                        ),
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _createDeckDialog,
                            icon: const Icon(LucideIcons.plus, size: 15),
                            label: const Text('New deck'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final count = await Navigator.of(context).push<int>(
                                CupertinoPageRoute(builder: (_) => CsvImportScreen(controller: ctrl)),
                              );
                              if (count != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Imported $count cards.')),
                                );
                              }
                            },
                            icon: const Icon(LucideIcons.upload, size: 15),
                            label: const Text('Import CSV'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _joinByLinkDialog,
                      icon: const Icon(LucideIcons.link, size: 15),
                      label: const Text('Join shared deck by invite link'),
                    ),
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(LucideIcons.layers, size: 32, color: c.inkFaint),
                              const SizedBox(height: 8),
                              Text(
                                'No decks yet',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Create a deck, import a CSV file, or join via an invite link.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 12, color: c.inkMuted),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      for (final deck in filtered) ...[
                        _DeckCard(
                          deck: deck,
                          onOpen: () => Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (_) => DeckDetailScreen(controller: ctrl, deckId: deck.id),
                            ),
                          ),
                          onStudy: deck.cardCount == 0
                              ? null
                              : () => Navigator.of(context).push(
                                    CupertinoPageRoute(
                                      builder: (_) => StudyScreen(
                                        controller: ctrl,
                                        deck: deck,
                                        dueOnly: deck.dueCount > 0,
                                      ),
                                    ),
                                  ),
                        ),
                        const SizedBox(height: 10),
                      ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _DeckCard extends StatelessWidget {
  const _DeckCard({
    required this.deck,
    required this.onOpen,
    required this.onStudy,
  });

  final DeckView deck;
  final VoidCallback onOpen;
  final VoidCallback? onStudy;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final lang = findDeckLanguage(deck.language);
    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      deck.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.ink),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (!deck.isBoard && !deck.isShared)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: c.surfaceMuted,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Personal',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: c.inkMuted),
                            ),
                          )
                        else if (!deck.isBoard && deck.isShared) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: c.accentSoft,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Shared · ${deck.memberCount}',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: c.accentInk),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: c.surfaceMuted,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              deck.isOwner ? 'Owner' : (deck.canEdit ? 'Editor' : 'View only'),
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: c.inkSoft),
                            ),
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: c.surfaceMuted,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              deck.canEdit ? 'Shared' : 'External',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: c.inkSoft),
                            ),
                          ),
                        ],
                        if (deck.isBoard || (deck.boardTitle != null && deck.boardTitle!.isNotEmpty))
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: c.accentSoft,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              (deck.boardTitle != null && deck.boardTitle!.isNotEmpty)
                                  ? 'Board: ${deck.boardTitle}'
                                  : 'Board',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: c.accentInk,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${deck.dueCount} due · ${deck.cardCount} ${deck.cardCount == 1 ? 'card' : 'cards'} · ${lang.shortCode}',
                      style: TextStyle(fontSize: 12, color: c.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (onStudy != null)
                OutlinedButton.icon(
                  onPressed: onStudy,
                  icon: const Icon(LucideIcons.play, size: 13),
                  label: const Text('Practice'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
