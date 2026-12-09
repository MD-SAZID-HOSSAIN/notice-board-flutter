# Requirements checklist

Source: `docs/brief.pdf` (Notice 101). Rules and decisions that settle conflicts: `CLAUDE.md`, `docs/decisions.md`.

How to read it:
- **Must** = in the brief's "Must have" list.
- **Req** = required by another brief section (States, UI/UX, Data, Stack, Deliverables, Mock API).
- **Bonus** = in the brief's "Bonus" list. Not built unless the user asks.
- **P1–P6** = the phase that delivers it: 1 foundation, 2 data, 3 screen and states, 4 saving and rollback, 5 category chips, 6 audit and submission (see `CLAUDE.md`).
- `D-xx` = entry in `docs/decisions.md`.
- A ticked box means implemented **and** verified, not just written.

## 1. Goal and design

- [ ] **G1** (Req, P3) Single-screen notice board.
- [ ] **G2** (Req, P3) Students see notices; unread ones stand out.
- [ ] **G3** (Req, P3/P4) Tapping a notice opens it in place (P3) and marks it read straight away (P4).
- [ ] **G4** (Req, P4) A failed save rolls back kindly.
- [ ] **DD1** (Req, P1/P3) Mood: calm, clear, scannable. Unread obvious at a glance; read items fade back.
- [x] **DD2** (Req, P1) Suggested palette `#0891B2 #E6F6FA #0F2530 #E5484D` (see D-09 for contrast). Done in phase 1: `#E6F6FA` and `#0F2530` are used as given, darker shades of the teal and red carry text (D-09).

## 2. Screens and wireframes (6 frames)

The brief lists three screens; the wireframe sheets show six frames.

- [x] **S1** (Req, P3) Notices screen. Phase 3: built and widget-tested; seen on the Galaxy M12.
- [x] **S2** (Req, P3) Notice opened (in place). Phase 3: built and tested (one card open at a time, closes on a second tap or a filter change).
- [ ] **S3** (Req, P4) Save failed (rollback). Phase 4: built and tested; still needs your manual check on the phone (Fail the next save, rollback, Retry).
- [x] **W1** (Req, P3) Header: title "Notices" and a "Mark all read" action (the action works from P4). Phase 3: title and the button are there; the button is disabled until phase 4 wires it, so this stays open. Phase 4: the button works, is off while a Mark all read runs and when nothing is unread; tested.
- [x] **W2** (Req, P3) Card: icon tile, bold title, subtitle "time · category", "New" label on unread cards. Done in phase 3 (`NoticeCard`); tested incl. Bangla.
- [x] **W3** (Req, P3) Read cards: faded, no "New" label (see D-10). Done in phase 3: quieter surface, lighter weight, dimmed icon tile, no "New"; tested.
- [x] **W4** (Req, P3) Opened frame: the card expands in place (D-22). Done in phase 3; tested.
- [x] **W5** (Req, P4) Save-failed frame: item back to unread, dark snackbar "Couldn't mark as read" with a Retry action. Done in phase 4; the wording is "Couldn't mark as read", and "Couldn't mark notices as read" for several or a failed Mark all read (user approved, D-55).
- [x] **W6** (Req, P3) Loading frame: five skeleton rows, header only. Done in phase 3: five still skeleton rows under the header; tested. (Rows are still on purpose, so widget tests can settle.)
- [x] **W7** (Req, P3) Empty frame: icon, "No notices yet", "New notices from your school show up here". Done in phase 3; tested, also pull to refresh from it.
- [x] **W8** (Req, P3) Error frame: warning icon, "Couldn't load notices", "Check your connection and try again.", filled Retry button. Done in phase 3; tested for offline, server and unknown errors (friendly text, never raw).
- [x] **W9** (Req, P1/P3) All wireframe copy exists in English and Bangla (Bangla drafts reviewed and approved 2026-12-09, D-25, D-50; tested that both files match).
- [x] **W10** (Bonus, P5) Exams and Classes chips in the filter row (D-24). Done in phase 5: single-select row All, Unread, Exams, Classes; tested (479 tests in all).

## 3. States (every list or fetch screen)

