import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/local/app_database.dart';
import '../../domain/languages.dart';
import '../../domain/srs.dart';
import '../../state/app_controller.dart';
import '../../theme/brdysch_theme.dart';
import 'apple_ui.dart';

Future<void> showDeckSettingsSheet({
  required BuildContext context,
  required AppController controller,
  required DeckView deck,
}) async {
  var language = deck.language;
  var settings = deck.srsSettings;

  final againCtrl = TextEditingController(text: '${settings.againMinutes}');
  final hardCtrl = TextEditingController(text: '${settings.hardFirstHours}');
  final good1Ctrl = TextEditingController(text: '${settings.goodFirstDays}');
  final good2Ctrl = TextEditingController(text: '${settings.goodSecondDays}');
  final easyCtrl = TextEditingController(text: '${settings.easyFirstDays}');
  var streakLimit = settings.easyStreakLimit;
  var endlessMode = settings.endlessMode;
  var shuffle = settings.shuffle;
  var intervalsExpanded = false;

  int parseBounded(TextEditingController ctrl, int min, int max, int fallback) {
    final v = int.tryParse(ctrl.text.trim());
    if (v == null) return fallback;
    return v.clamp(min, max);
  }

  final saved = await showCupertinoModalPopup<({String language, DeckSrsSettings settings})>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        final c = ctx.bc;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: Material(
            color: Colors.transparent,
            child: Container(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.86),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: c.lineStrong,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        children: [
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: Text('Cancel', style: TextStyle(fontSize: 15, color: c.inkMuted)),
                          ),
                          Expanded(
                            child: Text(
                              'Deck settings',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.ink),
                            ),
                          ),
                          CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            onPressed: () {
                              final next = DeckSrsSettings(
                                againMinutes: parseBounded(againCtrl, 1, 1440, settings.againMinutes),
                                hardFirstHours: parseBounded(hardCtrl, 1, 168, settings.hardFirstHours),
                                goodFirstDays: parseBounded(good1Ctrl, 1, 30, settings.goodFirstDays),
                                goodSecondDays: parseBounded(good2Ctrl, 1, 90, settings.goodSecondDays),
                                easyFirstDays: parseBounded(easyCtrl, 1, 90, settings.easyFirstDays),
                                easyStreakLimit: streakLimit,
                                endlessMode: endlessMode,
                                shuffle: shuffle,
                              );
                              Navigator.of(ctx).pop((language: language, settings: next));
                            },
                            child: Text(
                              'Save',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.accent),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: c.line),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppleSelectRow(
                              label: 'Pronunciation language',
                              valueText: findDeckLanguage(language).name,
                              onTap: () async {
                                final picked = await showAppleLanguagePicker(ctx, language);
                                if (picked != null) setSheetState(() => language = picked);
                              },
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: c.surfaceSunken,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: c.line),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Endless mode',
                                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Repeat cards rated Again until passed',
                                              style: TextStyle(fontSize: 11, color: c.inkMuted),
                                            ),
                                          ],
                                        ),
                                      ),
                                      CupertinoSwitch(
                                        value: endlessMode,
                                        activeTrackColor: c.accent,
                                        onChanged: (on) => setSheetState(() => endlessMode = on),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Divider(height: 1, color: c.line),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Shuffle cards',
                                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Randomize card order at the start of practice',
                                              style: TextStyle(fontSize: 11, color: c.inkMuted),
                                            ),
                                          ],
                                        ),
                                      ),
                                      CupertinoSwitch(
                                        value: shuffle,
                                        activeTrackColor: c.accent,
                                        onChanged: (on) => setSheetState(() => shuffle = on),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: c.surfaceSunken,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: c.line),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Auto-mark as Learned',
                                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Hide card after N consecutive Easy ratings',
                                              style: TextStyle(fontSize: 11, color: c.inkMuted),
                                            ),
                                          ],
                                        ),
                                      ),
                                      CupertinoSwitch(
                                        value: streakLimit > 0,
                                        activeTrackColor: c.accent,
                                        onChanged: (on) {
                                          setSheetState(() {
                                            streakLimit = on ? 3 : 0;
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                  if (streakLimit > 0) ...[
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Text(
                                          'Consecutive Easy count',
                                          style: TextStyle(fontSize: 13, color: c.inkSoft),
                                        ),
                                        const Spacer(),
                                        CupertinoButton(
                                          padding: const EdgeInsets.all(6),
                                          minimumSize: Size.zero,
                                          onPressed: streakLimit > 1
                                              ? () => setSheetState(() => streakLimit -= 1)
                                              : null,
                                          child: Container(
                                            width: 28,
                                            height: 28,
                                            decoration: BoxDecoration(
                                              color: c.surface,
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: c.line),
                                            ),
                                            child: Icon(LucideIcons.minus, size: 14, color: c.inkSoft),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 10),
                                          child: Text(
                                            '$streakLimit',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: c.ink,
                                            ),
                                          ),
                                        ),
                                        CupertinoButton(
                                          padding: const EdgeInsets.all(6),
                                          minimumSize: Size.zero,
                                          onPressed: streakLimit < 20
                                              ? () => setSheetState(() => streakLimit += 1)
                                              : null,
                                          child: Container(
                                            width: 28,
                                            height: 28,
                                            decoration: BoxDecoration(
                                              color: c.surface,
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: c.line),
                                            ),
                                            child: Icon(LucideIcons.plus, size: 14, color: c.inkSoft),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              decoration: BoxDecoration(
                                color: c.surfaceSunken,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: c.line),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  CupertinoButton(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                    minimumSize: Size.zero,
                                    onPressed: () => setSheetState(() => intervalsExpanded = !intervalsExpanded),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Review intervals',
                                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.ink),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Again, Hard, Good and Easy step delays',
                                                style: TextStyle(fontSize: 11, color: c.inkMuted),
                                              ),
                                            ],
                                          ),
                                        ),
                                        AnimatedRotation(
                                          turns: intervalsExpanded ? 0.5 : 0.0,
                                          duration: const Duration(milliseconds: 180),
                                          child: Icon(LucideIcons.chevronDown, size: 16, color: c.inkMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  AnimatedSize(
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeOut,
                                    child: !intervalsExpanded
                                        ? const SizedBox.shrink()
                                        : Padding(
                                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.stretch,
                                              children: [
                                                Divider(height: 1, color: c.line),
                                                const SizedBox(height: 10),
                                                Row(
                                                  children: [
                                                    const Spacer(),
                                                    CupertinoButton(
                                                      padding: EdgeInsets.zero,
                                                      minimumSize: Size.zero,
                                                      onPressed: () {
                                                        setSheetState(() {
                                                          againCtrl.text = '${DeckSrsSettings.defaults.againMinutes}';
                                                          hardCtrl.text = '${DeckSrsSettings.defaults.hardFirstHours}';
                                                          good1Ctrl.text = '${DeckSrsSettings.defaults.goodFirstDays}';
                                                          good2Ctrl.text = '${DeckSrsSettings.defaults.goodSecondDays}';
                                                          easyCtrl.text = '${DeckSrsSettings.defaults.easyFirstDays}';
                                                          streakLimit = DeckSrsSettings.defaults.easyStreakLimit;
                                                          endlessMode = DeckSrsSettings.defaults.endlessMode;
                                                          shuffle = DeckSrsSettings.defaults.shuffle;
                                                        });
                                                      },
                                                      child: Text('Reset defaults', style: TextStyle(fontSize: 12, color: c.accent)),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: AppleField(
                                                        controller: againCtrl,
                                                        label: 'Again (min)',
                                                        keyboardType: TextInputType.number,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: AppleField(
                                                        controller: hardCtrl,
                                                        label: 'Hard 1st (hours)',
                                                        keyboardType: TextInputType.number,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: AppleField(
                                                        controller: good1Ctrl,
                                                        label: 'Good 1st (days)',
                                                        keyboardType: TextInputType.number,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: AppleField(
                                                        controller: good2Ctrl,
                                                        label: 'Good 2nd (days)',
                                                        keyboardType: TextInputType.number,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                AppleField(
                                                  controller: easyCtrl,
                                                  label: 'Easy 1st (days)',
                                                  keyboardType: TextInputType.number,
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  if (saved != null) {
    if (saved.language != deck.language) {
      await controller.setDeckLanguage(deck, saved.language);
    }
    await controller.setDeckSrsSettings(deck, saved.settings);
  }
}
