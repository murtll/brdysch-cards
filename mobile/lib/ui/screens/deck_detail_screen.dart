import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/local/app_database.dart';
import '../../domain/languages.dart';
import '../../domain/srs.dart';
import '../../state/app_controller.dart';
import '../../theme/brdysch_theme.dart';
import '../widgets/apple_ui.dart';
import '../widgets/deck_access_sheet.dart';
import '../widgets/deck_settings_sheet.dart';
import 'csv_import_screen.dart';
import 'study_screen.dart';

class DeckDetailScreen extends StatefulWidget {
  const DeckDetailScreen({
    super.key,
    required this.controller,
    required this.deckId,
  });

  final AppController controller;
  final String deckId;

  @override
  State<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends State<DeckDetailScreen> {
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _initTts();
    if (widget.controller.isSignedIn) {
      unawaited(widget.controller.refreshDeckAccess(widget.deckId).catchError((_) => null));
    }
  }

  Future<void> _initTts() async {
    try {
      await _tts.setSharedInstance(true);
      await _tts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        ],
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _speak(String text, String language) async {
    await _tts.stop();
    await _tts.setLanguage(language);
    await _tts.speak(text);
  }

  Future<void> _showCardSheet({CardView? existing}) async {
    final frontCtrl = TextEditingController(text: existing?.front ?? '');
    final backCtrl = TextEditingController(text: existing?.back ?? '');
    final exampleCtrl = TextEditingController(text: existing?.example ?? '');

    final saved = await showAppleFormSheet<bool>(
      context: context,
      title: existing == null ? 'Add word' : 'Edit word',
      saveLabel: 'Save',
      bodyBuilder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppleField(controller: frontCtrl, label: 'Word', placeholder: 'e.g. der Apfel', autofocus: true),
          const SizedBox(height: 12),
          AppleField(controller: backCtrl, label: 'Translation', placeholder: 'e.g. яблоко'),
          const SizedBox(height: 12),
          AppleField(controller: exampleCtrl, label: 'Example (optional)', placeholder: 'Context sentence'),
          if (existing?.progress?.learned ?? false) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () async {
                await widget.controller.setCardLearned(existing!.id, false);
                if (sheetCtx.mounted) Navigator.of(sheetCtx).pop(false);
              },
              icon: const Icon(LucideIcons.rotateCcw, size: 15),
              label: const Text('Resume studying (unmark Learned)'),
            ),
          ],
        ],
      ),
      onSave: () {
        if (frontCtrl.text.trim().isEmpty || backCtrl.text.trim().isEmpty) return null;
        return true;
      },
    );

    if (saved != true) return;
    final front = frontCtrl.text.trim();
    final back = backCtrl.text.trim();
    if (front.isEmpty || back.isEmpty) return;

    if (existing == null) {
      await widget.controller.addCard(
        deckId: widget.deckId,
        front: front,
        back: back,
        example: exampleCtrl.text.trim(),
      );
    } else {
      await widget.controller.updateCard(
        cardId: existing.id,
        deckId: widget.deckId,
        front: front,
        back: back,
        example: exampleCtrl.text.trim(),
      );
    }
  }

  Future<void> _copyToPersonal(DeckView deck) async {
    final newId = await widget.controller.copyDeckToPersonal(deck);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to your personal decks.')),
    );
    Navigator.of(context).pushReplacement(
      CupertinoPageRoute(
        builder: (_) => DeckDetailScreen(controller: widget.controller, deckId: newId),
      ),
    );
  }

  Future<void> _renameDeck(DeckView deck) async {
    final ctrl = TextEditingController(text: deck.title);
    final nextTitle = await showAppleFormSheet<String>(
      context: context,
      title: 'Rename deck',
      saveLabel: 'Save',
      bodyBuilder: (_) => AppleField(controller: ctrl, label: 'Deck title', autofocus: true),
      onSave: () {
        final t = ctrl.text.trim();
        return t.isEmpty ? null : t;
      },
    );
    if (nextTitle != null && nextTitle.isNotEmpty) {
      await widget.controller.renameDeck(deck.id, nextTitle);
    }
  }

  Future<void> _pickDeckLanguage(DeckView deck) async {
    final picked = await showAppleLanguagePicker(context, deck.language);
    if (picked == null || picked == deck.language) return;
    await widget.controller.setDeckLanguage(deck, picked);
  }

  Future<void> _exportCsv(DeckView deck) async {
    if (deck.cardCount == 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No words in this deck to export yet.')),
      );
      return;
    }
    final res = await widget.controller.exportDeckCsv(deck);
    if (!mounted) return;
    if (res.shared) {
      if (kIsWeb) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Downloaded ${res.filename}')),
        );
      }
      return;
    }
    await Clipboard.setData(ClipboardData(text: res.csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('CSV copied to clipboard.')),
    );
  }

  Future<void> _openAccessSheet(DeckView deck) async {
    final leftDeck = await showDeckAccessSheet(
      context: context,
      controller: widget.controller,
      deck: deck,
    );
    if (leftDeck == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openDeckActions(DeckView deck) async {
    final isLeave = deck.isBoard || !deck.isOwner;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(deck.title),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              _openAccessSheet(deck);
            },
            child: Text(
              deck.isOwner && !deck.isBoard
                  ? 'Share & access (${deck.memberCount})'
                  : 'Who has access (${deck.memberCount})',
            ),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              _exportCsv(deck);
            },
            child: const Text('Export deck to CSV'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              showDeckSettingsSheet(context: context, controller: widget.controller, deck: deck);
            },
            child: const Text('Deck settings (language & intervals)'),
          ),
          if (deck.isBoard || !deck.isOwner)
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                _copyToPersonal(deck);
              },
              child: const Text('Copy to personal'),
            ),
          if (deck.canEdit) ...[
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                _renameDeck(deck);
              },
              child: const Text('Rename deck'),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (_) => CsvImportScreen(
                      controller: widget.controller,
                      targetDeckId: deck.id,
                      targetDeckTitle: deck.title,
                      targetLanguage: deck.language,
                    ),
                  ),
                );
              },
              child: const Text('Import CSV into deck'),
            ),
          ],
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.of(ctx).pop();
              final confirmed = await showCupertinoDialog<bool>(
                context: context,
                builder: (dCtx) => CupertinoAlertDialog(
                  title: Text(
                    deck.isBoard
                        ? 'Remove board deck?'
                        : (!deck.isOwner ? 'Leave shared deck?' : 'Delete deck?'),
                  ),
                  content: Text(
                    deck.isBoard
                        ? '“${deck.title}” will be removed from your app, while staying available for other board members.'
                        : (!deck.isOwner
                            ? '“${deck.title}” will be removed from your account, while staying available for other members.'
                            : '“${deck.title}” and its cards will be deleted for everyone.'),
                  ),
                  actions: [
                    CupertinoDialogAction(
                      onPressed: () => Navigator.of(dCtx).pop(false),
                      child: const Text('Cancel'),
                    ),
                    CupertinoDialogAction(
                      isDestructiveAction: true,
                      onPressed: () => Navigator.of(dCtx).pop(true),
                      child: Text(deck.isBoard ? 'Remove' : (!deck.isOwner ? 'Leave' : 'Delete')),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await widget.controller.deleteDeck(deck.id);
                if (mounted) Navigator.of(context).pop();
              }
            },
            child: Text(
              deck.isBoard
                  ? 'Remove from my decks'
                  : (isLeave ? 'Leave shared deck' : 'Delete deck'),
            ),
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
    final ownerId = widget.controller.activeOwnerId;

    return StreamBuilder<DeckView?>(
      stream: widget.controller.db.watchDeck(widget.deckId, ownerId),
      builder: (context, deckSnap) {
        final deck = deckSnap.data;
        if (deck == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Deck not found')),
          );
        }

        final lang = findDeckLanguage(deck.language);
        final ownerPreview = deck.membersPreview.where((m) => m.role == 'owner').firstOrNull;

        return Scaffold(
          appBar: AppBar(
            title: Text(deck.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            actions: [
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                onPressed: () => _pickDeckLanguage(deck),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: c.surfaceMuted,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: c.line),
                  ),
                  child: Text(lang.shortCode, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.inkSoft)),
                ),
              ),
              CupertinoButton(
                padding: const EdgeInsets.only(right: 12, left: 4),
                onPressed: () => _openDeckActions(deck),
                child: Icon(LucideIcons.ellipsis, size: 20, color: c.inkSoft),
              ),
            ],
          ),
          floatingActionButton: deck.canEdit
              ? FloatingActionButton(
                  onPressed: () => _showCardSheet(),
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  elevation: 1,
                  child: const Icon(LucideIcons.plus),
                )
              : null,
          body: StreamBuilder<List<CardView>>(
            stream: widget.controller.db.watchCardsForDeck(deck.id, ownerId),
            builder: (context, cardsSnap) {
              final allCards = cardsSnap.data ?? const [];
              final learnedCount = allCards.where((c) => c.progress?.learned ?? false).length;
              final activeCount = allCards.length - learnedCount;
              final q = _query.trim().toLowerCase();
              final cards = q.isEmpty
                  ? allCards
                  : allCards
                      .where((card) =>
                          card.front.toLowerCase().contains(q) ||
                          card.back.toLowerCase().contains(q))
                      .toList();

              return Column(
                children: [
                  if (!deck.canEdit)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: c.surfaceSunken,
                        border: Border(bottom: BorderSide(color: c.line)),
                      ),
                      child: Row(
                        children: [
                          Icon(LucideIcons.lock, size: 15, color: c.inkMuted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              deck.isBoard
                                  ? (deck.boardTitle != null && deck.boardTitle!.isNotEmpty
                                      ? 'From board “${deck.boardTitle}” (read-only).'
                                      : 'From a Brdysch board (read-only).')
                                  : (ownerPreview != null
                                      ? 'Shared by ${ownerPreview.name} (read-only).'
                                      : 'Shared deck (read-only).'),
                              style: TextStyle(fontSize: 12, color: c.inkMuted),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _copyToPersonal(deck),
                            icon: const Icon(LucideIcons.copy, size: 14),
                            label: const Text('Copy to personal'),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: _DeckAccessStrip(
                      deck: deck,
                      currentUserId: ownerId,
                      currentUserName: widget.controller.user?.name ?? 'You',
                      onTap: () => _openAccessSheet(deck),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: activeCount == 0
                                ? null
                                : () => Navigator.of(context).push(
                                      CupertinoPageRoute(
                                        builder: (_) => StudyScreen(
                                          controller: widget.controller,
                                          deck: deck,
                                          dueOnly: deck.dueCount > 0,
                                        ),
                                      ),
                                    ),
                            icon: const Icon(LucideIcons.play, size: 15),
                            label: Text(deck.dueCount > 0 ? 'Study due (${deck.dueCount})' : 'Practice all'),
                          ),
                        ),
                        if (deck.dueCount > 0 && activeCount > deck.dueCount) ...[
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).push(
                              CupertinoPageRoute(
                                builder: (_) => StudyScreen(
                                  controller: widget.controller,
                                  deck: deck,
                                  dueOnly: false,
                                ),
                              ),
                            ),
                            child: const Text('All'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (learnedCount > 0)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                      child: Row(
                        children: [
                          Icon(LucideIcons.circleCheck, size: 14, color: c.success),
                          const SizedBox(width: 6),
                          Text(
                            '$learnedCount ${learnedCount == 1 ? 'word' : 'words'} learned',
                            style: TextStyle(fontSize: 12, color: c.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  if (allCards.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: CupertinoSearchTextField(
                        controller: _searchCtrl,
                        placeholder: 'Search words',
                        style: TextStyle(fontSize: 14, color: c.ink),
                        backgroundColor: c.surface,
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                  Expanded(
                    child: cards.isEmpty
                        ? Center(
                            child: Text(
                              deck.canEdit ? 'No words yet. Tap + to add your first card.' : 'No words in this deck yet.',
                              style: TextStyle(fontSize: 13, color: c.inkMuted),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                            itemCount: cards.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (_, idx) {
                              final card = cards[idx];
                              final isLearned = card.progress?.learned ?? false;
                              final nowMs = DateTime.now().millisecondsSinceEpoch;
                              final dueLabel = isLearned ? null : formatDueStatus(card.progress, nowMs);
                              final isDueNow = !isLearned && (card.progress == null || card.progress!.dueAt <= nowMs);
                              return Card(
                                child: InkWell(
                                  onTap: deck.canEdit ? () => _showCardSheet(existing: card) : null,
                                  borderRadius: BorderRadius.circular(10),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                card.front,
                                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.ink),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                card.back,
                                                style: TextStyle(fontSize: 13, color: c.inkSoft),
                                              ),
                                              if (card.example.isNotEmpty) ...[
                                                const SizedBox(height: 4),
                                                Text(
                                                  card.example,
                                                  style: TextStyle(fontSize: 11, color: c.inkMuted),
                                                ),
                                              ],
                                              if (isLearned) ...[
                                                const SizedBox(height: 6),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: c.successSoft,
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    'Learned',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w600,
                                                      color: c.success,
                                                    ),
                                                  ),
                                                ),
                                              ] else if (dueLabel != null) ...[
                                                const SizedBox(height: 5),
                                                Text(
                                                  dueLabel,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: isDueNow ? FontWeight.w500 : FontWeight.w400,
                                                    color: isDueNow && card.progress != null ? c.accent : c.inkFaint,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        CupertinoButton(
                                          padding: const EdgeInsets.all(6),
                                          onPressed: () => _speak(card.front, deck.language),
                                          child: Icon(LucideIcons.volume2, size: 17, color: c.inkMuted),
                                        ),
                                        if (deck.canEdit) ...[
                                          CupertinoButton(
                                            padding: const EdgeInsets.all(6),
                                            onPressed: () => _showCardSheet(existing: card),
                                            child: Icon(LucideIcons.pencil, size: 16, color: c.inkMuted),
                                          ),
                                          CupertinoButton(
                                            padding: const EdgeInsets.all(6),
                                            onPressed: () => widget.controller.deleteCard(card.id, deck.id),
                                            child: Icon(LucideIcons.trash2, size: 16, color: c.danger),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _DeckAccessStrip extends StatelessWidget {
  const _DeckAccessStrip({
    required this.deck,
    required this.currentUserId,
    required this.currentUserName,
    required this.onTap,
  });

  final DeckView deck;
  final String currentUserId;
  final String currentUserName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final preview = deck.membersPreview;
    final avatars = preview.isNotEmpty
        ? preview.take(3).toList()
        : [
            DeckMemberPreviewItem(
              userId: currentUserId,
              name: currentUserName,
              role: deck.accessRole,
            ),
          ];

    final isOnlyYou = deck.memberCount <= 1 && deck.isOwner && !deck.isBoard;
    final titleText = isOnlyYou
        ? 'Only you have access'
        : '${deck.memberCount} ${deck.memberCount == 1 ? 'person has' : 'people have'} access';

    String summaryText;
    if (isOnlyYou) {
      summaryText = 'Share via invite link (Editor or Viewer)';
    } else if (preview.isEmpty) {
      summaryText = 'Tap to view members';
    } else {
      summaryText = preview
          .map((m) {
            final labelName = m.userId == currentUserId ? 'You' : m.name.split(' ').first;
            final roleLabel = switch (m.role) {
              'owner' => 'Owner',
              'editor' => 'Editor',
              _ => 'Viewer',
            };
            return '$labelName ($roleLabel)';
          })
          .join(' · ');
    }

    final stackWidth = 28.0 + (avatars.length - 1) * 18.0;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: stackWidth,
                height: 28,
                child: Stack(
                  children: [
                    for (var i = 0; i < avatars.length; i++)
                      Positioned(
                        left: i * 18.0,
                        child: DeckAvatar(
                          name: avatars[i].name,
                          colorIndex: i,
                          size: 28,
                          ringColor: c.surface,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      summaryText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: c.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (deck.isOwner && !deck.isBoard) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.accentSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Share',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.accentInk),
                  ),
                ),
                const SizedBox(width: 4),
              ] else ...[
                Text(
                  'View',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkMuted),
                ),
                const SizedBox(width: 2),
              ],
              Icon(LucideIcons.chevronRight, size: 15, color: c.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}