- [ ] **ST1** (Req, P3) Loading: skeleton placeholders. Mock call enabled with the 5 s delay. Verified: skeleton visible for the full 5 s. Phase 3: built and widget-tested. Still needs your manual check on the phone: skeleton visible for the full 5 s.
- [ ] **ST2** (Req, P3) Empty: empty-state UI. Triggered by commenting out the mock response line (D-04). Verified. Phase 3: built and widget-tested. Still needs your manual check: open the debug panel (bug icon), switch on "Empty the next load", pull to refresh. Or comment out the marked line in the mock.
- [ ] **ST3** (Req, P3) Error: message with Retry. Triggered by going offline on the Android device (airplane mode or Wi-Fi off, D-02). Verified: error appears and Retry works after reconnecting. Phase 3: built and widget-tested (error view and refresh snackbar). Still needs your manual check with airplane mode on the phone.
- [ ] **ST4** (Req, P6) All three states visually verified again in the final audit.

## 4. UI/UX

- [x] **UX1** (Req, P3) Unread is obvious without colour alone. Phase 3: "New" text label, bolder title, heavier border; tested.
- [x] **UX2** (Req, P3/P4) Tap expands the card to show the full text (P3) and marks it read instantly, with the unread badge counting down at once (P4). Done in phase 4: the badge counts down in the same frame; tested before the save ends.
- [x] **UX3** (Req, P4) Failed save: item becomes unread again, snackbar offers Retry, no raw error. Done in phase 4: back to unread, one snackbar with Retry, no raw error text; tested.
- [x] **UX4** (Req, P3) Pull to refresh and skeletons. Done in phase 3; tested.
- [x] **UX5** (Req, P3) Unread filter shows a friendly empty view: "You're all caught up". Done in phase 3 with a second line "You have no unread notices."; chips stay (D-22); tested.

## 5. Must have

- [x] **M1** (Must, P2) Fetch notices through a repository from a mock API (local JSON, 5 s delay) via a Dio mock adapter or a plain fake class. Done in phase 2: `NoticesRepositoryImpl` over Dio with `MockNoticesAdapter`; the screen uses it from phase 3.
- [x] **M2** (Must, P3) List with All / Unread filter chips and an unread count badge (on the Unread chip, D-07). Pull to refresh. Done in phase 3; tested.
- [x] **M3** (Must, P4) Optimistic mark-as-read on open, and Mark all read, both with rollback if the mock save fails. Done in phase 4: `ReadOverlay` (pure, tested) plus `NoticeReadController`; tested with a controller I can pause, on the screen, and against the real mock.
- [x] **M3b** (Must, P4) Protect against double taps. Done in phase 4: a second tap while a save runs or after it is confirmed sends nothing; a second Mark all read while one runs sends nothing; Retry pressed twice sends once; tested.
- [x] **M4** (Must, P3) Tapping a notice expands it in place with the full text. No separate detail screen. Done in phase 3; tested.
- [ ] **M5** (Must, P2/P4) Read state survives an app restart (local storage): store in P2, end-to-end check in P4. Phase 2: the store and restore are built and tested with `shared_preferences`; the on-device restart check is phase 4, so this stays open. Done in phase 4: tests restart the app on the same storage; the on-phone restart check still needs you (see the phase 4 report).

## 6. Mock API and data

- [x] **DA1** (Req, P2) Mock JSON with 12 notices in English and Bangla (category, time, read flag). Done: the 5 given notices plus the 7 you approved on 2026-12-09 (D-25); tested.
- [x] **DA2** (Req, P2) The 5 given records (n_001 to n_005) are unchanged, with the Bangla supplied by the user (D-18). Tested: English, category, time and flags against the brief; Bangla against the appendix in `decisions.md`.
- [x] **DA3** (Req, P2) Fields: `id`, `category`, `title_en`, `title_bn`, `body_en`, `body_bn`, `published_at` (`HH:mm:ss`), `is_read`. Tested: every record has exactly these keys.
- [ ] **DA4** (Req, P2/P3) No random errors. A small debug switch makes the next load or save fail once (D-03): switch in P2, panel in P3. Phase 2: `MockApiControls` (fail next load, fail next save, empty next load) is built and tested; the panel is phase 3. Phase 3: the debug panel exists (bug icon, debug builds only) and flips the three switches; tested. "Fail the next save" has no effect until phase 4 saves. Phase 4: "Fail the next save" now works through the panel for single and bulk saves and fires once; tested.
- [x] **MA1** (Req, P2) No real server; a small fake API.
- [x] **MA2** (Req, P2) Delay: load 5 s, save 500 ms, configurable (D-01). The brief says both 5 s and about 0.5 s. Tested through an injected delay, so nothing really waits.
- [x] **MA3** (Req, P2) `GET /notices` → 200 `{ server_time, notices: [...] }` (all notices).
- [x] **MA4** (Req, P2) `GET /notices?filter=unread` → 200 same shape, only `is_read: false` (D-05).
- [x] **MA5** (Req, P2) `POST /notices/{id}/read` → 200 `{ id, is_read: true }`.
- [x] **MA6** (Req, P2) `POST /notices/read-all` → 200 `{ updated: <count> }`.
- [x] **MA7** (Req, P2) Read flags kept in memory in the mock; after a successful read the next GET returns the new state.
- [x] **MA8** (Req, P2) Read flags also saved in local storage; they survive an app restart (D-11). Tested with `shared_preferences`' test double; written only after a successful save.
- [x] **MA9** (Req, P2) All data fictional. Mock data only, no API keys.

