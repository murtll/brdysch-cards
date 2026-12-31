# Brdysch Cards (`brdysch-cards`)

Flashcards service and mobile app integrated with the Brdysch ecosystem (`brdysch-id` and `brdysch` boards).

## Structure

- `shared/` — shared TypeScript types and deterministic SM-2 spaced repetition algorithm (`srs.ts`)
- `server/` — Fastify 5 + Kysely + PostgreSQL backend (personal decks, board-linked decks, recipient sync, SRS sync)
- `mobile/` — Flutter mobile client (iOS & Android) with offline-first Drift SQLite DB, local CSV import, SM-2 study mode, TTS pronunciation, and Brdysch ID login (email/password + Google Sign-In)

## Backend commands

```bash
pnpm install
pnpm run typecheck
pnpm test
pnpm run db:migrate
pnpm run dev
```

## Flutter mobile app (`mobile/`)

```bash
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

## UI & Design Principles

- **Intuitive UI over explanatory copy:** Our top priority is building a self-explanatory, intuitive interface without adding captions, helper descriptions, or instructional labels around controls (if an interaction or role needs a text caption to be understood, simplify the UI instead of explaining it).
