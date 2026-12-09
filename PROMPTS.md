# Prompts

## 2026-12-09 02:05:38 +06:00

> Set up a UserPromptSubmit hook for this project that appends every prompt I send, with a timestamp, to PROMPTS.md. It must work on my operating system. Add this prompt to the file too.

## 2026-12-09 02:06:51 +06:00

> @"C:\Users\Dell\Downloads\Assessment Brief.pdf"
> Act as a Senior Flutter Engineer. Read all of docs/brief.pdf, including the wireframes. Don't write code. List every requirement and deliverable, mark must-have or bonus, point out contradictions and gaps, and propose the architecture and state design. Wait for my review.

## 2026-12-09 02:45:55 +06:00

> 
> 
> <pasted_content id="00e7">
> Update your plan. Don't write code yet.
> 1. Delay: yes, 5s load and 500ms save.
> 2. Errors: keep the debug switch AND use connectivity_plus so the mock throws a Dio connection error when offline. Empty: also mark one response line I can comment out.
> 3. Category chips: yes, but only after the core passes testing.
> 4. Filter: client-side. Still implement and test ?filter=unread.
> 5. Dates: the mock adds past dates to all 12 by a fixed rule. Keep the 5 given records unchanged; nothing later than server_time.
> 6. Badge: on the Unread chip.
> 7. Language switch: app bar action.
> 8. Dependencies: yes, plus connectivity_plus.
> 9. Retry colour: from the theme, with readable contrast.
> 
> Also:
> - If Mark all read succeeds, a later failure of an earlier single save must not make that notice unread. Test this and the reverse order.
> - Load persisted read flags into the mock's memory before the first GET.
> - One snackbar Retry must cover all failed saves.
> - Debug switch only in debug builds.
> - Drop swipe, attachment chip and the link field. Tests are required for this project.
> - I'll supply the Bangla for the 5 given notices. Don't retype it from the PDF extraction.
> </pasted_content id="00e7">
> 

## 2026-12-09 02:52:33 +06:00

> 
> 
> <pasted_content id="00e7">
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
> </pasted_content id="00e7">
> 

## 2026-12-09 03:01:05 +06:00

> 
> 
> <pasted_content id="00e7">
> O1: build the Exams and Classes chips, after the core passes testing.
> O2: I'll give you the Bangla for the 5 given notices. Draft Bangla for the 7 new notices and UI strings, and show it to me for review.
> O3: screenshots and recording on [your phone model and Android or iOS version].
> O4: draft the English for the 7 new notices for my review.
> Keep decisions.md.
> Set the phases in CLAUDE.md to: 1 foundation, 2 data, 3 screen and states, 4 saving and rollback, 5 category chips, 6 audit and submission.
> Update the docs, then list every "Assumed" decision in simple words. Don't write code or commit yet.
> </pasted_content id="00e7">
> 

## 2026-12-09 03:02:14 +06:00

> 
> 
> <pasted_content id="a488">
> **Yes, build the chips, but only after the core passes testing.** They're in the wireframes, so leaving them out may look unfinished. This is what you settled earlier, so it just needs confirming.
> 
> **Watch the phase numbers.** Claude Code made its own six phases, which may not match my "Phase 1–4" prompts. The reply below aligns them.
> 
> Replace the part in brackets, then send:
> 
> ```
> O1: build the Exams and Classes chips, after the core passes testing.
> O2: I'll give you the Bangla for the 5 given notices. Draft Bangla for the 7 new notices and UI strings, and show it to me for review.
> O3: screenshots and recording on [your phone model and Android or iOS version].
> O4: draft the English for the 7 new notices for my review.
> Keep decisions.md.
> Set the phases in CLAUDE.md to: 1 foundation, 2 data, 3 screen and states, 4 saving and rollback, 5 category chips, 6 audit and submission.
> Update the docs, then list every "Assumed" decision in simple words. Don't write code or commit yet.
> ```
> 
> ## Bangla for the 5 given notices
> Send this too, after comparing it with your PDF:
> 
> ```
> Use these exact Bangla strings:
> n_001: ক্লাসের সময় পরিবর্তন | আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।
> n_002: ছুটির বিজ্ঞপ্তি | জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।
> n_003: পরীক্ষার অনুস্মারক | মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন।
> n_004: অ্যাপের নতুন সংস্করণ এসেছে | সর্বশেষ ফিক্স ও ফিচার পেতে অ্যাপ আপডেট করুন।
> n_005: লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে | গতকালের ইংরেজি ক্লাসের রেকর্ডিং এখন পাওয়া যাচ্ছে।
> ```
> 
> ## Before the first commit
> - **Read `CLAUDE.md` and `decisions.md`.** I haven't seen their contents, so I can't vouch for them.
> - **Check `PROMPTS.md`** has every prompt so far.
> - **Check `.claude/`** for personal paths or secrets. Keep `settings.local.json` out of Git.
> - **Think about `docs/brief.pdf`.** If your repo will be public, ask whether you may share the brief, or leave it out.
> 
> Once you're happy, send `Approved. Commit the docs and prompt log.` Then start Phase 1.
> </pasted_content id="a488">
> 
> also no need to add this in promt

