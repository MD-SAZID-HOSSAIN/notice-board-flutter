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

