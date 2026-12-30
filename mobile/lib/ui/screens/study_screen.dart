import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/local/app_database.dart';
import '../../domain/languages.dart';
import '../../domain/srs.dart';
import '../../state/app_controller.dart';
import '../../theme/brdysch_theme.dart';
import '../widgets/apple_ui.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({
    super.key,
    required this.controller,
    required this.deck,
    this.dueOnly = true,
  });

  final AppController controller;
  final DeckView deck;
  final bool dueOnly;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  late final AnimationController _flipCtrl;

  late String _language;
  late DeckSrsSettings _settings;
  List<CardView> _queue = const [];
  final Set<String> _reviewedCardIds = {};
  int _index = 0;
  bool _loading = true;
  bool _showBack = false;
  bool _finishedEarly = false;

  @override
  void initState() {
    super.initState();
    _language = widget.deck.language;
    _settings = widget.deck.srsSettings;
    _flipCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _initTts();
    _loadQueue(dueOnly: widget.dueOnly);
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
      await _tts.setLanguage(_language);
    } catch (_) {}
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    _tts.stop().catchError((_) {});
    super.dispose();
  }

  Future<void> _loadQueue({required bool dueOnly}) async {
    final freshDeck = await widget.controller.db
        .watchDeck(widget.deck.id, widget.controller.activeOwnerId)
        .first
        .catchError((_) => widget.deck);
    final settings = freshDeck?.srsSettings ?? widget.deck.srsSettings;
    final items = List<CardView>.from(
      await widget.controller.db.loadStudyQueue(
        widget.deck.id,
        widget.controller.activeOwnerId,
        dueOnly: dueOnly,
      ),
    );
    if (settings.shuffle && items.length > 1) {
      items.shuffle(math.Random());
    }
    if (mounted) {
      setState(() {
        _settings = settings;
        _queue = items;
        _reviewedCardIds.clear();
        _index = 0;
        _showBack = false;
        _finishedEarly = false;
        _flipCtrl.value = 0;
        _loading = false;
      });
    }
  }

  void _flip() {
    if (_showBack) {
      _flipCtrl.reverse();
    } else {
      _flipCtrl.forward();
    }
    setState(() => _showBack = !_showBack);
  }

  Future<void> _speak(String text) async {
    await _tts.stop();
    await _tts.setLanguage(_language);
    await _tts.speak(text);
  }

  Future<void> _pickLanguage() async {
    final picked = await showAppleLanguagePicker(context, _language);
    if (picked == null || picked == _language) return;
    setState(() => _language = picked);
    await _tts.setLanguage(picked);
    await widget.controller.setDeckLanguage(widget.deck, picked);
  }

  void _finishSession() {
    if (_reviewedCardIds.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _finishedEarly = true);
  }

  Future<void> _rate(ReviewRating rating) async {
    final current = _queue[_index];
    await widget.controller.submitCardReview(current.id, rating);

    final nextQueue = List<CardView>.from(_queue);
    final nextState = computeNextReview(
      current.progress,
      rating,
      DateTime.now().millisecondsSinceEpoch,
      _settings,
    );
    if (rating == ReviewRating.again && _settings.endlessMode) {
      nextQueue.add(current);
    }
    if (nextState.learned && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text('"${current.front}" marked as learned'),
        ),
      );
    }

    setState(() {
      _reviewedCardIds.add(current.id);
      _queue = nextQueue;
      _index += 1;
      _showBack = false;
      _flipCtrl.value = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final done = !_loading && (_index >= _queue.length || _finishedEarly);
    final inActiveSession = !_loading && !done && _queue.isNotEmpty;
    final card = inActiveSession ? _queue[_index] : null;
    final now = DateTime.now().millisecondsSinceEpoch;
    final uniqueCount = _reviewedCardIds.length;
    final remainingCount = math.max(0, _queue.length - _index);
    final langShort = findDeckLanguage(_language).shortCode;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !inActiveSession,
        title: Text(widget.deck.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        actions: [
          CupertinoButton(
            padding: EdgeInsets.symmetric(horizontal: inActiveSession ? 6 : 10),
            onPressed: _pickLanguage,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: c.surfaceMuted,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: c.line),
              ),
              child: Text(langShort, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.inkSoft)),
            ),
          ),
          if (inActiveSession)
            Padding(
              padding: const EdgeInsets.only(right: 12, left: 4),
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                onPressed: _finishSession,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.surfaceMuted,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.lineStrong),
                  ),
                  child: Text(
                    'Finish',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.ink),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CupertinoActivityIndicator())
          : done
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: c.successSoft,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(LucideIcons.check, size: 24, color: c.success),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _finishedEarly && remainingCount > 0
                                    ? 'Session finished'
                                    : (uniqueCount == 0 ? 'Nothing due right now' : 'Session complete'),
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.ink),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _finishedEarly && remainingCount > 0
                                    ? 'Reviewed $uniqueCount of ${_queue.length} ${_queue.length == 1 ? 'card' : 'cards'} · Progress saved.'
                                    : (uniqueCount == 0
                                        ? 'All cards in this deck are scheduled for later.'
                                        : 'Reviewed $uniqueCount ${uniqueCount == 1 ? 'card' : 'cards'}.'),
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 13, color: c.inkMuted),
                              ),
                              const SizedBox(height: 18),
                              if (_finishedEarly && remainingCount > 0)
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 10,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton(
                                      onPressed: () => setState(() => _finishedEarly = false),
                                      child: Text('Continue ($remainingCount left)'),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.of(context).pop(),
                                      child: const Text('Back to deck'),
                                    ),
                                  ],
                                )
                              else
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 10,
                                  runSpacing: 8,
                                  children: [
                                    OutlinedButton(
                                      onPressed: () => Navigator.of(context).pop(),
                                      child: const Text('Back to deck'),
                                    ),
                                    FilledButton(
                                      onPressed: () async {
                                        setState(() => _loading = true);
                                        await _loadQueue(dueOnly: false);
                                      },
                                      child: const Text('Practice all'),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              '${_index + 1} / ${_queue.length}',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.inkSoft),
                            ),
                            const Spacer(),
                            Text(
                              '$uniqueCount reviewed',
                              style: TextStyle(fontSize: 12, color: c.inkMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: (_index + 1) / _queue.length,
                          backgroundColor: c.line,
                          color: c.accent,
                          minHeight: 5,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: GestureDetector(
                            onTap: _flip,
                            child: AnimatedBuilder(
                              animation: _flipCtrl,
                              builder: (context, _) {
                                final angle = _flipCtrl.value * math.pi;
                                final isBackVisible = angle > math.pi / 2;
                                return Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, 0.001)
                                    ..rotateY(angle),
                                  child: isBackVisible
                                      ? Transform(
                                          alignment: Alignment.center,
                                          transform: Matrix4.identity()..rotateY(math.pi),
                                          child: _FlashcardSurface(
                                            caption: 'TRANSLATION',
                                            primaryText: card!.back,
                                            secondaryText: card.example,
                                            accentColor: c.surfaceSunken,
                                            onSpeak: () => _speak(card.front),
                                          ),
                                        )
                                      : _FlashcardSurface(
                                          caption: 'WORD · TAP TO FLIP',
                                          primaryText: card!.front,
                                          secondaryText: '',
                                          accentColor: c.surface,
                                          onSpeak: () => _speak(card.front),
                                        ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (!_showBack)
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: FilledButton(
                              onPressed: _flip,
                              child: const Text('Show translation'),
                            ),
                          )
                        else
                          Row(
                            children: [
                              for (final rating in ReviewRating.values) ...[
                                Expanded(
                                  child: _RatingButton(
                                    rating: rating,
                                    hint: formatIntervalHint(
                                      computeNextReview(card!.progress, rating, now, _settings),
                                      settings: _settings,
                                    ),
                                    onTap: () => _rate(rating),
                                  ),
                                ),
                                if (rating != ReviewRating.easy) const SizedBox(width: 8),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
    );
  }
}

class _FlashcardSurface extends StatelessWidget {
  const _FlashcardSurface({
    required this.caption,
    required this.primaryText,
    required this.secondaryText,
    required this.accentColor,
    required this.onSpeak,
  });

  final String caption;
  final String primaryText;
  final String secondaryText;
  final Color accentColor;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.lineStrong),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: CupertinoButton(
              padding: const EdgeInsets.all(6),
              onPressed: onSpeak,
              child: Icon(LucideIcons.volume2, size: 20, color: c.inkMuted),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  caption,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.0, color: c.inkFaint),
                ),
                const SizedBox(height: 16),
                Text(
                  primaryText,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: c.ink),
                ),
                if (secondaryText.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    secondaryText,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: c.inkMuted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.rating,
    required this.hint,
    required this.onTap,
  });

  final ReviewRating rating;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bc;
    final Color tint;
    switch (rating) {
      case ReviewRating.again:
        tint = c.danger;
      case ReviewRating.hard:
        tint = c.warn;
      case ReviewRating.good:
        tint = c.accent;
      case ReviewRating.easy:
        tint = c.success;
    }

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 10),
        side: BorderSide(color: tint.withValues(alpha: 0.45)),
        backgroundColor: c.surface,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(rating.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: tint)),
          const SizedBox(height: 2),
          Text(hint, style: TextStyle(fontSize: 10, color: c.inkMuted)),
        ],
      ),
    );
  }
}