## 2026-12-09 03:09:29 +06:00

> target Android only for testing and submission.

## 2026-12-09 03:16:25 +06:00

> Phase 1: create the project, folders, dependencies, code generation, routing, localization and themes. Show an empty Notices screen. Then stop.

## 2026-12-09 03:20:28 +06:00

> Yes, install it

## 2026-12-09 03:23:47 +06:00

> continue with phase 1 if its installed

## 2026-12-09 03:24:45 +06:00

> <task-notification>
> <task-id>br75oi6w6</task-id>
> <tool-use-id>toolu_01Hb9CvkKm17xnRF9ZN6wAdz</tool-use-id>
> <output-file>C:\Users\Dell\AppData\Local\Temp\claude\92963260b8eaf144\dc6234f0-6df3-4e32-97f6-bd029f2511ae\tasks\br75oi6w6.output</output-file>
> <status>completed</status>
> <summary>Background command "Clone Flutter stable branch into C:\src\flutter" completed (exit code 0)</summary>
> </task-notification>

## 2026-12-09 03:45:06 +06:00

> Phase 2: build the entity, models, repository and a stateful mock using a Dio HttpClientAdapter.
> Endpoints: GET /notices, GET /notices?filter=unread, POST /notices/{id}/read, POST /notices/read-all, with the response shapes in the brief.
> Use 12 notices (the 5 given plus 7). Persist read flags only after a successful save and restore them on restart. Mark one line I can comment out to get an empty response. Add tests. Then stop.

## 2026-12-09 04:13:43 +06:00

> I'll use an Android emulator on my laptop, not a physical phone. Keep Android only, update decisions.md, and help me set up the emulator and run the app.

## 2026-12-09 04:17:23 +06:00

> <task-notification>
> <task-id>br8e6mn01</task-id>
> <tool-use-id>toolu_013k69F5jnGLueEEXjMS3jY5</tool-use-id>
> <output-file>C:\Users\Dell\AppData\Local\Temp\claude\92963260b8eaf144\dc6234f0-6df3-4e32-97f6-bd029f2511ae\tasks\br8e6mn01.output</output-file>
> <status>completed</status>
> <summary>Background command "Download, verify and extract JDK 17 and the Android command-line tools" completed (exit code 0)</summary>
> </task-notification>

## 2026-12-09 04:23:25 +06:00

> check phase 2

## 2026-12-09 04:24:56 +06:00

> <task-notification>
> <task-id>bi0vs3nvy</task-id>
> <tool-use-id>toolu_01J3949jrS23Ud5Scz9uruua</tool-use-id>
> <output-file>C:\Users\Dell\AppData\Local\Temp\claude\92963260b8eaf144\dc6234f0-6df3-4e32-97f6-bd029f2511ae\tasks\bi0vs3nvy.output</output-file>
> <status>completed</status>
> <summary>Background command "Install platform-tools, emulator, Android 36 platform, build-tools and the API 35 system image" completed (exit code 0)</summary>
> </task-notification>

## 2026-12-09 04:27:59 +06:00