## 7. Stack and rules

- [x] **SR1** (Req, P1) Latest stable Flutter, Dart 3. Android only (D-26, D-28). Done in phase 1: Flutter 3.50.2, Dart 3.14.2, only an `android/` platform folder.
- [x] **SR2** (Req, P1) `flutter_riverpod` with `riverpod_annotation` codegen, `go_router`, `dio`, `freezed`. Done: Riverpod codegen and `go_router` in phase 1; `dio` and `freezed` in phase 2.
- [x] **SR3** (Req, P1/P2) Folders `features/<name>/{data,domain,presentation}`. Screens never import the data layer. Done: the only screen file imports nothing from `data`; only `main.dart` wires it.
- [ ] **SR4** (Req, P1/P3) Bangla and English with `easy_localization`. No hard-coded user text. Strings: English and Bangla approved by the user and in both files (D-50), with tests that they match. Stays open until the phase 3 screen uses them and a screen shows Bangla on the phone.
- [ ] **SR5** (Req, P1/P3) Colours and spacing from the theme. Light and dark mode. Phase 1: both themes and the spacing scale exist and are tested; open until the phase 3 screen uses them.
- [x] **SR6** (Req, P2) Mock data only. No real API keys. The fake server address is `https://mock.notice101.test` (a reserved name that cannot resolve).

## 8. Deliverables

- [x] **DL1** (Req, P6) Git repo with at least 3 meaningful commits. Done: the user committed and pushed three feature commits (project setup, data layer, notices screen) on top of the two earlier ones.
- [x] **DL2** (Req, every phase) `flutter analyze` clean, code formatted. Run again after the last change: analyze no issues, `dart format` changes nothing.
- [x] **DL3** (Req, P6) README: how to run, key decisions, what I cut, what I would do with more time. Done in `README.md`, with known limitations.
- [x] **DL4** (Req, P6) AI usage log in the README: all prompts, in a file, one by one. The brief says both "in the README" and "in a file" (D-23). Done: the README has an AI usage log section that links `PROMPTS.md`.
- [ ] **DL5** (Req, P6) Screenshots of every screen on the Android phone, a Galaxy M12 (D-26). The Android version goes in the README. Progress: six screenshots (list, opened, save failed, loading, empty, error) are in `docs/screenshots/` and in the README. Still open: the phone's Android version, and the extra screens (caught up, Bangla, dark).
- [ ] **DL6** (Req, P6) 30-second screen recording on that Android phone, from a debug build because the debug switch exists only there. Progress: `docs/notice-demo.mp4` is recorded on the Galaxy M12 and linked in the README, but it runs 17.5 s, not 30 s. Left open until the user decides whether that is enough.

## 9. Bonus

- [x] **B1** (Bonus, APPROVED, P5) Category filter chips: Exams and Classes only, after phases 1 to 4 pass testing (D-24). Done in phase 5 (D-60). Note: phases 1 to 4 had passed their tests, but the user's manual check of the three states was not yet reported when this started; the user asked for the chips directly.
- [ ] **B2** (Bonus, DROPPED) Swipe to mark read or unread with undo.
- [ ] **B3** (Bonus, DROPPED) Attachment chip when a notice has a link (no `link` field).

## 10. Added by project rules (not in the brief)

