import type { CardProgressPublic, CardState, ReviewRating, SrsSettings } from "./types";

const MINUTE_MS = 60 * 1000;
const HOUR_MS = 60 * MINUTE_MS;
const DAY_MS = 24 * HOUR_MS;

export const DEFAULT_SRS_SETTINGS: SrsSettings = {
  againMinutes: 10,
  hardFirstHours: 12,
  goodFirstDays: 1,
  goodSecondDays: 6,
  easyFirstDays: 4,
  easyStreakLimit: 3,
  endlessMode: true,
  shuffle: false,
};

export function normalizeSrsSettings(raw: Partial<SrsSettings> | null | undefined): SrsSettings {
  const clampInt = (v: unknown, min: number, max: number, fallback: number): number => {
    if (typeof v !== "number" || !Number.isFinite(v)) return fallback;
    return Math.min(max, Math.max(min, Math.round(v)));
  };
  return {
    againMinutes: clampInt(raw?.againMinutes, 1, 1440, DEFAULT_SRS_SETTINGS.againMinutes),
    hardFirstHours: clampInt(raw?.hardFirstHours, 1, 168, DEFAULT_SRS_SETTINGS.hardFirstHours),
    goodFirstDays: clampInt(raw?.goodFirstDays, 1, 30, DEFAULT_SRS_SETTINGS.goodFirstDays),
    goodSecondDays: clampInt(raw?.goodSecondDays, 1, 90, DEFAULT_SRS_SETTINGS.goodSecondDays),
    easyFirstDays: clampInt(raw?.easyFirstDays, 1, 90, DEFAULT_SRS_SETTINGS.easyFirstDays),
    easyStreakLimit: clampInt(raw?.easyStreakLimit, 0, 20, DEFAULT_SRS_SETTINGS.easyStreakLimit),
    endlessMode: typeof raw?.endlessMode === "boolean" ? raw.endlessMode : DEFAULT_SRS_SETTINGS.endlessMode,
    shuffle: typeof raw?.shuffle === "boolean" ? raw.shuffle : DEFAULT_SRS_SETTINGS.shuffle,
  };
}

export interface SrsState {
  state: CardState;
  dueAt: number;
  intervalDays: number;
  easeFactor: number;
  reps: number;
  lapses: number;
  easyStreak: number;
  learned: boolean;
  lastReviewedAt: number | null;
}

export function initialSrsState(now: number): SrsState {
  return {
    state: "new",
    dueAt: now,
    intervalDays: 0,
    easeFactor: 2.5,
    reps: 0,
    lapses: 0,
    easyStreak: 0,
    learned: false,
    lastReviewedAt: null,
  };
}

/** Deterministic SM-2 variant shared with the Flutter offline engine. */
export function computeNextReview(
  prev: SrsState | CardProgressPublic | null,
  rating: ReviewRating,
  now: number,
  settingsInput?: Partial<SrsSettings> | null,
): SrsState {
  const settings = normalizeSrsSettings(settingsInput);
  const base = prev ?? initialSrsState(now);
  let { intervalDays, easeFactor, reps, lapses, easyStreak, learned } = base;
  let state: CardState;
  let dueAt: number;
  // Early review (e.g. via "Practice all" before dueAt): avoid multiplying interval exponentially.
  const isEarlyReview = prev !== null && prev.reps > 0 && prev.dueAt > now;

  if (rating === 1) {
    lapses += 1;
    state = reps > 0 ? "relearning" : "learning";
    reps = 0;
    intervalDays = 0;
    easyStreak = 0;
    learned = false;
    easeFactor = Math.max(1.3, Number((easeFactor - 0.2).toFixed(2)));
    dueAt = now + settings.againMinutes * MINUTE_MS;
  } else if (rating === 2) {
    if (reps === 0) {
      intervalDays = Number((settings.hardFirstHours / 24).toFixed(4));
      state = "learning";
      dueAt = now + settings.hardFirstHours * HOUR_MS;
    } else if (isEarlyReview) {
      state = base.state === "new" ? "review" : base.state;
      dueAt = base.dueAt;
    } else {
      intervalDays = Math.max(1, Math.round(intervalDays * 1.2 * 10) / 10);
      state = "review";
      dueAt = now + Math.round(intervalDays * DAY_MS);
    }
    reps += 1;
    easyStreak = 0;
    learned = false;
    easeFactor = Math.max(1.3, Number((easeFactor - 0.15).toFixed(2)));
  } else if (rating === 3) {
    if (reps === 0) {
      intervalDays = settings.goodFirstDays;
      dueAt = now + Math.round(intervalDays * DAY_MS);
    } else if (isEarlyReview) {
      dueAt = base.dueAt;
    } else if (reps === 1) {
      intervalDays = settings.goodSecondDays;
      dueAt = now + Math.round(intervalDays * DAY_MS);
    } else {
      intervalDays = Math.max(1, Math.round(intervalDays * easeFactor * 10) / 10);
      dueAt = now + Math.round(intervalDays * DAY_MS);
    }
    reps += 1;
    easyStreak = 0;
    learned = false;
    state = "review";
  } else {
    if (reps === 0) {
      intervalDays = settings.easyFirstDays;
      dueAt = now + Math.round(intervalDays * DAY_MS);
    } else if (isEarlyReview) {
      intervalDays = Math.max(intervalDays, settings.easyFirstDays);
      dueAt = Math.max(base.dueAt, now + Math.round(intervalDays * DAY_MS));
    } else {
      intervalDays = Math.max(
        settings.easyFirstDays,
        Math.round(intervalDays * easeFactor * 1.3 * 10) / 10,
      );
      dueAt = now + Math.round(intervalDays * DAY_MS);
    }
    reps += 1;
    easyStreak += 1;
    if (settings.easyStreakLimit > 0 && easyStreak >= settings.easyStreakLimit) {
      learned = true;
    }
    easeFactor = Math.min(3.5, Number((easeFactor + 0.15).toFixed(2)));
    state = "review";
  }

  return {
    state,
    dueAt,
    intervalDays,
    easeFactor,
    reps,
    lapses,
    easyStreak,
    learned,
    lastReviewedAt: now,
  };
}
