# Notice 101

A notice board for students on a single screen, in English and Bangla. Unread notices stand out. Tapping one opens it in place and marks it read straight away. If the save fails, the notice goes back to unread and a snackbar offers Retry.

All data is fictional and comes from a mock API inside the app, so there is no server and no API key. The app is Android only. I ran it on a Samsung Galaxy M12.

## Screenshots

| Notices | Notice opened (in place) | Save failed (rollback) |
|---|---|---|
| ![Notices](docs/screenshots/01-notices.png) | ![Notice opened](docs/screenshots/02-notice-opened.png) | ![Save failed](docs/screenshots/03-save-failed.png) |

| Loading | Empty | Error |
|---|---|---|
| ![Loading](docs/screenshots/04-loading.png) | ![Empty](docs/screenshots/05-empty.png) | ![Error](docs/screenshots/06-error.png) |

A screen recording is in [docs/notice-demo.mp4](docs/notice-demo.mp4). It shows the rollback and Retry, the Unread filter, Mark all read and the switch to Bangla. It is 17.5 seconds long, not the 30 the brief asks for.

## Run it

You need Flutter 3.50.2 (stable, Dart 3.14.2) and an Android device with USB debugging on.

```
flutter pub get
flutter devices
flutter run -d <device-id>
```

Use a debug build, which is the default. The debug switch and its panel exist only in debug builds.

The generated files (`*.g.dart`, `*.freezed.dart`) are committed, so you do not need a build step. If you change an annotated file, regenerate with:

```
dart run build_runner build --delete-conflicting-outputs
```

The typed translation keys in `lib/l10n/locale_keys.g.dart` come from a separate command:

```
dart run easy_localization:generate -S assets/translations -s en.json -f keys -o locale_keys.g.dart -O lib/l10n
```

### The three states

| State | How to see it |
|---|---|
| Loading | Start the app. The skeleton shows during the 5 second load. |
| Empty | Open the bug icon in the header, switch on Empty the next load, close the panel and pull the list down. Or comment out the marked line in `lib/features/notices/data/mock/mock_notices_adapter.dart`, `visible.addAll(_seed);`, under the `EMPTY-STATE SWITCH` comment. The code still compiles without it. |
| Error | Turn on airplane mode, close the app and start it again. The error screen shows at once. Turn the connection back on and press Retry. |

The debug panel has three switches: Fail the next load, Fail the next save and Empty the next load. Each one works once, on the next request. Fail the next save is how you see the rollback. Fail the next load does not show the error screen when a list is already on screen. A failed refresh keeps the list and shows a snackbar with Retry instead.

### Delays

`MockApiConfig` in `lib/features/notices/data/mock/mock_api_config.dart` holds both delays: `loadDelay` is 5 seconds and `saveDelay` is 500 milliseconds. Tests replace the delay, so they do not wait.

## What the app does

- The list shows notices newest first. Each card has an icon, a title, a time and a category.
- An unread card has a "New" label, a bold title and a thicker border, so it does not depend on colour. A read card is paler but its text still has at least 4.5:1 contrast.
- Tapping a card opens it in place and shows the full text. Only one card is open at a time, and there is no detail screen.
- The chips are All, Unread, Exams and Classes, with one selected at a time. The badge on Unread counts every unread notice, whichever chip is selected.
- With nothing unread, the Unread chip shows "You're all caught up".
- Mark all read marks every notice and rolls back the same way if the save fails.
- A failed save puts the notice back to unread and shows "Couldn't mark as read" with Retry. One Retry covers every failed save. No raw error text is shown.
- Pull to refresh keeps the list on screen. If it fails, a snackbar offers Retry.
- English and Bangla, switched from the header, with Bangla digits in Bangla. Light and dark mode follow the phone's setting. Time is 24-hour in both languages.
- Read flags are saved with `shared_preferences`, so they survive a restart.

## How it works

The mock API is a Dio `HttpClientAdapter` in `lib/features/notices/data/mock/mock_notices_adapter.dart`. Its address ends in `.test`, a reserved name, so no request can leave the device.

