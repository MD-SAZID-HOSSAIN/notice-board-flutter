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
- [ ] **DD2** (Req, P1) Suggested palette `#0891B2 #E6F6FA #0F2530 #E5484D` (see D-09 for contrast).

## 2. Screens and wireframes (6 frames)

The brief lists three screens; the wireframe sheets show six frames.

- [ ] **S1** (Req, P3) Notices screen.
- [ ] **S2** (Req, P3) Notice opened (in place).
- [ ] **S3** (Req, P4) Save failed (rollback).
- [ ] **W1** (Req, P3) Header: title "Notices" and a "Mark all read" action (the action works from P4).
- [ ] **W2** (Req, P3) Card: icon tile, bold title, subtitle "time · category", "New" label on unread cards.
- [ ] **W3** (Req, P3) Read cards: faded, no "New" label (see D-10).
- [ ] **W4** (Req, P3) Opened frame: the card expands in place (D-22).
- [ ] **W5** (Req, P4) Save-failed frame: item back to unread, dark snackbar "Couldn't mark as read" with a Retry action.
- [ ] **W6** (Req, P3) Loading frame: five skeleton rows, header only.
- [ ] **W7** (Req, P3) Empty frame: icon, "No notices yet", "New notices from your school show up here".
- [ ] **W8** (Req, P3) Error frame: warning icon, "Couldn't load notices", "Check your connection and try again.", filled Retry button.
- [ ] **W9** (Req, P1/P3) All wireframe copy exists in English and Bangla (Bangla drafts reviewed, D-25).
- [ ] **W10** (Bonus, P5) Exams and Classes chips in the filter row (D-24).

## 3. States (every list or fetch screen)

- [ ] **ST1** (Req, P3) Loading: skeleton placeholders. Mock call enabled with the 5 s delay. Verified: skeleton visible for the full 5 s.
- [ ] **ST2** (Req, P3) Empty: empty-state UI. Triggered by commenting out the mock response line (D-04). Verified.
- [ ] **ST3** (Req, P3) Error: message with Retry. Triggered by going offline on the Android device (airplane mode or Wi-Fi off, D-02). Verified: error appears and Retry works after reconnecting.
- [ ] **ST4** (Req, P6) All three states visually verified again in the final audit.

## 4. UI/UX

- [ ] **UX1** (Req, P3) Unread is obvious without colour alone.
- [ ] **UX2** (Req, P3/P4) Tap expands the card to show the full text (P3) and marks it read instantly, with the unread badge counting down at once (P4).
- [ ] **UX3** (Req, P4) Failed save: item becomes unread again, snackbar offers Retry, no raw error.
- [ ] **UX4** (Req, P3) Pull to refresh and skeletons.
- [ ] **UX5** (Req, P3) Unread filter shows a friendly empty view: "You're all caught up".

## 5. Must have

- [ ] **M1** (Must, P2) Fetch notices through a repository from a mock API (local JSON, 5 s delay) via a Dio mock adapter or a plain fake class.
- [ ] **M2** (Must, P3) List with All / Unread filter chips and an unread count badge (on the Unread chip, D-07). Pull to refresh.
- [ ] **M3** (Must, P4) Optimistic mark-as-read on open, and Mark all read, both with rollback if the mock save fails.
- [ ] **M3b** (Must, P4) Protect against double taps.
- [ ] **M4** (Must, P3) Tapping a notice expands it in place with the full text. No separate detail screen.
- [ ] **M5** (Must, P2/P4) Read state survives an app restart (local storage): store in P2, end-to-end check in P4.

## 6. Mock API and data

