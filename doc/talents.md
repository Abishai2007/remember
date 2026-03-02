# Talents

## Previous System

- Scores can be edited for 9 days. Then they are merged to 'total' scores per day, and a potential
  streak is merged to a historical 'days' record with the date of the end of the streak.
- The 'days' record is a rolling summary: during merge, old 'days' records are deleted and recreated
  near the current date with the full historical streak count (if streak > 9). This allows streaks
  of any length, since `getStreak` hits the 'days' record before reaching old 'total' scores.
- 'total' scores are purged after 120 days by `obsoleteScoreKeys`, except on high score days.
- Any gap breaks the streak.

## Talent Meaning

- The name refers to the parable of the talents (Matthew 25:14-30)
- A talent is earned after 6 consecutive active days (no bridged days in between) of reviews.
- A user cannot have more than 7 talents at any point in time.
- A talent is automatically used to bridge a day without reviews.
- The 6-day earning counter resets to 0 whenever a talent is earned or spent (bridge used).
  The next earning period starts the day after the reset event.
- If a bridge day falls mid-earning-cycle (e.g. counter=3), the talent is spent and the
  counter resets to 0. The 6 consecutive days must be uninterrupted.

## Talent Scores

- The `talents.change` field uses **combined encoding** to store streak days, talent count, and the
  6-day earning counter: `change = days * 100 + talents * 10 + counter`.
    - `days` = number of **active (review) days** in the streak, excluding bridged rest days.
    - Example: `12943` → 129 active days, 4 talents, counter 3.
    - Minimum for a meaningful anchor: `10` (0 days, 1 talent, 0 counter) in practice.
    - Legacy format (0–9): auto-detected as raw talent count capped at 7, counter assumed 0.
    - `counter` range is 0–5: number of consecutive active days completed in the current
      earning cycle. When counter reaches 5, the next active day earns a talent and resets
      counter to 0. talents=7 → counter stays 0 (cap reached).
- Standalone `days` anchors (`vkeyDays`) are used for historical broken streak milestones.
  During migration (before the first merge on new code), a legacy `days` anchor may also seed
  the current active streak via the legacy path; after migration it is replaced by a combined
  anchor.
- The combined anchor captures the walk state (days, talents, counter) at pruneDate during
  `getStreak`, allowing `mergeScores` to create the anchor without a separate talent walk. E.g.
    - before merge: AAAAAARAAAAAAAA|AAAARR
    - after merge: talents=1412 (days=14, talents=1 (remaining), counter=2)|AAAARR

**Invariants**:
- `getStreak(allRawScores) == getStreak(merged + recentRawScores)` must hold for any
  sequence of active/rest days, regardless of where the merge boundary falls.
- `getStreak(allRawScores).bridgedDates == getStreak(merged + recentRawScores).bridgedDates`
  — the same invariant applies to bridged day detection, since bridged dates are computed
  during the same forward walk.

### Combined encoding (talents.change)

The streak state is stored in a single `talents.change` value:

- **Encode**: `days * 100 + talents * 10 + counter` → e.g. 12943, 5030, 200.
- **Decode**: if `change < 10`, legacy format `(days: 0, talents: min(change, 7), counter: 0)`;
  otherwise `(days: change ~/ 100, talents: (change % 100) ~/ 10, counter: change % 10)`.
- Values ≥ 10 are combined format; values 0–9 are legacy.
- The legacy format (0–7) was used in pre-talent builds. The offset encoding (100–175) was
  never published and doesn't exist in production data.

### Forward Walk Starting Points

`getStreak` performs a single forward walk that returns streak value, talents, bridged dates,
broken streaks, and anchor snapshot as `StreakResult`. There is no backward scan.
Starting points:

1. Combined 'talents' anchor exists → walk from `anchor.date + 1`, seeded with decoded state.
2. No talents anchor, but a consecutive streak (no gaps, since no talents are available to
   bridge) of active dates reaches boundary (pruneDate if set, otherwise today-55) → walk
   from the beginning of that streak. Found by checking sorted active dates for consecutive
   days back from boundary (simple date arithmetic, not a gap-tolerant scan).
3. No talents anchor, no consecutive streak reaching boundary → walk from boundary.

### Streak Indicators