| Call | Answer |
|---|---|
| `GET /notices` | 200 `{ server_time, notices }`, all notices |
| `GET /notices?filter=unread` | 200, same shape, only notices with `is_read: false` |
| `POST /notices/{id}/read` | 200 `{ id, is_read: true }` |
| `POST /notices/read-all` | 200 `{ updated: <count> }` |

The mock keeps the read flags in memory, so the next GET shows them. It writes them to local storage only after a save has succeeded, so a failed save leaves nothing behind.

```
lib/
  main.dart                    wires the app at startup
  app/                         theme, spacing, router, Riverpod setup
  l10n/                        generated translation keys
  features/notices/
    domain/                    entities, repository interface, filter, read-state rules
    data/                      DTOs, mock API, repository, local storage
    presentation/              screen, controllers, widgets
assets/
  data/notices.json            the 12 notices
  translations/{en,bn}.json    UI text
docs/                          the brief, the checklist, the decisions log
```

Screens never import the data layer. The repository provider is declared in `domain` and `main.dart` overrides it with the data implementation. The stack is `flutter_riverpod` with `riverpod_annotation`, `go_router`, `dio`, `freezed` and `easy_localization`.

## Key decisions

The full list, with reasons, is in [docs/decisions.md](docs/decisions.md). These are the ones that matter most.

- Delays: the brief gives two numbers. The States section and Must have say 5 seconds. The Mock API section says "about half a second". I used both. A load takes 5 seconds, so the skeleton stays visible long enough to check. A save takes 500 milliseconds. Both can be changed in one place.
- Offline: the mock asks `connectivity_plus` on every request. When the device is offline it throws a Dio connection error straight away.
- The debug switch exists only in debug builds. The screen reaches it through an interface in `domain`, so no screen imports the data layer.
- The Unread filter works on the list already loaded. `GET /notices?filter=unread` is built and tested, but the screen does not call it, so the badge and the list always agree.
- A notice counts as read if the server confirmed it or a save for it is running. When a save fails, only the notices that save changed go back to unread. This stops overlapping saves, such as opening a card while Mark all read runs, from undoing each other. The rules are in `lib/features/notices/domain/read_overlay.dart`, with a 16-case test matrix.
- An open card stays in the Unread list until you close it. Otherwise it would disappear the moment it turned read.
- The five given notices keep their times. The mock adds a past date to each, based on its place in the file, so nothing is later than `server_time`.
- Colours: the app uses #E6F6FA and #0F2530 from the brief as given. White on #0891B2 has a contrast ratio of 3.7:1 and on #E5484D 3.9:1, which is under 4.5:1. So the app uses darker shades of those two hues, #0E7490 and #C42B31, for text and filled controls, and lighter ones in dark mode. A test checks every text pair in both themes.
- The chips are single-select, as in the wireframe. There is no "unread exams" filter. General notices show under All and Unread only.
- Riverpod's automatic retry is off, so a failed provider stays failed and the error screen shows.
- Material comes from `package:material_ui`, because Flutter 3.50 moved it out of the framework.
- I wrote the Bangla for the five given notices myself. The English for the other seven notices, and the Bangla for them and for the UI text, was drafted with an AI assistant. I checked and approved each draft before it went into the app.

## What I cut

- Swipe to mark read or unread with undo.
- The attachment chip. The data has no link field.
- iOS, web and desktop.
- A moving shimmer on the skeleton. The placeholder rows are still.
- A real backend.

The Exams and Classes chips were the one bonus I built.

## With more time

- Check dark mode, the Bangla screens, TalkBack and large text by hand on the phone.
- Add integration tests that run on a device, and screenshot tests for each state in each language and theme.
- Replace the connectivity check with a real reachability check.
- Build swipe to mark with undo, and the attachment chip.
- Add a shimmer that respects the phone's "reduce motion" setting.
- Match the wireframe more closely on the loading, empty and error screens.
- Run format, analyze and the tests on every push.

## Known limitations

- Offline detection is approximate. `connectivity_plus` sees network interfaces, so Wi-Fi with no internet does not count as offline.
- Fail the next load makes the request fail after the 5 second delay. Being offline fails at once.
- Mark all read marks every notice on the server, including any the app has not loaded. With this fixed mock that cannot happen.
- The loading, empty and error screens show a greyed-out Mark all read, the language button and the bug icon. The wireframe shows only the title there.
- Times read "Yesterday, 17:30" or "Dec 7, 19:00", not "2 h ago". The empty and error icons are Material icons, with no coloured circle behind them.
- The mock's dates move with the phone's clock, so they change from day to day.
- The app id is `com.example.notice_board`, the template default. The launcher name is "Notice 101" in both languages.
- I did not record the phone's Android version.