- [ ] **DA1** (Req, P2) Mock JSON with 12 notices in English and Bangla (category, time, read flag).
- [ ] **DA2** (Req, P2) The 5 given records (n_001 to n_005) are unchanged, with the Bangla supplied by the user (D-18).
- [ ] **DA3** (Req, P2) Fields: `id`, `category`, `title_en`, `title_bn`, `body_en`, `body_bn`, `published_at` (`HH:mm:ss`), `is_read`.
- [ ] **DA4** (Req, P2/P3) No random errors. A small debug switch makes the next load or save fail once (D-03): switch in P2, panel in P3.
- [ ] **MA1** (Req, P2) No real server; a small fake API.
- [ ] **MA2** (Req, P2) Delay: load 5 s, save 500 ms, configurable (D-01). The brief says both 5 s and about 0.5 s.
- [ ] **MA3** (Req, P2) `GET /notices` → 200 `{ server_time, notices: [...] }` (all notices).
- [ ] **MA4** (Req, P2) `GET /notices?filter=unread` → 200 same shape, only `is_read: false` (D-05).
- [ ] **MA5** (Req, P2) `POST /notices/{id}/read` → 200 `{ id, is_read: true }`.
- [ ] **MA6** (Req, P2) `POST /notices/read-all` → 200 `{ updated: <count> }`.
- [ ] **MA7** (Req, P2) Read flags kept in memory in the mock; after a successful read the next GET returns the new state.
- [ ] **MA8** (Req, P2) Read flags also saved in local storage; they survive an app restart (D-11).
- [ ] **MA9** (Req, P2) All data fictional. Mock data only, no API keys.

## 7. Stack and rules

- [ ] **SR1** (Req, P1) Latest stable Flutter, Dart 3. Android only (D-26, D-28).
- [ ] **SR2** (Req, P1) `flutter_riverpod` with `riverpod_annotation` codegen, `go_router`, `dio`, `freezed`.
- [ ] **SR3** (Req, P1/P2) Folders `features/<name>/{data,domain,presentation}`. Screens never import the data layer.
- [ ] **SR4** (Req, P1/P3) Bangla and English with `easy_localization`. No hard-coded user text.
- [ ] **SR5** (Req, P1/P3) Colours and spacing from the theme. Light and dark mode.
- [ ] **SR6** (Req, P2) Mock data only. No real API keys.

## 8. Deliverables

- [ ] **DL1** (Req, P6) Git repo with at least 3 meaningful commits (currently 1). Commits only after approval.
- [ ] **DL2** (Req, every phase) `flutter analyze` clean, code formatted.
- [ ] **DL3** (Req, P6) README: how to run, key decisions, what I cut, what I would do with more time.
- [ ] **DL4** (Req, P6) AI usage log in the README: all prompts, in a file, one by one. The brief says both "in the README" and "in a file" (D-23).
- [ ] **DL5** (Req, P6) Screenshots of every screen on one Android phone or emulator (D-26). The device and Android version go in the README.
- [ ] **DL6** (Req, P6) 30-second screen recording on that Android device, from a debug build because the debug switch exists only there.

## 9. Bonus

- [ ] **B1** (Bonus, APPROVED, P5) Category filter chips: Exams and Classes only, after phases 1 to 4 pass testing (D-24).
- [ ] **B2** (Bonus, DROPPED) Swipe to mark read or unread with undo.
- [ ] **B3** (Bonus, DROPPED) Attachment chip when a notice has a link (no `link` field).

## 10. Added by project rules (not in the brief)

- [ ] **X1** (P1/P3) Text contrast at least 4.5:1 in light and dark.
- [ ] **X2** (P3) Screen reader support (semantics) and large text (no overflow).
- [ ] **X3** (P2) Newest first.
- [ ] **X4** (P2) Mock adds past dates by a fixed rule; nothing later than `server_time` (D-06).
- [ ] **X5** (P1) Riverpod automatic retry disabled (root scope and test containers).
- [ ] **X6** (P2) Offline uses `connectivity_plus`; the mock throws a Dio connection error (D-02).
- [ ] **X7** (P1) Repository wired at app startup (provider in `domain`, overridden in `main.dart`).
- [ ] **X8** (P1–P5) Tests: theme contrast (P1), domain, DTO, mock API, repository (P2), widget (P3), controller incl. race matrix (P4), category chips (P5).
- [ ] **X9** (every phase) After each phase: `dart format`, `flutter analyze`, `flutter test`, with real results reported.
- [ ] **X10** (P2/P3) Debug switch and panel exist in debug builds only (D-03).
- [ ] **X11** (P4) One snackbar Retry covers all failed saves; a later failure never un-reads a notice that another successful save confirmed (D-12, D-13).
- [ ] **X12** (P2) Persisted read flags are loaded into the mock's memory before the first GET (D-11).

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
- [x] **O3** Android only (D-26). The exact phone or emulator and Android version go in the README in phase 6.
- [x] **O4** English for the 7 new notices: I draft them, the user reviews them (D-25).