- [ ] **X1** (P1/P3) Text contrast at least 4.5:1 in light and dark. Phase 1: every theme text pair is tested (`test/app/theme/app_theme_contrast_test.dart`); open until the phase 3 screen is checked.
- [ ] **X2** (P3) Screen reader support (semantics) and large text (no overflow). Phase 3: labels, hints, heading, 48 dp targets and text at 2x and 3x are tested; a TalkBack check on the phone is still to do, so this stays open.
- [x] **X3** (P2) Newest first. Done in the repository, ties by larger id (D-06).
- [x] **X4** (P2) Mock adds past dates by a fixed rule; nothing later than `server_time` (D-06). Tested for every position at every hour of the day.
- [x] **X5** (P1) Riverpod automatic retry disabled (root scope and test containers). Done in phase 1: `noRetry` in `lib/app/provider_config.dart`, proven by `test/app/provider_config_test.dart` (a control test shows the default policy does retry).
- [x] **X6** (P2) Offline uses `connectivity_plus`; the mock throws a Dio connection error (D-02). The mock part and the mapping from `connectivity_plus` results are tested. The live call to the plugin has not run on a device yet (no Android SDK here), so check it in the phase 3 manual run.
- [x] **X7** (P1) Repository wired at app startup (provider in `domain`, overridden in `main.dart`). Done in phase 1 with an empty repository interface; its methods arrive in phase 2.
- [ ] **X8** (P1–P5) Tests: theme contrast (P1), domain, DTO, mock API, repository (P2), widget (P3), controller incl. race matrix (P4), category chips (P5). Phases 1 and 2 are done; the rest follow their phases. Phase 5 tests added: filter rules, chip row, badge on every chip, open cards, empty category, refresh, Bangla, large text, touch targets.
- [ ] **X9** (every phase) After each phase: `dart format`, `flutter analyze`, `flutter test`, with real results reported.
- [ ] **X10** (P2/P3) Debug switch and panel exist in debug builds only (D-03). Phase 2: `main.dart` builds the switch only when `kDebugMode`; the panel is phase 3.
- [x] **X11** (P4) One snackbar Retry covers all failed saves; a later failure never un-reads a notice that another successful save confirmed (D-12, D-13). Done in phase 4: one snackbar and one Retry; the 16-case overlap matrix and the screen tests prove a later failure never un-reads a notice that another save confirmed.
- [x] **X12** (P2) Persisted read flags are loaded into the mock's memory before the first GET (D-11). Tested: nothing is loaded until the first request, then once, before the answer.

## 11. Conflicts and gaps in the brief, and how they are settled

| Item | Resolution | Source |
|---|---|---|
| Delay is 5 s in States and Must have, about 0.5 s in Mock API | Load 5 s, save 500 ms, configurable | Rule, D-01 |
| "Turn off the internet" can't trigger errors from a mock | `connectivity_plus` check; mock throws a Dio connection error. Debug switch also kept | Rule, D-02, D-03 |
| Empty state triggered by "comment out the response" | One marked response line, plus the debug switch | D-04 |
| Wireframes show no unread count badge | Badge on the Unread chip | D-07 |
| Wireframe dates ("2 h ago", "Yesterday", "Mon") vs time-only `published_at` | Mock adds past dates by a fixed rule; `published_at` stays `HH:mm:ss` | Rule, D-06 |
| `server_time` absent from the sample JSON | Mock adds it to every response | D-06 |
| Wireframe titles differ from the JSON | The JSON governs; wireframes are illustrative | D-22 |
| Faded read cards vs legibility; `#0891B2` is about 3.7:1 on white | Contrast rule wins: text at least 4.5:1, so a darker teal for text and filled controls | Rule, D-09, D-10 |
| Retry colour in the wireframe is amber, outside the palette | Colour comes from the theme with readable contrast | D-09 |
| "Dark mode" with no dark palette | Dark scheme derived from the palette; contrast rule applies | D-09 |
| Only 5 of the "12 notices" are in the brief | 7 more drafted by me, reviewed by the user | D-25 |
| "Opened" wireframe shows grey bars outside the card | Body text expands inside the card | D-22 |
| Unread chip: server filter or client filter | Client-side; endpoint still implemented and tested | D-05 |
| Bangla and English, no switch in the wireframes | Language switch in the app bar | D-08 |
| `go_router` for one screen | One route, kept because it is in the stack | D-17 |
| AI log "in the README" vs "in a file" | `PROMPTS.md` linked from the README | D-23 |
| Wireframes show category chips, brief says bonus, rules say no bonus | User approved Exams and Classes chips, built in phase 5 after the core passes testing | D-24 |

## 12. Open items

- [x] **O1** Category chips: approved, Exams and Classes only, phase 5 (D-24).
- [x] **O2** Bangla: the user supplies n_001 to n_005 (D-18, appendix); I draft the 7 new notices and the UI strings for review (D-25).
- [x] **O3** Android only, on the user's Galaxy M12 over USB debugging (D-26). The Android version goes in the README in phase 6.
- [x] **O4** English for the 7 new notices: I draft them, the user reviews them (D-25).
