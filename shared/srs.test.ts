import { describe, expect, it } from "vitest";
import { computeNextReview } from "./srs";

describe("computeNextReview", () => {
  const now = 1_700_000_000_000;

  it("progresses intervals on Good ratings and resets on Again", () => {
    const r1 = computeNextReview(null, 3, now);
    expect(r1.reps).toBe(1);
    expect(r1.intervalDays).toBe(1);
    expect(r1.state).toBe("review");

    const r2 = computeNextReview(r1, 3, now + 86_400_000);
    expect(r2.reps).toBe(2);
    expect(r2.intervalDays).toBe(6);

    const r3 = computeNextReview(r2, 3, now + 7 * 86_400_000);
    expect(r3.reps).toBe(3);
    expect(r3.intervalDays).toBeGreaterThan(6);

    const lapse = computeNextReview(r3, 1, now + 20 * 86_400_000);
    expect(lapse.reps).toBe(0);
    expect(lapse.lapses).toBe(1);
    expect(lapse.state).toBe("relearning");
    expect(lapse.intervalDays).toBe(0);
  });

  it("supports custom intervals and marks learned after N consecutive Easy ratings", () => {
    const custom = {
      againMinutes: 5,
      hardFirstHours: 6,
      goodFirstDays: 2,
      goodSecondDays: 10,
      easyFirstDays: 7,
      easyStreakLimit: 3,
    };
    let s = computeNextReview(null, 4, now, custom);
    expect(s.intervalDays).toBe(7);
    expect(s.easyStreak).toBe(1);
    expect(s.learned).toBe(false);

    s = computeNextReview(s, 4, now + 86_400_000, custom);
    expect(s.easyStreak).toBe(2);
    expect(s.learned).toBe(false);

    // Good resets streak
    s = computeNextReview(s, 3, now + 2 * 86_400_000, custom);
    expect(s.easyStreak).toBe(0);
    expect(s.learned).toBe(false);

    // 3 consecutive Easy ratings -> learned
    s = computeNextReview(s, 4, now + 3 * 86_400_000, custom);
    s = computeNextReview(s, 4, now + 4 * 86_400_000, custom);
    s = computeNextReview(s, 4, now + 5 * 86_400_000, custom);
    expect(s.easyStreak).toBe(3);
    expect(s.learned).toBe(true);
  });
});
