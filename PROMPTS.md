# Prompts

These are 10 main prompts selected from my Claude Code log. This is not the full log.
Times are from 9 December 2026 (+06:00). Paste wrapper tags are removed.

## 1. Prompt log (02:05:38)

> Set up a UserPromptSubmit hook for this project that appends every prompt I send, with a timestamp, to PROMPTS.md. It must work on my operating system. Add this prompt to the file too.

## 2. Analysis (02:06:51)

> @"C:\Users\Dell\Downloads\Assessment Brief.pdf"
> Act as a Senior Flutter Engineer. Read all of docs/brief.pdf, including the wireframes. Don't write code. List every requirement and deliverable, mark must-have or bonus, point out contradictions and gaps, and propose the architecture and state design. Wait for my review.

## 3. Rules (02:52:33)

> Create CLAUDE.md with these rules, and docs/requirements.md as a checklist of every requirement in the brief.
>
> Source: docs/brief.pdf. Where these rules settle a conflict or gap, follow them. No bonus features unless I ask.
> Stack: latest stable Flutter, Dart 3, flutter_riverpod with riverpod_annotation codegen, go_router, dio, freezed, easy_localization. Disable Riverpod automatic retry.
> Architecture: features/notices/{data,domain,presentation}. Screens never import data; wire the repository at app startup.
> UI: follow the wireframes and palette. English and Bangla, no hard-coded user text. Colours and spacing from theme, light and dark. Unread is clear without colour. Read cards fade but stay readable. Text contrast at least 4.5:1. Support screen readers and large text.
> Data: local JSON, 12 notices, the 5 given ones unchanged, published_at as HH:mm:ss. The mock adds past dates by a fixed rule; nothing is later than server_time. Newest first. Mock data only, no API keys.
> Delays: load 5s, save 500ms, configurable.
> Offline: use connectivity_plus; the mock throws a Dio connection error.
> Quality: after each phase run dart format, flutter analyze and tests, and report real results. Record decisions in docs/decisions.md.
> Control: don't commit or start the next phase until I approve.

## 4. Foundation (03:16:25)

> Phase 1: create the project, folders, dependencies, code generation, routing, localization and themes. Show an empty Notices screen. Then stop.

## 5. Data (03:45:06)

> Phase 2: build the entity, models, repository and a stateful mock using a Dio HttpClientAdapter.
> Endpoints: GET /notices, GET /notices?filter=unread, POST /notices/{id}/read, POST /notices/read-all, with the response shapes in the brief.
> Use 12 notices (the 5 given plus 7). Persist read flags only after a successful save and restore them on restart. Mark one line I can comment out to get an empty response. Add tests. Then stop.

## 6. Screen and states (05:49:11)

> Phase 3: build the title, unread badge, Mark all read button (wired in phase 4), All and Unread chips, cards (icon, title, relative time, category, "New") and expand in place. An open card stays visible in Unread until closed.
> States:
> - Skeletons when loading with no data
> - "No notices yet" / "New notices from your school show up here"
> - "Couldn't load notices" / "Check your connection and try again." / Retry
> - Unread empty: "You're all caught up"
> Pull to refresh keeps the list visible; if it fails, show a snackbar with Retry. Stop.

## 7. Saving and rollback (06:14:38)

> Phase 4: explain your design first, including overlapping single save, bulk save and refresh. Wait for approval.
> Then build optimistic mark-as-read on open and Mark all read. The badge updates at once. A failure rolls back only what that operation changed and shows "Couldn't mark as read" (suitable wording for bulk) with Retry. One Retry covers all failed saves. No raw errors. Block duplicate requests.
> Add a debug-build switch that fails the next load or save once, without screens importing data.
> Test success, failure, retry, double tap, overlap and restart.

## 8. Category chips (06:30:00)

> Add the Exams and Classes chips shown in the wireframe. Keep All, Unread and the badge correct. Add tests.

## 9. Audit (06:42:28)

> Don't change code. Check the project against every line of docs/brief.pdf. Make a table: passed, failed or not run, with evidence and file names. Include every state, both languages and both themes. List bugs, worst first.

## 10. Submission (06:58:28)

> Write README.md: how to run, key decisions (including the 5s/500ms choice), what was cut, what I'd do with more time, known limitations, and an "AI usage log" section linking PROMPTS.md. Don't claim anything unverified.