- Shown on score screen's calendar view and on DUE box.
- Method: `getStreak()` does a forward walk seeded by the combined anchor, returning the
  current streak length and talent state.

### Talent Icons

- The score screen's calendar view marks bridged (rest) days with crown icons.
- Uses `getStreak().bridgedDates` — bridged days are recorded during the same forward walk
  that computes the streak. No separate walk needed.

### Streak Milestones

- Every streak (broken or current) has a 'days' anchor with its last day as its date.
- Anchor value = number of active days within this streak.
- The first new score of today (successful review) creates a new anchor (today = last day of the
  current streak) and removes all previous 'days' anchors whose date falls within the current
  streak's date range (`today - streakValue - talentCap` to `today`). Both changes can be
  undone (Undo entries).
- The scores screen's streak milestones list retrieves all 'days' scores and presents the 7 longest.
- method: streakMilestones() (uses getStreak for live + broken streak data)

## Data Normalization

### Anchor reading in getStreak

`getStreak()` has three paths (no backward scan in any path):

**Combined anchor path** (talents.change ≥ 10):

1. Decode the combined anchor: `(days, talents, counter)`.
2. Seed directly: `streakValue = days`, `talents = decoded.talents`, `counter = decoded.counter`.
3. Walk forward from `anchor.date + 1` to `lastDate`.

**Legacy days anchor path** (days anchor with change > 0, no combined talents anchor):

1. Connectivity: `activeDates.contains(anchor.date)` — connected anchors always have a
   total at their date; stale anchors do not.
2. Stale check: `anchor.change > visibleAll` (visible active dates from boundary to today).
   An outdated mid-streak checkpoint has change ≤ visible activity and would incorrectly
   narrow the walk.
3. If connected and not stale: `walkStart = anchor.date`. Compute `prunedDays =
   anchor.change - visibleStreakDates` (active dates in `[walkStart, today)`). If
   `prunedDays > 0`, seed `streakValue` and derive talents from prunedDays.
4. If disconnected or stale: fall through to no-anchor path.

**No anchor path**:

1. Check if a consecutive streak (no gaps) of active dates reaches boundary
   (pruneDate if set, otherwise today-55). If so, walk from the beginning of that streak
   (those pre-boundary days earn talents).
2. Otherwise walk from boundary.

All paths capture a **snapshot** of `(days, talents, counter)` at `pruneDate` during the walk,
enabling `mergeScores` to create the combined anchor without a separate talent walk.

**Pre-walk snapshot adjustment**: When `pruneDate` falls before the walk start (e.g. legacy
anchor is after pruneDate), the seed's `days` is relative to the anchor, not pruneDate. The
fix subtracts the calendar gap: `adjDays = max(0, seedDays - (anchorDate.diff(pruneDate)))`.
Talents and counter are recomputed from `adjDays` (as if the streak were purely consecutive),
ensuring the snapshot is self-consistent and relative to `pruneDate`.

**Snapshot and breaks**: The snapshot is always preserved, even if the streak breaks after
pruneDate during the walk. The walk from the anchor correctly handles any subsequent breaks
(resetting counters, recording brokenStreaks). The anchor preserves earning history from before
the visible window — without it, pruned days that contributed to talent earning would be lost,
causing crowns to disappear from bridged rest days.

### Days lifecycle during merge

- **Current streak anchors**: All `days` records within the current streak range
  (`today - streakValue - talentCap`) are deleted. Historical milestones (outside this range)
  are preserved, capped at 7 records.
- **Combined anchor**: If `anchorSnapshot` from `getStreak` is non-null and encodes to ≥ 10,
  a combined anchor (`vkeyTalents`) is created at `pruneDate` with the encoded value. This
  replaces both old separate `days` and `talents` anchors for the active streak. The snapshot
  is null when it captures `(0,0,0)` at pruneDate (encoding 0 < 10, meaning no streak state
  at pruneDate).
- **Broken streak milestones**: `getStreak` reports `brokenStreaks` found during the forward walk.
  Each is anchored as a standalone `days` record (if not already anchored).
- **Streak broke**: Previous `days` records stay as historical milestones.

### vkeyTotal pruning

Old `vkeyTotal` records beyond the visible window (49 days + 6-day margin = 55 days) are marked
as deleted during merge, **except** dates in the top-7 high scores (preserved for the high scores
display). The combined anchor recovers the pruned streak data when present.
During the anchor-less window (see above), totals within the visible window provide sufficient
data for correct streak calculation.