> <task-notification>
> <task-id>bylshtbmn</task-id>
> <tool-use-id>toolu_01QAFMfEDyHQ2DwvwuSPqUVQ</tool-use-id>
> <output-file>C:\Users\Dell\AppData\Local\Temp\claude\92963260b8eaf144\dc6234f0-6df3-4e32-97f6-bd029f2511ae\tasks\bylshtbmn.output</output-file>
> <status>completed</status>
> <summary>Background command "Wait until the emulator has finished booting" completed (exit code 0)</summary>
> </task-notification>

## 2026-12-09 04:33:55 +06:00

> <task-notification>
> <task-id>bz8z2qard</task-id>
> <tool-use-id>toolu_01ACt8nbY1piJREiCbZwncei</tool-use-id>
> <output-file>C:\Users\Dell\AppData\Local\Temp\claude\92963260b8eaf144\dc6234f0-6df3-4e32-97f6-bd029f2511ae\tasks\bz8z2qard.output</output-file>
> <status>failed</status>
> <summary>Background command "Stop the emulator and move the JDK and SDK to C:\Android" failed with exit code 1</summary>
> </task-notification>

## 2026-12-09 04:34:59 +06:00

> <task-notification>
> <task-id>bc8q44p2n</task-id>
> <tool-use-id>toolu_011YdNM65UKzVNAjQd5smSi3</tool-use-id>
> <output-file>C:\Users\Dell\AppData\Local\Temp\claude\92963260b8eaf144\dc6234f0-6df3-4e32-97f6-bd029f2511ae\tasks\bc8q44p2n.output</output-file>
> <status>completed</status>
> <summary>Background command "Wait until the emulator started from your tab has finished booting" completed (exit code 0)</summary>
> </task-notification>

## 2026-12-09 05:04:02 +06:00

> <task-notification>
> <task-id>bm6k7g8ab</task-id>
> <tool-use-id>toolu_017Q3yB5EppxdJWMhEgELFNw</tool-use-id>
> <output-file>C:\Users\Dell\AppData\Local\Temp\claude\92963260b8eaf144\dc6234f0-6df3-4e32-97f6-bd029f2511ae\tasks\bm6k7g8ab.output</output-file>
> <status>completed</status>
> <summary>Background command "Wait until the debug APK has been built" completed (exit code 0)</summary>
> </task-notification>

## 2026-12-09 05:05:10 +06:00

> <task-notification>
> <task-id>bbsa2iea5</task-id>
> <tool-use-id>toolu_0154r4rEVeCYucjRHTkiqm4Y</tool-use-id>
> <output-file>C:\Users\Dell\AppData\Local\Temp\claude\92963260b8eaf144\dc6234f0-6df3-4e32-97f6-bd029f2511ae\tasks\bbsa2iea5.output</output-file>
> <status>completed</status>
> <summary>Background command "Install NDK 28.2.13676358 into C:\Android\Sdk" completed (exit code 0)</summary>
> </task-notification>

## 2026-12-09 05:06:30 +06:00

> <task-notification>
> <task-id>bjhxde622</task-id>
> <tool-use-id>toolu_01VMQKiw9nwUh5EbbaDBtpgM</tool-use-id>
> <output-file>C:\Users\Dell\AppData\Local\Temp\claude\92963260b8eaf144\dc6234f0-6df3-4e32-97f6-bd029f2511ae\tasks\bjhxde622.output</output-file>
> <status>completed</status>
> <summary>Background command "Install the NDK using the slash package name" completed (exit code 0)</summary>
> </task-notification>

## 2026-12-09 05:30:43 +06:00

> if its not working its fine delete these. im switching to Phone with USB debugging. but dont cause any hearm to my phn. its galaxy m12. i connected the usb. do the process

## 2026-12-09 05:33:42 +06:00

> show me the app on my phone

## 2026-12-09 05:38:26 +06:00

> <task-notification>
> <task-id>biawkksd6</task-id>
> <tool-use-id>toolu_01CyKV9rqAzbYdom2wbjQErX</tool-use-id>
> <output-file>C:\Users\Dell\AppData\Local\Temp\claude\92963260b8eaf144\dc6234f0-6df3-4e32-97f6-bd029f2511ae\tasks\biawkksd6.output</output-file>
> <status>completed</status>
> <summary>Background command "Wait until the debug APK for the phone is built" completed (exit code 0)</summary>
> </task-notification>

