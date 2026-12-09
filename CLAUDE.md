# Notice 101: Flutter notice board

Assessment project. A single-screen notice board: students see notices, unread ones stand out, tapping a notice expands it in place and marks it read at once, and a failed save rolls back kindly with a Retry snackbar.

## Source of truth

- Brief: `docs/brief.pdf` (4 pages, includes the wireframes).
- Checklist of every brief requirement: `docs/requirements.md`.
- Decisions: `docs/decisions.md`. Read it and the checklist before starting any phase.
- Where these rules settle a conflict or gap in the brief, follow these rules.
- No bonus features unless the user asks. The one approved bonus is the Exams and Classes category chips, built in phase 5 only after phases 1 to 4 pass testing.
- `PROMPTS.md` is the AI usage log. A prompt hook used to write it, and that hook was removed (D-63), so it no longer grows. Never edit it by hand.

## Stack

- Latest stable Flutter, Dart 3.
- `flutter_riverpod` with `riverpod_annotation` codegen, `go_router`, `dio`, `freezed`, `easy_localization`.
- Disable Riverpod automatic retry: on the root scope and in every test container. A failed provider must stay failed so the error state shows.
- The Dart package name is `notice_board` (the folder name is not a valid package name).
- Platform: Android only, for testing and submission. Create the project with `--platforms android` and do not add iOS, web or desktop targets. Manual checks, screenshots and the recording are on Android.

## Architecture

- `lib/features/notices/{data,domain,presentation}`.
- Screens never import the data layer.
- Wire the repository at app startup: the provider is declared in `domain` and overridden in `main.dart` with the data implementation.

## UI

- Follow the wireframes and the palette (`#0891B2 #E6F6FA #0F2530 #E5484D`).
- English and Bangla through `easy_localization`. No hard-coded user text, including semantics labels and tooltips.
- Colours and spacing come from the theme. Light and dark mode.
- Unread must be clear without colour (text label and weight, not only tint).
- Read cards fade but stay readable.
- Text contrast is at least 4.5:1 in light and dark.
- Support screen readers (semantics) and large text (no overflow or clipping).

## Data

- Local JSON asset with 12 notices. The 5 given ones stay unchanged, with `published_at` as `HH:mm:ss`.
- The mock adds past dates by a fixed rule. Nothing is later than `server_time`.
- Newest first.
- Mock data only. No API keys.
- The user supplies the Bangla for the 5 given notices; it is stored verbatim in `docs/decisions.md` (appendix). Never retype Bangla from the PDF text extraction (it comes out blank).
- I draft the English for the 7 new notices and all Bangla for them and for the UI strings. The user reviews each draft before it is used. Nothing goes into the asset or the translation files until approved.

## Delays and offline

- Load takes 5 s and save takes 500 ms. Both are configurable.
- Offline: use `connectivity_plus`. The mock throws a Dio connection error.

## Quality

- After each phase, run `dart format .`, `flutter analyze` and `flutter test`.
- Report the real results: paste the actual outcome and say plainly if a command failed or could not run.
- Record decisions in `docs/decisions.md`.
- Generated files (`*.g.dart`, `*.freezed.dart`) are committed so `flutter analyze` works without a build step.
- Codegen: `dart run build_runner build --delete-conflicting-outputs`.

## Control

- Do not commit, and do not start the next phase, until the user approves.
- Phases:
  1. Foundation: scaffold, dependencies, Riverpod config (retry off), theme (light/dark, spacing, contrast, with a contrast test), localisation shell with drafted UI strings, router, repository wiring at startup.
  2. Data: domain, DTOs, 12-notice asset, mock API (delays, offline, debug switch, marked empty line, dates, persistence), repository, with tests.
  3. Screen and states: list, cards that expand in place (no saving yet), All/Unread chips with the badge on Unread, pull to refresh, loading/empty/error with Retry, "You're all caught up", language switch, debug panel, accessibility, with widget tests.
  4. Saving and rollback: optimistic mark-as-read on open, Mark all read, rollback, double-tap guard, races, one snackbar Retry, read state across restart, with tests.
  5. Category chips: Exams and Classes only. Starts only when phases 1 to 4 pass: analyze clean, format clean, all tests green, and the user has approved the manual check of the three states.
  6. Audit and submission: audit against `docs/requirements.md`, full analyze/format/tests, README, link to the `PROMPTS.md` AI log, screenshots, 30-second recording, at least 3 meaningful commits (after approval).
