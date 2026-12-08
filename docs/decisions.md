# Decisions

One entry per decision. **Settled** = the user decided it. **Assumed** = my default, open to veto; change the status when confirmed. **Open** = waiting for the user.

Date format: yyyy-MM-dd. Entries D-01 to D-28 were made during the brief review on 2026-12-09 (before any code).

| ID | Decision | Status |
|---|---|---|
| D-01 | Mock delay: load 5 s, save 500 ms, both configurable. Tests use fake time. | Settled |
| D-02 | Offline: `connectivity_plus` is checked on every request. If offline, the mock throws a Dio `connectionError` straight away, without the delay. It sees network interfaces, not real internet reachability, so the README must say so. | Settled (immediate failure: Assumed) |
| D-03 | Debug switch: fail next load, fail next save, empty next load, each firing once. Built only in debug builds (`kDebugMode`). The release build has no switch or panel. | Settled |
| D-04 | Empty state: the debug switch, plus one clearly marked line in the mock response that can be commented out. The code must still compile with that line commented out. | Settled |
| D-05 | The Unread chip filters client-side from one fetched list. `GET /notices?filter=unread` is still implemented in the mock and repository and tested, but the UI does not call it. | Settled |
| D-06 | Dates: the asset keeps the 5 given records unchanged and `published_at` stays `HH:mm:ss`. The mock adds `published_date` (`yyyy-MM-dd`) to every record in responses. Rule: record at 0-based file position `i` is dated `i ÷ 2` days before the `server_time` date, moved back one more day if that would be later than `server_time`. `server_time` comes from an injectable clock. List is newest first; ties by id descending. | Settled (field name, formula, tie-break: Assumed) |
| D-07 | Unread count badge sits on the Unread chip. Hidden at 0. Its semantics label includes the count. | Settled (hidden at 0: Assumed) |
| D-08 | Language switch is an app bar action beside "Mark all read". | Settled |
| D-09 | Theme: text and UI contrast at least 4.5:1 in light and dark. White on `#0891B2` is about 3.7:1, so a darker teal (for example `#0E7490`, about 5.4:1) is used for text and filled controls; `#0891B2` stays for decoration. The snackbar Retry colour comes from the theme. A theme test enforces the ratios. The exact shades are recorded here in Phase 1. | Settled (shade: Assumed) |
| D-10 | Read cards fade through lighter weight, muted surface and dimmed icon. Text stays at least 4.5:1. They never rely on low opacity. | Settled |
| D-11 | Persistence: `ReadStateStore` (`shared_preferences`) holds a set of read ids. The mock owns it, loads it into memory before handling its first request, and writes only after a successful save. The repository does not merge local flags over responses. | Settled (ownership: Assumed) |
| D-12 | Read state is derived: a notice is read if the server confirmed it or any in-flight save covers it. Reads only ever increase, so a stale fetch cannot un-read anything. Single save is not issued if the id is confirmed or already has a single in flight (the double-tap guard). Mark all covers every id known when issued, including ids with a single in flight. Tapping while only a mark-all is in flight still issues a single save. Race rule: if mark-all succeeds, a later failure of an earlier single save leaves the notice read; if mark-all fails, a notice whose own save succeeded stays read. A 16-case test matrix covers both issue orders, both completion orders and all success/failure combinations. | Settled |
| D-13 | Failures: one snackbar and one Retry for all failed saves. The failure list holds only notices that ended up unread. Retry issues one mark-all if a bulk save failed, otherwise one save per failed id. A partial failure on retry leaves only the remainder in the same snackbar. | Settled |
| D-14 | Dropped: swipe to mark, attachment chip, `link` field. No bonus unless asked. | Settled |
| D-15 | New dependencies: `shared_preferences`, `connectivity_plus`, `intl`, `json_annotation`; dev: `build_runner`, `freezed`, `json_serializable`, `riverpod_generator`. Tests use hand-written fakes, no `mocktail`. Versions pinned at install time. | Settled (fakes only, `intl`: Assumed) |
| D-16 | Tests are required: domain, DTO, mock API, repository, controller (including the race matrix), widget, theme contrast. Large-text check at text scale 2.0 with no overflow. | Settled (scale 2.0: Assumed) |
| D-17 | The repository provider is declared in `domain` and overridden in `main.dart` with the data implementation. Riverpod automatic retry is disabled on the root scope and in test containers. `go_router` has one route. | Settled |
| D-18 | Bangla: the user supplies the 5 given notices (stored verbatim in the appendix below); never retyped from the PDF extraction. A test pins a digest of those 5 records so they cannot drift. The other 7 notices and the UI strings are drafted by me for review (D-25). | Settled |
| D-19 | Phases, renumbered on 2026-12-09: 1 foundation, 2 data, 3 screen and states, 4 saving and rollback, 5 category chips, 6 audit and submission (details in `CLAUDE.md`). No commit and no next phase until the user approves. | Settled |
| D-20 | `docs/brief.pdf` is a copy of `C:\Users\Dell\Downloads\Assessment Brief.pdf`, copied on 2026-12-09 (the path named in the instructions did not exist). | Settled |
| D-21 | Dart package name `notice_board` (the folder name has spaces). Create the project with `--project-name notice_board`. | Assumed |
| D-22 | Wireframe interpretation: the opened card shows the body text inside the card; the grey bars in the frame are placeholder text lines. Category icons are theme icons, not emoji (exams: megaphone, classes: video camera, general: document). The wireframe titles are illustrative; the JSON governs. Chips and "Mark all read" stay visible when a filter returns nothing, so the user can switch back. | Assumed |
| D-23 | The AI usage log is `PROMPTS.md` (generated by the hook), linked from the README. | Assumed |
| D-24 | Category chips are approved (they are in the wireframes). Only Exams and Classes chips, built in phase 5 after phases 1 to 4 pass testing. The row is single-select, as drawn: All, Unread, Exams, Classes. So there is no combined "Unread + Exams" filter. General notices appear only under All and Unread. This replaces the earlier hold. | Settled (single-select: Assumed) |
| D-25 | I draft the English for the 7 new notices (n_006 to n_012) and the Bangla for them and for the UI strings. The user reviews each draft first: UI strings in phase 1, notices in phase 2. Nothing is written to the asset or translation files until approved. | Settled |
| D-26 | Target Android only for testing and submission. Screenshots and the 30-second recording are on one Android phone or emulator. The exact device and Android version go in the README in phase 6. Offline is tested with airplane mode or Wi-Fi off. | Settled (device model: not yet given) |
| D-27 | In phase 3 a tap only expands a card; marking read starts in phase 4. The debug panel (all three toggles) is built in phase 3 so load failures and the empty state can be shown; the save toggle is used in phase 4. | Assumed |
| D-28 | Because of D-26 the project is scaffolded with `flutter create --platforms android --project-name notice_board` (no iOS, web or desktop folders). `flutter test` still runs on the host machine; only manual checks, screenshots and the recording need an Android device or emulator. | Assumed |

## Appendix: given Bangla for n_001 to n_005

Supplied verbatim by the user on 2026-12-09. Use exactly these strings; do not retype them from the PDF extraction. I compared them visually with a render of `docs/brief.pdf` on 2026-12-09: every title and body matched what was legible, but at low resolution this is not a character-exact check. The pinned-digest test (D-18) locks in the supplied text.

| id | title_bn | body_bn |
|---|---|---|
| n_001 | ক্লাসের সময় পরিবর্তন | আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে। |
| n_002 | ছুটির বিজ্ঞপ্তি | জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে। |
| n_003 | পরীক্ষার অনুস্মারক | মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন। |
| n_004 | অ্যাপের নতুন সংস্করণ এসেছে | সর্বশেষ ফিক্স ও ফিচার পেতে অ্যাপ আপডেট করুন। |
| n_005 | লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে | গতকালের ইংরেজি ক্লাসের রেকর্ডিং এখন পাওয়া যাচ্ছে। |
