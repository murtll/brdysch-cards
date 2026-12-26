import 'package:brdysch_cards/domain/srs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('computeNextReview progresses intervals and resets on Again', () {
    const now = 1700000000000;
    final r1 = computeNextReview(null, ReviewRating.good, now);
    expect(r1.reps, 1);
    expect(r1.intervalDays, 1);
    expect(r1.state, 'review');

    final r2 = computeNextReview(r1, ReviewRating.good, now + 86400000);
    expect(r2.reps, 2);
    expect(r2.intervalDays, 6);

    final r3 = computeNextReview(r2, ReviewRating.good, now + 7 * 86400000);
    expect(r3.reps, 3);
    expect(r3.intervalDays, greaterThan(6));

    final lapse = computeNextReview(r3, ReviewRating.again, now + 20 * 86400000);
    expect(lapse.reps, 0);
    expect(lapse.lapses, 1);
    expect(lapse.state, 'relearning');
    expect(lapse.intervalDays, 0);
  });

  test("marks card as learned after N consecutive Easy ratings and supports custom intervals", () {
    const now = 1700000000000;
    const settings = DeckSrsSettings(
      againMinutes: 5,
      hardFirstHours: 6,
      goodFirstDays: 2,
      goodSecondDays: 10,
      easyFirstDays: 7,
      easyStreakLimit: 3,
    );

    var s = computeNextReview(null, ReviewRating.easy, now, settings);
    expect(s.intervalDays, 7);
    expect(s.easyStreak, 1);
    expect(s.learned, false);

    s = computeNextReview(s, ReviewRating.easy, now + 86400000, settings);
    expect(s.easyStreak, 2);
    expect(s.learned, false);

    // Good resets streak
    s = computeNextReview(s, ReviewRating.good, now + 2 * 86400000, settings);
    expect(s.easyStreak, 0);
    expect(s.learned, false);

    // 3 consecutive Easy -> learned
    s = computeNextReview(s, ReviewRating.easy, now + 3 * 86400000, settings);
    s = computeNextReview(s, ReviewRating.easy, now + 4 * 86400000, settings);
    s = computeNextReview(s, ReviewRating.easy, now + 5 * 86400000, settings);
    expect(s.easyStreak, 3);
    expect(s.learned, true);
  });

  test("early review in Practice all does not multiply interval exponentially", () {
    const now = 1700000000000;
    var s = computeNextReview(null, ReviewRating.good, now);
    expect(s.intervalDays, 1);

    // Reviewing again 5 minutes later (early, before dueAt) keeps interval at 1d instead of jumping to 6d/15d/38d
    s = computeNextReview(s, ReviewRating.good, now + 300000);
    expect(s.intervalDays, 1);
    s = computeNextReview(s, ReviewRating.good, now + 600000);
    expect(s.intervalDays, 1);
  });

  test("formatDueStatus formats New, Due now, minutes, hours, days, and months", () {
    const now = 1700000000000;
    expect(formatDueStatus(null, now), "New");
    expect(
      formatDueStatus(SrsState(state: "review", dueAt: now - 1000, intervalDays: 1, easeFactor: 2.5, reps: 1, lapses: 0), now),
      "Due now",
    );
    expect(
      formatDueStatus(SrsState(state: "learning", dueAt: now + 10 * 60 * 1000, intervalDays: 0, easeFactor: 2.5, reps: 0, lapses: 1), now),
      "Due in 10m",
    );
    expect(
      formatDueStatus(SrsState(state: "learning", dueAt: now + 5 * 3600 * 1000, intervalDays: 0.5, easeFactor: 2.35, reps: 1, lapses: 0), now),
      "Due in 5h",
    );
    expect(
      formatDueStatus(SrsState(state: "review", dueAt: now + 4 * 86400 * 1000, intervalDays: 4, easeFactor: 2.65, reps: 1, lapses: 0), now),
      "Due in 4d",
    );
  });
}


