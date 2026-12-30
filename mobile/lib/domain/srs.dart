import 'dart:convert';
import 'dart:math' as math;

enum ReviewRating {
  again(1, 'Again'),
  hard(2, 'Hard'),
  good(3, 'Good'),
  easy(4, 'Easy');

  const ReviewRating(this.value, this.label);
  final int value;
  final String label;
}

class DeckSrsSettings {
  const DeckSrsSettings({
    this.againMinutes = 10,
    this.hardFirstHours = 12,
    this.goodFirstDays = 1,
    this.goodSecondDays = 6,
    this.easyFirstDays = 4,
    this.easyStreakLimit = 3,
    this.endlessMode = true,
    this.shuffle = false,
  });

  final int againMinutes;
  final int hardFirstHours;
  final int goodFirstDays;
  final int goodSecondDays;
  final int easyFirstDays;
  /// 0 = disabled; >0 marks card as learned after N consecutive Easy ratings.
  final int easyStreakLimit;
  final bool endlessMode;
  final bool shuffle;

  static const defaults = DeckSrsSettings();

  DeckSrsSettings copyWith({
    int? againMinutes,
    int? hardFirstHours,
    int? goodFirstDays,
    int? goodSecondDays,
    int? easyFirstDays,
    int? easyStreakLimit,
    bool? endlessMode,
    bool? shuffle,
  }) {
    return DeckSrsSettings(
      againMinutes: againMinutes ?? this.againMinutes,
      hardFirstHours: hardFirstHours ?? this.hardFirstHours,
      goodFirstDays: goodFirstDays ?? this.goodFirstDays,
      goodSecondDays: goodSecondDays ?? this.goodSecondDays,
      easyFirstDays: easyFirstDays ?? this.easyFirstDays,
      easyStreakLimit: easyStreakLimit ?? this.easyStreakLimit,
      endlessMode: endlessMode ?? this.endlessMode,
      shuffle: shuffle ?? this.shuffle,
    );
  }

  Map<String, dynamic> toJson() => {
        'againMinutes': againMinutes,
        'hardFirstHours': hardFirstHours,
        'goodFirstDays': goodFirstDays,
        'goodSecondDays': goodSecondDays,
        'easyFirstDays': easyFirstDays,
        'easyStreakLimit': easyStreakLimit,
        'endlessMode': endlessMode,
        'shuffle': shuffle,
      };

  String encode() => jsonEncode(toJson());

  factory DeckSrsSettings.fromJson(Map<String, dynamic>? json) {
    if (json == null) return defaults;
    int clampInt(dynamic v, int min, int max, int fb) {
      if (v is! num || !v.isFinite) return fb;
      return v.round().clamp(min, max);
    }

    return DeckSrsSettings(
      againMinutes: clampInt(json['againMinutes'], 1, 1440, defaults.againMinutes),
      hardFirstHours: clampInt(json['hardFirstHours'], 1, 168, defaults.hardFirstHours),
      goodFirstDays: clampInt(json['goodFirstDays'], 1, 30, defaults.goodFirstDays),
      goodSecondDays: clampInt(json['goodSecondDays'], 1, 90, defaults.goodSecondDays),
      easyFirstDays: clampInt(json['easyFirstDays'], 1, 90, defaults.easyFirstDays),
      easyStreakLimit: clampInt(json['easyStreakLimit'], 0, 20, defaults.easyStreakLimit),
      endlessMode: json['endlessMode'] is bool ? json['endlessMode'] as bool : defaults.endlessMode,
      shuffle: json['shuffle'] is bool ? json['shuffle'] as bool : defaults.shuffle,
    );
  }

  factory DeckSrsSettings.decode(String raw) {
    if (raw.trim().isEmpty || raw.trim() == '{}') return defaults;
    try {
      return DeckSrsSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return defaults;
    }
  }
}

class SrsState {
  const SrsState({
    required this.state,
    required this.dueAt,
    required this.intervalDays,
    required this.easeFactor,
    required this.reps,
    required this.lapses,
    this.easyStreak = 0,
    this.learned = false,
    this.lastReviewedAt,
  });

  final String state; // 'new' | 'learning' | 'review' | 'relearning'
  final int dueAt;
  final double intervalDays;
  final double easeFactor;
  final int reps;
  final int lapses;
  final int easyStreak;
  final bool learned;
  final int? lastReviewedAt;

  factory SrsState.initial(int nowMs) => SrsState(
        state: 'new',
        dueAt: nowMs,
        intervalDays: 0,
        easeFactor: 2.5,
        reps: 0,
        lapses: 0,
        easyStreak: 0,
        learned: false,
      );
}

const int _minuteMs = 60 * 1000;
const int _hourMs = 60 * _minuteMs;
const int _dayMs = 24 * _hourMs;

