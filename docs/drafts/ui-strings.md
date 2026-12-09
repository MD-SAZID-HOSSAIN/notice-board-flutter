# Draft: UI strings (English and Bangla)

**Status: approved by the user on 2026-12-09 ("24-hour, approve draft"), and written to `assets/translations/en.json` and `bn.json`.** Approved as written, so the long Bangla "Mark all read" wording and short dates for older notices stand. The files and this draft must stay in step: if you change a word here, change it in the JSON too. Tests check both files have the same keys and placeholders.

The Bangla is my draft. Please check wording, not only spelling. Words I chose on purpose: **নোটিশ** for "notice" (the same word your notice bodies use), **অপঠিত** for "unread", **আবার চেষ্টা করুন** for "Retry".

## 1. Wording that already exists in `en.json` (phase 1 English, wireframe copy)

| key | English | Bangla (draft) | used for |
|---|---|---|---|
| `notices.title` | Notices | নোটিশ | app bar title |
| `notices.mark_all_read` | Mark all read | সব পড়া হিসেবে চিহ্নিত করুন | app bar action |
| `notices.new_label` | New | নতুন | text label on unread cards |
| `filter.all` | All | সব | filter chip |
| `filter.unread` | Unread | অপঠিত | filter chip |
| `category.exams` | Exams | পরীক্ষা | card subtitle, phase 5 chip |
| `category.classes` | Classes | ক্লাস | card subtitle, phase 5 chip |
| `category.general` | General | সাধারণ | card subtitle |
| `save_failed.message` | Couldn't mark as read | পঠিত হিসেবে চিহ্নিত করা যায়নি | snackbar |
| `save_failed.retry` | Retry | আবার চেষ্টা করুন | snackbar action |
| `empty.title` | No notices yet | এখনও কোনো নোটিশ নেই | empty state |
| `empty.message` | New notices from your school show up here | আপনার স্কুলের নতুন নোটিশ এখানে দেখা যাবে | empty state |
| `caught_up.title` | You're all caught up | আপনার সব নোটিশ পড়া হয়ে গেছে | Unread filter with nothing unread |
| `error.title` | Couldn't load notices | নোটিশ লোড করা যায়নি | error state |
| `error.message` | Check your connection and try again. | আপনার ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন। | error state, when offline |
| `error.retry` | Retry | আবার চেষ্টা করুন | error state button |

"Mark all read" is the longest Bangla string. A shorter option is **সব পড়া হয়েছে**, but it reads more like a status than an action. Tell me which you prefer.

## 2. New strings the next phases need

| key | English | Bangla (draft) | used for |
|---|---|---|---|
| `caught_up.message` | You have no unread notices. | আপনার কোনো অপঠিত নোটিশ নেই। | line under "You're all caught up" |
| `error.message_other` | Something went wrong. Please try again. | কিছু একটা ভুল হয়েছে। আবার চেষ্টা করুন। | error state when the cause is not being offline |
| `language.label` | বাংলা | English | text on the language switch (it names the language you switch **to**) |
| `language.tooltip` | Switch to Bangla | ইংরেজিতে পরিবর্তন করুন | tooltip and screen reader label of the switch |
| `notice.when_today` | Today, {time} | আজ, {time} | card subtitle |
| `notice.when_yesterday` | Yesterday, {time} | গতকাল, {time} | card subtitle |
| `notice.when_date` | {date}, {time} | {date}, {time} | card subtitle for older notices |
| `notice.subtitle` | {when} · {category} | {when} · {category} | card subtitle, as in the wireframe |
| `notice.state_unread` | Unread | অপঠিত | screen reader label of an unread card |
| `notice.state_read` | Read | পঠিত | screen reader label of a read card |
| `notice.hint_open` | Double tap to open | খুলতে দুইবার ট্যাপ করুন | screen reader hint on a closed card |
| `notice.hint_close` | Double tap to close | বন্ধ করতে দুইবার ট্যাপ করুন | screen reader hint on an open card |
| `filter.unread_count` (plural) | one: {} unread notice, other: {} unread notices | {} টি অপঠিত নোটিশ (Bangla has no plural form) | screen reader label of the badge on the Unread chip |
| `loading.semantics` | Loading notices | নোটিশ লোড হচ্ছে | screen reader label of the skeleton list |

## 3. Debug panel (debug builds only, D-03)

The panel never exists in a release build. The rule says no hard-coded user text, so I localise it too. If you would rather keep this developer tool in English only, strike this table.

| key | English | Bangla (draft) |
|---|---|---|
| `debug.title` | Mock API controls | মক এপিআই নিয়ন্ত্রণ |
| `debug.fail_next_load` | Fail the next load | পরের লোড ব্যর্থ করুন |
| `debug.fail_next_save` | Fail the next save | পরের সেভ ব্যর্থ করুন |
| `debug.empty_next_load` | Empty the next load | পরের লোডে খালি তালিকা দিন |

## 4. Two decisions I need from you

1. **Digits and time format.** Notice text from your JSON already uses Bangla digits ("১০টা"). I checked what Flutter's `intl` produces:

   | | English | Bangla |
   |---|---|---|
   | 12-hour time | 2:05 PM | ২:০৫ PM (Bangla digits, English "PM") |
   | 24-hour time | 14:05 | ১৪:০৫ |
   | short date | Dec 9 | ৯ ডিসে |
   | the number 6 | 6 | ৬ |

   My recommendation: **24-hour time in both languages and Bangla digits in Bangla** (time, the Unread badge, dates). It avoids a half-English "PM" in Bangla text and needs no AM/PM wording. The alternative is 12-hour in English only, with Bangla using ১৪:০৫ anyway, which is inconsistent.
2. **Date for older notices.** The mock dates older notices (D-06). Today and yesterday read as words ("Today, 14:05"); older ones show a short date ("Dec 9, 14:05" / "৯ ডিসে, ১৪:০৫"). Say if you would rather show only the time.