### obsoleteScoreKeys protection

Anchor vkeys (`days`, `talents`) are excluded from the 120-day `obsoleteScoreKeys` pruning.
Historical `days` records survive indefinitely for milestone features.

## Central vkey Constants

Special vkeys (non-activity score types) are categorized via three constant sets in `ScoreUtil`:

- `specialVkeys = {days, total, talents}` — master set of ALL non-activity vkeys.
- `anchorVkeys = {days, talents}` — skipped in aggregation (`scoreDays`) and active date detection.
- `preservedOnMerge = {total, days}` — not deleted with old individual scores during merge.
  'days' survives for historical milestone records. 'talents' is deleted and recreated each
  merge cycle (when anchor creation succeeds; see "Anchor-less window" above).

A safety test enforces `anchorVkeys ∪ preservedOnMerge == specialVkeys`. This creates a forced
decision chain when adding a new special vkey:

1. Add to `specialVkeys` → existing `specialVkeys.contains()` checks auto-exclude it.
2. Forget to add to `anchorVkeys` or `preservedOnMerge` → test fails.
3. Developer must decide which subset(s) it belongs to.

## Migration

### From pre-6.8.2 (no talent system)

Data created before v6.8.5+1679 (#659) has no 'talents' records. The new system must handle this:

- **'days' values are compatible.** On pre-talent versions, all streak days were consecutive active
  days
  (gaps were impossible), so the 'days' change value already equals the active day count.
- **Talents are derivable from legacy 'days'.** Since all merged days were consecutive,
  `talents = min(days.change ~/ 6, 7)` and `counter = 0` (let the walk recalculate).
- **Missing 'talents' must not be treated as 0 talents.** If `getStreak` assumes 0 talents
  when 'talents' is absent, a user with a 200-day streak would appear to have 0 talents.
  This could cause a valid streak to show as broken if there's a gap to today.
- **First merge creates the combined anchor.** The initial merge on the new system is the
  migration point: `getStreak` uses the legacy path, captures the snapshot at pruneDate,
  and `mergeScores` writes the combined anchor.

### From legacy talents (separate days + talents < 10)

Data from builds 1679–1689 has separate `days` and `talents` anchors with legacy encoding (0–9).
The legacy `talents` anchor is no longer used for seeding; only the `days` anchor matters.
The `days` anchor is within the visible window (placed during a recent merge), so the legacy
days anchor path seeds from it directly.

- **First merge on new code**: `getStreak` enters the legacy days anchor path (no combined
  anchor exists), seeds from the `days` anchor with derived talents, captures the snapshot at
  pruneDate, and `mergeScores` writes a combined anchor. Old `days` anchors within the streak
  range are deleted.
- **Next merge onwards**: `getStreak` uses the combined anchor path (≥ 10), seeding directly.

## Diagrams

- [get_streak.puml](get_streak.puml) — `getStreak` calculation flow (dual-path: combined anchor vs
  legacy, forward walk, snapshot capture)
- [merge_scores.puml](merge_scores.puml) — `mergeScores` flow (score aggregation, combined anchor
  creation, broken streak milestones)
- [score_lifecycle.puml](score_lifecycle.puml) — Score data lifecycle (individual scores → combined
  anchor at pruneDate → pruning)

## Test Cases

Pattern notation: `A`=active day, `R`=rest day, read left→right = oldest→newest.
Talents are earned/spent sequentially: 6 consecutive A → earn 1; R → spend 1 and reset counter.

### getStreak — basic (no gaps)

- no scores → null
- A → streak 1, 0 talents
- AAAAA → streak 5, 0 talents
- AAAAAA → streak 6, 1 talent
- AAAAAAAAAAA → streak 11, 1 talent (6→earn, 5 in new period)
- AAAAAAAAAAAA → streak 12, 2 talents (6→earn, 6→earn)
- 42×A → streak 42, 7 talents (cap reached)
- 48×A → streak 48, 7 talents (still capped at 7)

### getStreak — gap bridging (consecutive model)

- AAAAAA·R·A → streak 7, 0 talents (earn 1, spend 1, counter resets)
- AAAAAA·R·AAAAAA → streak 12, 1 talent (earn 1, spend 1, earn 1)
- AAAAAAAAAAAA·R·A → streak 13, 1 talent (earn 2, spend 1)
- AAAAAAAAAAAA·R·AAAAAA → streak 18, 2 talents (earn 2, spend 1, earn 1)
- AAAAAAA·R·A → streak 8, 0 talents (earn 1 at day 6, +1 extra, spend on R)
- AAAAAAAAAAAA·RR·A → streak 13, 0 talents (earn 2, spend 2)
- AAAAAA·R·AAAAAA·R·A → streak 13, 0 talents (earn 1, spend 1, earn 1, spend 1)
- 36×A·R·R·R·R·R·R·A → streak 37, 0 talents (earn 6, spend 6 on 6 rest days)

### getStreak — streak truncation (insufficient talents)

- AAAAA·R·AAAAAA → streak 6, 1 talent (5<6, no talent before gap → break; streak starts from last 6)
- AAA·R·AAA·R·AAAAAA → streak 6, 1 talent (both early gaps unbridgeable → streak is last 6)
- AAAAAA·RR·A → streak 1, 0 talents (earn 1, spend on first R, no talent for second R → break)
- AAAAAA·R·AAAAA·R·AAAAAA → streak 6, 1 talent (earn 1, spend, 5<6 no earn, break; last 6)
- AAAAA·R·A → streak 1, 0 talents (5<6, break at R; only last day)
- A·R·A·R·A·R·AAAAAA → streak 6, 1 talent (all early gaps unbridgeable)

### getStreak — gap to today

- AAAAAA, last score yesterday → streak 6, 1 talent (no gap to today)
- AAAAAA, last score 2 days ago → streak 6, 0 talents (1 gap day to today, spend 1)
- AAAAA, last score 2 days ago → value=0 (0 talents, can't bridge gap to today)
- AAAAAAAAAAAA, last score 3 days ago → streak 12, 0 talents (earn 2, spend 2 gap days)
- AAAAAA, last score 9 days ago → value=0 (walk runs, trailing gap unbridgeable)

### getStreak — dead streak preservation

When the streak is dead (can't bridge to today), `getStreak` returns `value=0` with
preserved `bridgedDates` and `brokenStreaks` instead of `null`. This allows the calendar
to show crown icons for historical rest days and `streakMilestones` to use accurate
broken streak data instead of crude cluster reconstruction.

- AAAAAARA, last score 2 days ago → value=0, bridgedDates contains the R date,
  brokenStreaks=[(lastDate, 7)] (walk bridges R, trailing gap kills streak)
- AAA\_AAA, last score 3 days ago → value=0, brokenStreaks=[(d-5, 3), (d-2, 3)]
- A, last score 2 days ago → value=0, brokenStreaks=[(d-2, 1)]
- AAAAAA, last score 9 days ago → value=0 (no early exit; walk runs and trailing gap
  is unbridgeable)

### getStreak — hard limits

- 42×A + 8 consecutive rest → always breaks (max 7 talents, 8th rest is unbridgeable;
  the >7 consecutive rest limit is a scan optimization of this fact)
- 48×A, last score 9+ days ago → value=0 (walk runs, trailing gap unbridgeable)

### getStreak — anchor reading (legacy days anchor)

- days(30) at t-3, total at t-3, total at t-2, activity at t-1 and t-0 → streak 31, 5 talents
  (prunedDays=27, derive 4t c=3; walk 4 days from anchor.date, counter 3→6 earn t=5)
- days(15) at t-1, total at t-1, activity at t-0 → streak 16, 2 talents
  (prunedDays=14, derive 2t c=2; walk 2 days from anchor.date, counter 2→4)
- days(12) at t-8, total at t-8, 6-day gap, activity at t-1 and t-0 → streak 2, 0 talents
  (anchor within window, seed 1 talent; walk hits 6-day gap → streak breaks, resets to 2)
- anchor outside visible window → ignored, falls through to no-anchor path
- anchor-only scores (no activity) → null

### getStreak — disconnected days anchor (broken streak milestone)

- days(1) + total at t-11, activity at t-0 → streak 1, 0 talents
  (anchor outside visible window → ignored; no-anchor path, only recent activity)
- days(5) + total at t-20, activity at t-2..t-0 → streak 3, 0 talents
  (anchor outside visible window → ignored; no-anchor path, only recent activity)

### getStreak — combined anchor

- Combined anchor encodeCombined(50, 3, 0) at t-6, 6 active t-5..t-0 → streak 56, 4 talents
  (seed days=50, talents=3, counter=0; walk 6 active → earn at day 6, t=4)
- Combined anchor encodeCombined(100, 3, 2) at pruneDate, totals + recent → streak 155, 7 talents
  (seed days=100, walk 55 active → earn to cap)
- Combined anchor encodeCombined(50, 2, 0) at t-20, activity + rest + activity → streak 69, 4
  talents
  (seed days=50, walk 6 active, rest (bridge), 13 active → earn/spend)
- Combined anchor encodeCombined(20, 2, 3), 8 active → streak 28, 3 talents
  (seed counter=3, walk counter 3→6 at day 3 → earn)

### getStreak — anchor seeding (no double-counting)

- Combined anchor at pruneDate(t-55), totals t-54..t-10, activity t-9..t-0 → streak 155, 7t
  (seed from anchor, walk forward 55 active → earns to cap)
- Combined anchor at t-20, totals t-19..t-14, rest t-13, activity t-12..t-0 → streak 69, 4t
  (seed from anchor, walk forward: 6+rest+13 = 19 active + 1 bridged)

### getStreak — migration (legacy days anchor, no talents anchor)

- 'days'(30) + total at anchor date, adjacent to AAAAAA → streak 36, 6 talents
  (anchor within window, seed: derive 30~/6=5 talents, counter=0; walk 6 → earn 1)
- 'days'(21) + total at anchor date, adjacent to AAA → streak 24, 3 talents
  (seed: derive 21~/6=3, counter=0; walk 3 → counter=3, no earn)
- 'days'(21) + total at anchor date, gap to today of 1 day → streak 21, 2 talents
  (seed: derive 3 talents, spend 1 on trailing gap → 2 remaining)
- 'days'(5) + total at anchor date, gap to today of 1 day → value=0
  (seed: derive 0 talents from 5 days, can't bridge gap)
- 'days'(42) + total at anchor date, adjacent to A → streak 43, 7 talents
  (seed: derive 7 capped, counter=0; walk 1 → counter=1; still 7)
- 'days'(625) + total at anchor date, 63 continuous days after → streak 626, 7 talents
  (anchor within window, seed days=625 derive 7t; walk 63 active days)
- no 'days', no 'talents', AAAAAA in unmerged window → streak 6, 1 talent (fresh start)

### getStreak — edge cases

- all scores deleted → null
- multiple scores on same day → counted as 1 active day
- last score was yesterday → streak still valid (gap to today = 0)
- last score 2 days ago, 0 talents → value=0

### mergeScores — combined anchor

- merge creates combined anchor at pruneDate when streak crosses prune barrier
- long streak (70+ days) creates combined anchor with encoded value ≥ 10
- combined anchor decoded has days > 0, talents count, and counter
- short streak within visible window: broken streak anchored (the old block gets a days anchor)
- streak with breaks after pruneDate: anchor still created (walk from anchor handles breaks correctly)

### mergeScores — days lifecycle

- streak continues: all days anchors within streak range deleted; historical milestones
  (outside range) preserved, capped at 7 records; combined anchor at pruneDate replaces
  separate days+talents for the current streak
- streak broke: old days records preserved as historical milestones, no new days created
- broken streaks discovered during walk get standalone days anchors

### mergeScores — vkeyTotal pruning

- totals older than 55 days marked deleted during merge (top-7 high-score dates exempt)
- recent totals within the window are preserved
- combined anchor recovers streak data from pruned totals via anchor reading in `getStreak`

### Merge invariant: getStreak(raw) == getStreak(merged + recent)

For each pattern, compute getStreak on full raw scores, then merge scores older than 9 days,
then compute getStreak on the merged + remaining scores. Results must be identical.

- AAAAAAAAAAAA·R·AAA|AAAAAA (merge boundary at |)
- AAAAAA·R·AAAA|AAAAA
- AAAAA·R·AAAA|AAAAA (gap before enough consecutive days)
- 48×A with merge at day 39
- AAAAAA·RR·A (break in merged region)