## 2026-12-09 05:40:10 +06:00

> Approved as written

## 2026-12-09 05:42:32 +06:00

> Approve, draft strings

## 2026-12-09 05:44:56 +06:00

> 24-hour, approve draft

## 2026-12-09 05:47:54 +06:00

> is it working? i cant see the app running on phn

## 2026-12-09 05:49:11 +06:00

> 
> 
> <pasted_content id="a488">
> Phase 3: build the title, unread badge, Mark all read button (wired in phase 4), All and Unread chips, cards (icon, title, relative time, category, "New") and expand in place. An open card stays visible in Unread until closed.
> States:
> - Skeletons when loading with no data
> - "No notices yet" / "New notices from your school show up here"
> - "Couldn't load notices" / "Check your connection and try again." / Retry
> - Unread empty: "You're all caught up"
> Pull to refresh keeps the list visible; if it fails, show a snackbar with Retry. Stop.
> </pasted_content id="a488">
> 

## 2026-12-09 06:11:23 +06:00

> Phase 1: create the project, folders, dependencies, code generation, routing, localization and themes. Show an empty Notices screen. Stop.

## 2026-12-09 06:12:53 +06:00

> 
> 
> <pasted_content id="a488">
> Phase 2: build the entity, freezed models, repository and a stateful mock with a Dio HttpClientAdapter.
> GET /notices and GET /notices?filter=unread return {server_time, notices}.
> POST /notices/{id}/read returns {id, is_read}. POST /notices/read-all returns {updated}.
> Keep read flags in mock memory, save successful ones locally and restore them on restart. Mark one line I can comment out to return no notices. Test with zero delay. Stop.
> </pasted_content id="a488">
> 

## 2026-12-09 06:13:46 +06:00

> 
> 
> <pasted_content id="a488">
> Phase 3: build the title, unread badge, Mark all read button (wired in phase 4), All and Unread chips, cards (icon, title, relative time, category, "New") and expand in place. An open card stays visible in Unread until closed.
> States:
> - Skeletons when loading with no data
> - "No notices yet" / "New notices from your school show up here"
> - "Couldn't load notices" / "Check your connection and try again." / Retry
> - Unread empty: "You're all caught up"
> Pull to refresh keeps the list visible; if it fails, show a snackbar with Retry. Stop.
> </pasted_content id="a488">
> 

## 2026-12-09 06:14:38 +06:00

> 
> 
> <pasted_content id="a488">
> Phase 4: explain your design first, including overlapping single save, bulk save and refresh. Wait for approval.
> Then build optimistic mark-as-read on open and Mark all read. The badge updates at once. A failure rolls back only what that operation changed and shows "Couldn't mark as read" (suitable wording for bulk) with Retry. One Retry covers all failed saves. No raw errors. Block duplicate requests.
> Add a debug-build switch that fails the next load or save once, without screens importing data.
> Test success, failure, retry, double tap, overlap and restart.
> </pasted_content id="a488">
> 

## 2026-12-09 06:16:40 +06:00

> Approve, use recommendations

## 2026-12-09 06:30:00 +06:00

> Add the Exams and Classes chips shown in the wireframe. Keep All, Unread and the badge correct. Add tests.

## 2026-12-09 06:42:28 +06:00

> Don't change code. Check the project against every line of docs/brief.pdf. Make a table: passed, failed or not run, with evidence and file names. Include every state, both languages and both themes. List bugs, worst first.

## 2026-12-09 06:50:24 +06:00

> i want to commit it my self give a meaningful text that i can use. dont add it in the promt

## 2026-12-09 06:54:09 +06:00

> i committed previously something check what i committed previously

## 2026-12-09 06:54:52 +06:00

> i pushed previously something check what i pushed

## 2026-12-09 06:55:59 +06:00

> now what to commit? also give me simple profesional commit suggestion

## 2026-12-09 06:57:05 +06:00

> ok commit and push it without adding claude coauthor or claude file. so the repo looks professional

