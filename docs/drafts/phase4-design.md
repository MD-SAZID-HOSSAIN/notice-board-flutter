# Phase 4 design: saving, rollback and overlap

**Status: approved by the user on 2026-12-09 with all four recommendations (D-55), and built.** It follows decisions D-11, D-12 and D-13, which are already settled; the points where I need your answer are in section 9.

## 1. The idea in one paragraph

The screen never edits the notice list. It shows the list the server last sent (phase 3's `NoticesController`) with a second, small piece of state laid over it: **which notices this app has marked read, or is marking read right now**. A notice is shown as read if the server says so, or the overlay says so. Opening a card or pressing Mark all read changes the overlay at once, so the card, the Unread filter and the badge update in the same frame. Then the save runs. When it ends, the overlay is corrected: a success makes the read flag permanent, a failure takes back only what that save had changed. Because the list from the server and the overlay are separate, a refresh can replace the list at any moment without losing or undoing anything.

## 2. The state (the overlay)

| Part | Meaning |
|---|---|
| `confirmed` | ids the server has told us are read (by a save that succeeded). Only grows. |
| `inFlight` | the saves running now. Each has a number, a kind (single or bulk) and the ids it covers. A single covers one id. A bulk covers every id in the list that is not in `confirmed` when it starts, including ids whose own single save is still running. |
| `failed` | the ids that ended up unread because a save failed and nothing else covers them. This is the list the snackbar's Retry works on. |
| `bulkFailed` | true if a bulk save failed and its ids are still in `failed`. Decides what Retry sends. |

**A notice is read** if the server list says `isRead`, or it is in `confirmed`, or any save in `inFlight` covers it.

That one rule is why the badge is always right: the badge is the count of notices that are not read by this rule, and every operation only changes the overlay.

The overlay logic is a plain class with no Flutter and no Riverpod (so it can be tested exhaustively), and a thin Riverpod controller runs the saves and calls it.

## 3. What each action does

**Open a card (single save).**
1. The card opens (phase 3 behaviour).
2. If the notice is read by the rule above, or it already has a single save running: nothing more. This is the **double-tap guard**.
3. Otherwise a single save starts: the notice is covered at once (card turns read, badge counts down), then `markRead(id)` is called.
4. Success: the id goes to `confirmed`, and leaves `failed` if it was there.
5. Failure: the save is removed. If something else still covers the id (confirmed, another save in flight), nothing changes. If not, the id goes to `failed` and the card is unread again.

**Mark all read (bulk save).**
1. The button is disabled when nothing is unread, or while a bulk save is already running. This is the **duplicate-bulk guard**.
2. Otherwise a bulk save starts covering every id not in `confirmed`, so every card turns read and the badge goes to zero at once. Then `markAllRead()` is called.
3. Success: all its ids go to `confirmed`; `failed` and `bulkFailed` are cleared of them.
4. Failure: each of its ids that nothing else covers goes to `failed`, and `bulkFailed` is set. Ids that were confirmed meanwhile (a single that succeeded) stay read.

**Retry (the snackbar).** One button for everything in `failed`:
- If `bulkFailed`: one `markAllRead()`, as a normal bulk save. It covers every failed id and everything else unread too.
- Otherwise: one single save per failed id, started together. I do not use read-all here, because it would also mark notices the user never opened and never failed on.
- A second press while it runs finds nothing in `failed` (they are all in flight now) and does nothing.
- If some fail again, only those stay in `failed`, and the same snackbar comes back with the shorter list.

## 4. Overlapping saves

A single save S on notice x is running, and the user presses Mark all read, so a bulk save B starts that also covers x. They end in either order:

| S | B | Result for x | Others |
|---|---|---|---|
| succeeds | succeeds | read | read |
| succeeds | fails | **read** (S confirmed it) | rolled back, in `failed` |
| fails | succeeds | **read** (B confirmed it), no failure shown | read |
| fails | fails | unread, in `failed` (it is rolled back when the last of the two ends) | rolled back |

If S fails **first**, x is still covered by B, so it stays read. It is rolled back only if B then fails too. If B fails first, x is still covered by S the same way. This is the rule "take back only what nothing else covers", applied whenever any save ends.

The opposite order (bulk first, then the user opens a card the bulk already covers): the card is already shown as read. D-12 says the tap still sends its own single save, so that if the bulk fails the tap's save can still succeed. Same four outcomes as above with the roles swapped. (See question 2.)

Two singles on different notices never interact. Two singles on the same notice cannot exist (double-tap guard).

I will test the whole matrix: both start orders, both finish orders, every success/failure combination (16 cases), plus the single-only and bulk-only rows.

## 5. Refresh

The list from the server and the overlay are separate, so a refresh just replaces the list.
- The overlay survives the refresh (it is not rebuilt by it).
- A **stale** answer cannot un-read anything: a notice is read if the new list says so **or** the overlay says so. So a refresh that was asked before a save finished, and answers after, still shows the notice as read.
- A refresh that says a failed notice is read (for example it was read on another device) removes it from `failed`.
- If a refresh fails, phase 3 behaviour stays: list stays, snackbar "Couldn't load notices" with Retry. That is a different snackbar from the save one. If both are needed, the newer one replaces the older (Flutter shows one at a time).
- An open card whose notice turns read keeps showing in Unread until closed (already built in phase 3).

## 6. The snackbar

- One snackbar for all failed saves, with one Retry (D-13). It shows while `failed` is not empty and goes away when `failed` becomes empty (retry succeeded, or the notices were saved some other way: for example the user opened the card again and that save worked).
- It stays until Retry, until it is swiped away, or until it is no longer needed. Swiping it away does not lose anything: the notices are simply unread again, and opening a card or Mark all read tries again.
- Wording: one failed notice says **"Couldn't mark as read"**. Two or more, or a bulk failure, says **"Couldn't mark notices as read"** (draft strings in section 8).
- No raw error is ever shown, and the cause is not kept. Any failure (offline, server, unknown) gives the same friendly message.

## 7. Debug switch, and how it stays out of the screens

It is already built (phases 2 and 3): the domain interface `ApiDebugControls` (screens use it, they never import `data`), the mock's `MockApiControls` that implements it, a debug-build-only override in `main.dart`, and the bug icon with three switches. Phase 4 adds nothing to it except tests that **"Fail the next save"** really makes exactly one save fail, through the panel, and that the next one works. "Fail the next load" and "Empty the next load" keep working for loads. Release builds have no switch.

## 8. New strings (need your review, D-25)

| key | English | Bangla (draft) | used for |
|---|---|---|---|
| `save_failed.message` (exists) | Couldn't mark as read | পঠিত হিসেবে চিহ্নিত করা যায়নি | one notice failed |
| `save_failed.message_many` (new) | Couldn't mark notices as read | নোটিশগুলো পঠিত হিসেবে চিহ্নিত করা যায়নি | two or more failed, or Mark all read failed |
| `save_failed.retry` (exists) | Retry | আবার চেষ্টা করুন | the action |

I will not touch `en.json` or `bn.json` until you approve these.

## 9. Tests I will write

- **The overlay class (no Flutter):** success, failure, retry, double tap, every overlap case (the 16-case matrix), refresh with a stale answer, "failure removes only what it changed".
- **The controller (a repository I can pause and release):** the badge counts down at once, before the save ends; rollback; one snackbar state for several failures; Retry sends one read-all after a bulk failure and one save per id after single failures; a partial failure on Retry keeps the rest; a duplicate Mark all read is ignored; a refresh during a save keeps the notice read.
- **The screen (widget tests):** tap opens the card and the badge drops at once; Unread keeps the open card; failure shows the snackbar with the right wording and the card goes back to unread; Retry works; Mark all read enables and disables correctly; no raw error text; Bangla wording and digits; large text.
- **The debug switch:** through the panel, "Fail the next save" fails one save and the next one succeeds.
- **Restart:** with the real mock and `shared_preferences`' test store, mark a notice read, start the app again from scratch (new provider scope, same store), and it is still read; a save that failed is **not** read after the restart.
- Manual check on your phone afterwards: open a card (stays read after you close the app and reopen); switch on "Fail the next save", open a card, see the rollback and the snackbar, press Retry.

## 10. Questions

1. **Wording** for several or bulk failures: "Couldn't mark notices as read" (section 8), or another wording?
2. **Tapping a card that a running Mark all read already covers:** D-12 sends a single save anyway (more robust, one extra request in a 0.5 s window). Or skip it (simpler)? I recommend keeping D-12.
3. **Snackbar stays until dismissed** (section 6), or disappears after a few seconds?
4. **Mark all read disabled** when there is nothing unread (it looks greyed, like in phase 3)? I recommend yes.

## 11. One limit of the real world

The server's read-all marks *everything* on the server read, including a notice added after the app loaded its list that the user has not seen. With this app's fixed mock data that cannot happen. A real API would need to take the ids to mark. I am noting it for the README, not building anything for it.