/// Deterministic SM-2 variant matching `shared/srs.ts` on the server.
SrsState computeNextReview(
  SrsState? prev,
  ReviewRating rating,
  int nowMs, [
  DeckSrsSettings settings = DeckSrsSettings.defaults,
]) {
  final base = prev ?? SrsState.initial(nowMs);
  var intervalDays = base.intervalDays;
  var easeFactor = base.easeFactor;
  var reps = base.reps;
  var lapses = base.lapses;
  var easyStreak = base.easyStreak;
  var learned = base.learned;
  String state;
  int dueAt;
  final isEarlyReview = prev != null && prev.reps > 0 && prev.dueAt > nowMs;

  switch (rating) {
    case ReviewRating.again:
      lapses += 1;
      state = reps > 0 ? 'relearning' : 'learning';
      reps = 0;
      intervalDays = 0;
      easyStreak = 0;
      learned = false;
      easeFactor = double.parse((easeFactor - 0.2).clamp(1.3, 3.5).toStringAsFixed(2));
      dueAt = nowMs + settings.againMinutes * _minuteMs;
    case ReviewRating.hard:
      if (reps == 0) {
        intervalDays = double.parse((settings.hardFirstHours / 24).toStringAsFixed(4));
        state = 'learning';
        dueAt = nowMs + settings.hardFirstHours * _hourMs;
      } else if (isEarlyReview) {
        state = base.state == 'new' ? 'review' : base.state;
        dueAt = base.dueAt;
      } else {
        intervalDays = (intervalDays * 1.2).clamp(1.0, 36500.0);
        intervalDays = (intervalDays * 10).round() / 10;
        state = 'review';
        dueAt = nowMs + (intervalDays * _dayMs).round();
      }
      reps += 1;
      easyStreak = 0;
      learned = false;
      easeFactor = double.parse((easeFactor - 0.15).clamp(1.3, 3.5).toStringAsFixed(2));
    case ReviewRating.good:
      if (reps == 0) {
        intervalDays = settings.goodFirstDays.toDouble();
        dueAt = nowMs + (intervalDays * _dayMs).round();
      } else if (isEarlyReview) {
        dueAt = base.dueAt;
      } else if (reps == 1) {
        intervalDays = settings.goodSecondDays.toDouble();
        dueAt = nowMs + (intervalDays * _dayMs).round();
      } else {
        intervalDays = ((intervalDays * easeFactor) * 10).round() / 10;
        if (intervalDays < 1) intervalDays = 1;
        dueAt = nowMs + (intervalDays * _dayMs).round();
      }
      reps += 1;
      easyStreak = 0;
      learned = false;
      state = 'review';
    case ReviewRating.easy:
      if (reps == 0) {
        intervalDays = settings.easyFirstDays.toDouble();
        dueAt = nowMs + (intervalDays * _dayMs).round();
      } else if (isEarlyReview) {
        if (intervalDays < settings.easyFirstDays) {
          intervalDays = settings.easyFirstDays.toDouble();
        }
        dueAt = math.max(base.dueAt, nowMs + (intervalDays * _dayMs).round());
      } else {
        intervalDays = ((intervalDays * easeFactor * 1.3) * 10).round() / 10;
        if (intervalDays < settings.easyFirstDays) {
          intervalDays = settings.easyFirstDays.toDouble();
        }
        dueAt = nowMs + (intervalDays * _dayMs).round();
      }
      reps += 1;
      easyStreak += 1;
      if (settings.easyStreakLimit > 0 && easyStreak >= settings.easyStreakLimit) {
        learned = true;
      }
      easeFactor = double.parse((easeFactor + 0.15).clamp(1.3, 3.5).toStringAsFixed(2));
      state = 'review';
  }

  return SrsState(
    state: state,
    dueAt: dueAt,
    intervalDays: intervalDays,
    easeFactor: easeFactor,
    reps: reps,
    lapses: lapses,
    easyStreak: easyStreak,
    learned: learned,
    lastReviewedAt: nowMs,
  );
}

String formatIntervalHint(SrsState next, {DeckSrsSettings? settings}) {
  if (next.learned) return 'Learned';
  if (next.intervalDays <= 0) {
    final mins = settings?.againMinutes ?? 10;
    if (mins >= 60) return '${(mins / 60).round()}h';
    return '${mins}m';
  }
  if (next.intervalDays < 1) return '${(next.intervalDays * 24).round()}h';
  if (next.intervalDays < 30) return '${next.intervalDays.round()}d';
  final months = (next.intervalDays / 30).round();
  return '${months}mo';
}

String formatDueStatus(SrsState? progress, int nowMs) {
  if (progress == null) return 'New';
  if (progress.learned) return 'Learned';
  final diffMs = progress.dueAt - nowMs;
  if (diffMs <= 0) return 'Due now';
  if (diffMs < _hourMs) {
    final mins = math.max(1, (diffMs / _minuteMs).ceil());
    return 'Due in ${mins}m';
  }
  if (diffMs < _dayMs) {
    final hours = math.max(1, (diffMs / _hourMs).ceil());
    return 'Due in ${hours}h';
  }
  final days = (diffMs / _dayMs).ceil();
  if (days < 30) return 'Due in ${days}d';
  final months = math.max(1, (days / 30).round());
  return 'Due in ${months}mo';
}
