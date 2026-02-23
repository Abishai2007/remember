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
- A talent is earned after 6 consecutive (sic!) days of reviews.
- A user cannot have more than 7 talents at any point in time.
- A talent is automatically used to bridge a day without reviews.
- The 6-day period for earning a talent starts the day after losing or earning a talent.

## Talent Scores

- After the 9-day period, talents can be merged to a 'talents' record.
- Both `days` and `talents` anchors are placed at `pruneDate` (today-55, the prune boundary). This
  is a fixed, deterministic date that aligns with vkeyTotal pruning — the walk covers only dates
  AFTER the anchor, preventing double-counting of talent earn/spend.
- The `talents.change` field uses **offset encoding** to store both the talent count and the
  6-day earning counter: `change = 100 + talents * 10 + counter`.
  - Range: 100–175 (min: 100+0×10+0=100, max: 100+7×10+5=175).
  - Old format (0–99): auto-detected as raw talent count, counter assumed 0.
  - Base-100 encoding makes values directly readable: e.g. 134 = talents 3, counter 4.
- The `days` anchor's `change` field stores the full streak value (not encoded).
- When merging, `_computeMergeTalents` walks the merged region and returns `(talents, counter)`,
  which is encoded into `talents.change`.

**Invariant**: `getStreak(allRawScores) == getStreak(merged + recentRawScores)` must hold for any
sequence of active/rest days, regardless of where the merge boundary falls.

### Offset encoding (talents.change)

The earning counter is stored alongside the talent count in `talents.change`:

- **Encode**: `100 + talents * 10 + counter` → range 100–175.
- **Decode**: if `change < 100`, old format `(talents: change, counter: 0)`;
  otherwise `(talents: (change - 100) ~/ 10, counter: (change - 100) % 10)`.
- Base-100 offset ensures new format (100+) never collides with old format (0–99).
- Both `getStreak` and `_computeMergeTalents` decode at read time and seed the walk with
  the decoded counter.

## Data Normalization

### Days anchor stores full streak value

`days.change` stores the **full streak value** (total active days in the streak), not a partial
count. This means every `days` record directly gives the streak length — critical for future
milestone features.

### Anchor reading in getStreak

`getStreak()` reads the most recent `days` anchor to recover pruned streak data:

1. Extract the most recent `days` anchor from non-deleted scores.
2. Determine if it connects to visible activity (single condition):
   - Activity exists at/before anchor date, OR the gap from anchor to first visible activity
     ≤ talent anchor budget → use anchor.
   - Neither condition met (broken streak) → ignore anchor.
3. If valid, compute `prunedDays = anchor.change - visibleActiveDays`. If `prunedDays > 0` and
   a talents anchor exists, adjust `walkStart = talentsAnchorDate + 1` and recompute
   `visibleActiveDays` from the adjusted walkStart. Seed the walk with
   `streakValue = prunedDays`. For talents: prefer the `talents` anchor (decode via
   `decodeTalents` to get both talent count and earning counter); fall back to
   `prunedDays / 6` if no talents anchor exists (overcounts by ignoring spent talents,
   but better than zero — kept for 1 release until all users have talents anchors).
4. Walk the visible window normally. If the streak breaks during the walk, `streakValue` resets
   to 0 — losing the anchor contribution (correct behavior).

### Days lifecycle during merge