### Checked by hand on the phone

- The skeleton, then the list with the four chips and the badge.
- Opening a card: it expands, loses "New" and the badge counts down.
- The rollback with Fail the next save: the card goes back to "New", the badge goes back up and the snackbar appears.
- Retry on that snackbar, the Unread filter, Mark all read, and the switch to Bangla (recording).
- The empty state, from Empty the next load and a pull to refresh.
- The error screen with airplane mode on. After turning it off, Retry showed the skeleton and then the list. The skeleton was up for about 5 to 6 seconds on my capture loop, which is only accurate to about a second.
- A notice I had opened was still read after closing and starting the app again.

### Not checked by hand on the phone

- Dark mode. A widget test covers the card colours in dark mode, and the contrast test covers both themes. The empty, error, loading and snackbar screens have no dark-mode widget test.
- Most of the Bangla screens. Only the "You're all caught up" screen was seen in Bangla. Widget tests cover the rest.
- TalkBack and large system text. Widget tests cover the labels, the 48 dp touch targets and text at 2x and 3x.
- A release build. I have not built one.

## Tests

`flutter test` runs 484 tests in 26 files, and they all pass. `flutter analyze` reports no issues and `dart format` changes nothing. The tests cover:

- Domain rules: filters, ordering, localized text and the read-state rules.
- Data: DTOs, mapping, the mock API (every endpoint, errors, the debug switch, offline, delays), the repository and the local store.
- The seed file: 12 notices, with the five given ones unchanged.
- Translations: both files have the same keys and placeholders.
- Theme: contrast of every text pair in light and dark.
- The screen: every state, chips and badge, open in place, saving and rollback, double taps, overlapping saves, restart, the debug panel, both languages, large text, semantics and touch targets.

## Making the screenshots and recording

Connect the phone with USB debugging and use `adb` from the Android SDK `platform-tools` folder. Take a screenshot from the project folder:

```
mkdir docs\screenshots
cmd /c "adb exec-out screencap -p > docs\screenshots\01-notices.png"
```

In Windows PowerShell, use `cmd /c` as shown. A plain `>` redirect there changes the bytes and the PNG comes out corrupt. Look at each picture before keeping it, because a capture shows whatever is on the phone's screen.

| File | How to get the screen |
|---|---|
| 01-notices | Start the app and wait for the load. |
| 02-notice-opened | Tap an unread card. |
| 03-save-failed | Switch on Fail the next save, close the panel, tap an unread card. |
| 04-loading | Press Retry on the error screen and capture within the 5 second load. |
| 05-empty | Switch on Empty the next load, close the panel, pull the list down. |
| 06-error | Turn on airplane mode, close the app and start it again. |

Read flags are saved on the phone, so once every notice is read nothing is unread. To get unread notices back, clear the app's data in Settings. The debug switches are off every time the app starts, so set them after it is running.

For the recording, Android has a built-in recorder:

```
adb shell screenrecord --time-limit 30 /sdcard/notice-demo.mp4
adb pull /sdcard/notice-demo.mp4 docs\notice-demo.mp4
```

I ran these from Git Bash with `MSYS_NO_PATHCONV=1` set. Without it Git Bash rewrites the `/sdcard` path and the recorder fails. I did not try them from PowerShell. Start the recorder first, then tap. The video ends at the last change on screen, so mine stopped at 17.5 seconds even though the limit was 30.

## AI usage log

I used an AI coding assistant, Claude Code, for this project. Every prompt I sent was saved with a timestamp, one after another, in [PROMPTS.md](PROMPTS.md). The log has my prompts only, not the assistant's replies. It stops at the prompt that removed the logging hook, so later prompts are not in it. The reasons behind each choice are in [docs/decisions.md](docs/decisions.md), and the checklist of every requirement in the brief is in [docs/requirements.md](docs/requirements.md).
