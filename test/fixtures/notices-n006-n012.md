# Draft: the 7 new notices (n_006 to n_012)

**Status: approved as written by the user on 2026-12-09 (D-25), and added to `assets/data/notices.json`.** A test (`seed_asset_test.dart`) compares the asset with the tables below, so if you change a word here, change it in the asset too, or the test fails.

All data is fictional. The Bangla is my draft; please check wording and numerals. The mix is chosen so that, with the 5 given notices, there are 4 exams, 4 classes and 4 general notices (useful for the phase 5 chips), and 6 unread / 6 read at the start (so the badge shows 6).

| id | category | published_at | is_read |
|---|---|---|---|
| n_006 | exams | 08:30:00 | false |
| n_007 | classes | 10:15:00 | false |
| n_008 | general | 13:20:00 | true |
| n_009 | exams | 14:05:00 | false |
| n_010 | classes | 15:40:00 | true |
| n_011 | general | 16:50:00 | false |
| n_012 | exams | 18:10:00 | true |

## English

| id | title_en | body_en |
|---|---|---|
| n_006 | Result published | Model Test 1 results are on the notice board. Collect your answer sheets from the office. |
| n_007 | Science lab on Thursday | Thursday's Science class will be held in the lab. Please bring your lab notebook. |
| n_008 | Library hours extended | The library will stay open until 6 PM during exam week. |
| n_009 | Exam routine posted | The final exam routine is now on the notice board. Check your dates and rooms carefully. |
| n_010 | Extra Physics class | An extra Physics class will run on Saturday from 10 AM to 11:30 AM for Class 10. |
| n_011 | Sports day registration | Register for Sports Day with your class teacher by Wednesday. Parents are welcome to attend and cheer for their children on the day. |
| n_012 | Practical exam schedule | Practical exams for Chemistry and Biology begin next Monday. Bring your admit card and lab coat. |

## Bangla (draft)

| id | title_bn | body_bn |
|---|---|---|
| n_006 | ফলাফল প্রকাশিত | মডেল টেস্ট ১-এর ফলাফল নোটিশ বোর্ডে দেওয়া হয়েছে। উত্তরপত্র অফিস থেকে সংগ্রহ করুন। |
| n_007 | বৃহস্পতিবার বিজ্ঞান ল্যাব | বৃহস্পতিবারের বিজ্ঞান ক্লাস ল্যাবে হবে। অনুগ্রহ করে ল্যাব খাতা সাথে আনুন। |
| n_008 | লাইব্রেরির সময় বাড়ানো হয়েছে | পরীক্ষার সপ্তাহে লাইব্রেরি সন্ধ্যা ৬টা পর্যন্ত খোলা থাকবে। |
| n_009 | পরীক্ষার রুটিন প্রকাশিত | চূড়ান্ত পরীক্ষার রুটিন নোটিশ বোর্ডে দেওয়া হয়েছে। তারিখ ও কক্ষ ভালোভাবে দেখে নিন। |
| n_010 | অতিরিক্ত পদার্থবিজ্ঞান ক্লাস | দশম শ্রেণির জন্য শনিবার সকাল ১০টা থেকে ১১টা ৩০ মিনিট পর্যন্ত অতিরিক্ত পদার্থবিজ্ঞান ক্লাস হবে। |
| n_011 | ক্রীড়া দিবসের নিবন্ধন | বুধবারের মধ্যে ক্লাস শিক্ষকের কাছে ক্রীড়া দিবসের জন্য নাম লেখান। অভিভাবকরা সেদিন উপস্থিত থেকে সন্তানদের উৎসাহ দিতে পারেন। |
| n_012 | ব্যবহারিক পরীক্ষার সময়সূচি | রসায়ন ও জীববিজ্ঞানের ব্যবহারিক পরীক্ষা আগামী সোমবার শুরু হবে। প্রবেশপত্র ও ল্যাব কোট সাথে আনুন। |

Notes for review:

- n_011 has a longer body on purpose, to exercise wrapping and large text.
- Only n_001 to n_005 are the brief's records; their text and flags are not touched.