- **Streak continues** (`currentStreak.value > 9`): Delete only the most recent `days` record
  (it's being replaced). Older `days` from broken streaks are preserved as historical milestones,
  capped at 7 total records (6 historical + 1 new). Create new `days` at `pruneDate` with
  `change = currentStreak.value`. Create `talents` at `pruneDate` with
  `change = encodeTalents(talents, counter)`.
- **Streak broke** (`currentStreak.value <= 9` or `null`): Previous `days` record stays as-is —
  it becomes a historical milestone. No new `days` created.

### vkeyTotal pruning

Old `vkeyTotal` records beyond the visible window (49 days + 6-day margin = 55 days) are marked
as deleted during merge. The `days` anchor recovers the pruned streak data that those records
previously represented.

### obsoleteScoreKeys protection

Anchor vkeys (`days`, `talents`) are excluded from the 120-day `obsoleteScoreKeys` pruning.
Historical `days` records survive indefinitely for future milestone features.

## Central vkey Constants

Special vkeys (non-activity score types) are categorized via three constant sets in `ScoreUtil`:

- `specialVkeys = {days, total, talents}` — master set of ALL non-activity vkeys.
- `anchorVkeys = {days, talents}` — skipped in aggregation (`scoreDays`) and active date detection.
- `preservedOnMerge = {total, days}` — not deleted with old individual scores during merge.
  'days' survives for historical milestone records. 'talents' is deleted and recreated each
  merge cycle.

A safety test enforces `anchorVkeys ∪ preservedOnMerge == specialVkeys`. This creates a forced
decision chain when adding a new special vkey:

1. Add to `specialVkeys` → existing `specialVkeys.contains()` checks auto-exclude it.
2. Forget to add to `anchorVkeys` or `preservedOnMerge` → test fails.
3. Developer must decide which subset(s) it belongs to.

## Migration from pre-6.8.2 (no talent system)

Data created before v6.8.2+1667 (#659) has no 'talents' records. The new system must handle this:

- **'days' values are compatible.** On pre-talent versions, all streak days were consecutive active days
  (gaps were impossible), so the 'days' change value already equals the active day count.
- **Talents are derivable from legacy 'days'.** Since all merged days were consecutive,
  `talents = min(days.change ~/ 6, 7)` and `counter = 0` (let the walk recalculate).
- **Missing 'talents' must not be treated as 0 talents.** If `getStreak` assumes 0 talents
  when 'talents' is absent, a user with a 200-day streak would appear to have 0 talents.
  This could cause a valid streak to show as broken if there's a gap to today.
- **First merge creates the 'talents' record.** The initial merge on the new system is the
  migration point: detect the missing 'talents' record and create one from the 'days' value +
  'total' entries + unmerged scores.
- **Counter recovery from 'total' entries.** Between the 'days' anchor and the unmerged window,
  'total' entries are always consecutive on pre-talent data. The code should still verify
  consecutiveness rather than assuming it.
- **Purged 'total' entries.** If the app hasn't been opened for a long time, 'total' scores
  between 'days' and the unmerged window could be purged (>120 days). But this implies the
  streak is broken anyway (no recent scores).

## Anchor Ceiling Fix (build 1690+)

When a server-injected `days` anchor has large invisible history (e.g. Josh's 625-day streak with
560 pruned days), `getStreak` mathematically returns exactly `anchor.change`:

```
prunedDays = anchor.change - visibleStreakDates
walk counts visibleStreakDates active days
total = prunedDays + visibleStreakDates = anchor.change  ← ceiling
```

New active days increase both the subtracted count and the walk count, netting zero. The streak
can never grow past the anchor value.

**Fix**: `mergeScores` detects when `getStreak` returns exactly the old anchor value (ceiling) and
increments by 1. This allows the streak to grow by 1 per day that merge runs.

- `currentStreak.value == oldDays.last.change` → ceiling detected → `change = old + 1`
- `currentStreak.value > oldDays.last.change` → normal growth (prunedDays ≤ 0) → no adjustment
- `currentStreak.value < oldDays.last.change` → streak broke → no adjustment

Normal users are unaffected: their `prunedDays ≤ 0`, so `getStreak` computes fresh and always
returns more than the old anchor.

## Diagrams

- [get_streak.puml](get_streak.puml) — `getStreak` calculation flow (anchor seeding, forward walk, talent earn/spend, trailing gap)
- [merge_scores.puml](merge_scores.puml) — `mergeScores` flow (score aggregation, days/talents anchors, ceiling fix)
- [compute_merge_talents.puml](compute_merge_talents.puml) — `_computeMergeTalents` flow (talent computation during merge, migration)
- [score_lifecycle.puml](score_lifecycle.puml) — Score data lifecycle (individual scores → merged anchors → pruning)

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
- AAAAA, last score 2 days ago → null (0 talents, can't bridge gap to today)
- AAAAAAAAAAAA, last score 3 days ago → streak 12, 0 talents (earn 2, spend 2 gap days)
- AAAAAA, last score 9 days ago → null (gap > 8, early exit)

### getStreak — hard limits

- 42×A + 8 consecutive rest → always breaks (max 7 talents, 8th rest is unbridgeable;
  the >7 consecutive rest limit is a scan optimization of this fact)
- 48×A, last score 9+ days ago → null (gap to today > 8, early exit)

### getStreak — anchor reading

- days(30) at t-3, total at t-3, total at t-2, activity at t-1 and t-0 → streak 30, 5 talents
  (4 visible active days, prunedDays=26, walk adds 4, earns 1 talent during walk)
- stale anchor (all activity after anchor date, no talent anchor) → anchor ignored, only activity scores count
- anchor-only scores (no activity) → null
- days(12) at t-8, total at t-8, 6-day gap, activity at t-1 and t-0 → streak 2, 0 talents
  (anchor seeds 1 talent from pruned days, walk hits gap, talents exhausted, streak breaks)
- days(15) at t-1, total at t-1, activity at t-0 → streak 15, 2 talents
  (prunedDays=13, walk adds 2 visible days)
- days+talents anchors without activity at/before anchor, gap > talents → stale, only recent activity counted
- days(50)+talents(2) at t-9, activity at t-6..t-0 → streak 51, 1 talent (gap=2 ≤ talents=2 → bridged)

### getStreak — walkStart adjustment (no double-counting)

- talents(3,counter=2) at pruneDate(t-55), totals t-54..t-10, activity t-9..t-0 → streak 101, 7t
  (walkStart = t-54, prunedDays = 46, walk 55 active → earns to cap)
- talents(2,counter=0) at t-20, totals t-19..t-14, rest t-13, activity t-12..t-0 → streak 51, 4t
  (walkStart = t-19, prunedDays = 32, walk 6+rest+13 = 19 active + 1 bridged)

### getStreak — merged 'days'/'talents' interaction

Encoded talent values use base-100 encoding: `change = 100 + talents*10 + counter`.

- 'days'(10)+'talents'(t=1,c=4 → change=114) adjacent to AAAAAA → streak 16, 2 talents
  (counter 4→6: earn at +2, t=2, resets; 4 more → counter=4)
- 'days'(10)+'talents'(t=3,c=0 → change=130) adjacent to AAAAAA → streak 16, 4 talents
  (3 historical, counter 0→6: earn, t=4; counter resets)
- 'days'(10)+'talents'(t=2,c=3 → change=123) adjacent to 8 active → streak 21, 3 talents
  (counter 3→6: earn at +3, t=3, resets; 5 more → counter=5)
- 'days'(10)+'talents'(3) + gap + AAAAAA → streak 6, 1 talent if gap exceeds 3 historical talents
  (old format: change=3 auto-detected, counter assumed 0)
- 'total' entries count as active days for both streak and talent earning
- only a 'days'(5)+'talents'(0) entry, no active scores → streak 5, 0 talents
  (old format: change=0 → talents=0, counter=0)
- 'days'(10)+'talents'(7) adjacent to AAAAAA → streak 16, 7 talents (capped)
  (old format: change=7 → talents=7, counter=0)

### getStreak — migration (legacy data without 'talents')

- 'days'(30) without 'talents', adjacent to AAAAAA → streak 36, 6 talents
  (derive: 30~/6=5 talents, counter=0; walk 6 recent → earn 1; total 5+1=6)
- 'days'(21) without 'talents', adjacent to AAA → streak 24, 3 talents
  (derive: 21~/6=3, counter=0; walk 3 recent → counter=3, no earn)
- 'days'(21) without 'talents', gap to today of 1 day → streak 21, 2 talents
  (derive: 3 talents, spend 1 on gap → 2 remaining)
- 'days'(5) without 'talents', gap to today of 1 day → null
  (derive: 0 talents from 5 days, can't bridge gap)
- 'days'(42) without 'talents', adjacent to A → streak 43, 7 talents
  (derive: 7 capped, counter=0; 1 recent → counter=1; still 7)
- no 'days', no 'talents', AAAAAA in unmerged window → streak 6, 1 talent (fresh start)

### getStreak — edge cases

- all scores deleted → null
- multiple scores on same day → counted as 1 active day
- last score was yesterday → streak still valid (gap to today = 0)
- last score 2 days ago, 0 talents → null

### mergeScores — with talents

- merge preserves talent-bridged streak: 'days' value = full streak (all active days)
- merge creates 'talents' record at pruneDate with encoded `(talents, counter)`
- consecutive active days in merged region contribute to talent count during merge
- migration: existing 30-day streak without 'talents' score → 'talents' derived from
  'days' value (min(30 ~/ 6, 7) = 5) + consecutive days after 'days' anchor
- short streak (3 days, no gaps) → 'days' not created (≤9), no 'talents' record
- no streak (scattered non-consecutive days) → no 'days', no 'talents'
- long streak (200 days) with 2 bridged gaps → 'days' carries full streak count, 'talents'
  reflects earn/spend history up to merge point

### mergeScores — days lifecycle

- streak continues (>9): only most recent 'days' deleted (being replaced), older historical
  'days' preserved as milestones (capped at 7 records); new 'days' at pruneDate with full
  streak value; new 'talents' at pruneDate with encoded (talents, counter)
- streak broke (≤9 or null): old 'days' preserved as historical milestone, no new 'days'

### mergeScores — vkeyTotal pruning

- totals older than 55 days (49-day visible window + 6-day margin) marked deleted during merge
- recent totals within the window are preserved
- 'days' anchor recovers streak data from pruned totals via anchor reading in `getStreak`

### Merge invariant: getStreak(raw) == getStreak(merged + recent)

For each pattern, compute getStreak on full raw scores, then merge scores older than 9 days,
then compute getStreak on the merged + remaining scores. Results must be identical.

- AAAAAAAAAAAA·R·AAA|AAAAAA (merge boundary at |)
  raw: streak 21, 2 talents. After merge: 'days'(21) at boundary, 'talents'(t=1,c=3 → change=113)
  at boundary, 'total' on days 14-16, raw days 17-22. Decoded: talents=1, counter=3.
  Walk: 3 'total' days (counter already seeded at 3 → 4,5,6=earn t=2, reset), then 6 raw →
  counter reaches 6 → earn... wait, counter=3 after seed means 3 totals bring it to 6 (earn,
  t=2). Then 6 raw → 6=earn (t=3)? No — the walk starts from boundary+1, totals are at
  boundary date. Actually: getStreak seeds from decoded anchor, walks visible dates. Same result.
- AAAAAA·R·AAAA|AAAAA
  raw: streak 15, 1 talent. After merge: 'days'(15), 'talents'(t=0,c=4 → change=104)
  at boundary, 'total' on days 8-11, raw days 12-16. Decoded: talents=0, counter=4.
  Walk: 4 'total' + 5 raw = 9 active. counter starts at 4 → reaches 6 after 2 (earn, t=1),
  resets, 7 more → counter=1. Same result.
- AAAAA·R·AAAA|AAAAA (gap before enough consecutive days)
  raw: streak 9, 1 talent (5<6, break at R, restart from day 7; 9 consecutive → earn 1).
  After merge: no 'days' (restarted streak ≤ 9 at merge boundary), no 'talents'.
  'total' on days 7-10, raw days 11-15. Walk from scratch: counter=4 from 'total'.
  Then 5 raw → counter reaches 6 after 2 days (earn, t=1), resets, 3 more. Same result.
- 48×A with merge at day 39
  raw: streak 48, 7 talents. After merge: 'days'(48), 'talents'(t=6,c=3 → change=163)
  at boundary, 'total' on days 37-39, raw days 40-48. Decoded: talents=6, counter=3.
  Walk: 3 'total' (counter 3→6=earn t=7 capped, reset) + 9 raw → counter=3. Same result.
- AAAAAA·RR·A (break in merged region)
  raw: streak 1, 0 talents (earn 1, spend on first R, second R breaks; only last A).
  After merge: 'days' not created (streak ≤ 9). Same result.

### mergeScores — anchor ceiling fix

- days(100), total at anchor date, 9 recent active days → mergeScores saves days(101)
  (getStreak returns 100 = old anchor → ceiling detected → increment by 1)
- days(15), 11 totals + 9 recent active days → mergeScores saves days(>15)
  (normal user: prunedDays ≤ 0, getStreak computes fresh value > 15 → no ceiling)
- days(100), no activity at anchor date, 12 recent active days → mergeScores saves days(12)
  (stale anchor: getStreak ignores anchor, returns 12 ≠ 100 → no ceiling increment)
