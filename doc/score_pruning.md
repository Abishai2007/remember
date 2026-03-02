# Score Pruning & Preservation — Client and Server

Scores flow through three cleanup stages: **merge** (client), **obsolete purge** (client),
and **server purge**. Each stage has its own window, protection rules, and deletion semantics.

## Score Types

| vkey | Purpose | Created by | Part of |
|------|---------|------------|---------|
| `<verse ref>` | Individual review score | Flashcard session | — |
| `total` | Daily aggregate (sum of verse scores) | `mergeScores` | `specialVkeys` |
| `days` | Broken streak milestone (change = streak length) | `mergeScores` | `anchorVkeys` |
| `talents` | Combined anchor (change = encoded state) | `mergeScores` | `anchorVkeys` |

**Constant sets** (`score_util.dart`):
- `specialVkeys = {days, total, talents}` — all non-activity vkeys
- `anchorVkeys = {days, talents}` — excluded from aggregation and active-date detection
- `preservedOnMerge = {total, days}` — not deleted when old verse scores are merged

## Stage 1: Client Merge (`mergeScores`, daily)

**File**: `lib/services/score_service.dart:123-233`
**Window**: 9 days (scores older than 9 days are merged)
**Deletion type**: soft-delete (score.deleted = true)

| What happens | Detail |
|---|---|
| Verse scores > 9 days | Soft-deleted (except `preservedOnMerge` vkeys) |
| Daily `total` created | One per active day, `change` = sum of that day's verse scores |
| Combined `talents` anchor | Created at `pruneDate` (today - 55) encoding `(days, talents, counter)` |
| Broken streak `days` anchors | Created for any streak breaks found during walk |
| Historical `days` cap | Max 7 milestone records kept; lowest-change pruned |

**Not deleted by merge**: `total` records (retained indefinitely), `days` records outside
active streak range (kept as historical milestones, capped at 7).

## Stage 2: Client Obsolete Purge (`obsoleteScoreKeys`, after score updates)

**File**: `repository/lib/src/util/score_util.dart:204-218`
**Trigger**: `ScoresRepositoryHive.scorePurge()` after any non-deleted score update
**Window**: 120 days
**Deletion type**: hard-delete from Hive (key removed)

### What gets deleted
All scores with `date <= today - 120` **except**:
- Scores on **top 7 highscore dates** (by daily `SUM(change)`)
- Scores with `anchorVkeys` (`days`, `talents`) — always preserved

### Protection details

**Highscore calculation** (`highScores` via `scoreDays`):
- Aggregates all scores per day (excluding `anchorVkeys`)
- Returns top 7 dates sorted by total, then by recency

**`scoreDays` does not filter deleted scores** — not by design, but because it's a shared
utility used in three contexts with different needs:
1. **Display** (`state.items`): already filtered `deleted: false` upstream — no issue
2. **Merge** (`scoreDays(unmergedScores)`): must include the about-to-be-deleted verse scores
   to compute their daily totals — filtering would break merge
3. **Purge** (`obsoleteScoreKeys` → `highScores`): receives all scores from the LazyBox
   including soft-deleted ones, causing 2x inflation on merged dates

Adding `!score.deleted` to `scoreDays` would break use case 2. The purge path's 2x inflation
is harmless because `total.change` is derived from the same verse scores via
`scoreDays(unmergedScores)` (score_service.dart:152), making the inflation **uniform across
all merged dates** and preserving the relative ranking. The top-7 dates are always correct.

The two user populations differ in Hive storage (entities_repository.dart:177):
- **Local users** (`AccessLocal`): soft-deleted scores are physically removed from Hive
  during `updateList`, so the LazyBox only has active `total` records. No inflation at all.
- **Synced users**: soft-deleted scores are kept in Hive for replication. All merged dates
  are inflated equally. Ranking is preserved.

**Anchor protection**:
- `days` and `talents` records are unconditionally preserved (no limit)
- `total` records survive if their date is a top-7 highscore date

## Stage 3: Server Purge (`purge_scores`, daily after sync)

**File**: `rm_replication/main/models.py:316-383`
**Trigger**: After any score sync, if `last_score_purge < today`
**Window**: 63 days
**Deletion type**: hard-delete from PostgreSQL (`DELETE`)

### What gets deleted
All scores with `date <= today - 63` **except**:
- Scores on **top 7 highscore dates** (by daily `SUM(change)`, active scores only)
- **Top 7 `days` anchors** by change (longest streaks) + **latest** by date
- **All `talents` anchors** (typically 1-2 per account)

### Protection details

**Highscore calculation** (`__highscore_dates`):
- Filters `deleted_id=0` (only active scores count)
- Excludes `ANCHOR_VKEYS` (`days`, `talents`) from aggregation
- `total` records DO count toward highscore dates

**Streak/talent protection** (`__streak_ids`):
- Filters `deleted_id=0` (only active anchors protected)
- `days`: top 7 by change + latest by date (up to 8 protected)
- `talents`: all active records protected

**Safety net** (`__ensure_days_anchor`):
- Before purging, checks if any `days` anchor exists
- If none exists and there's a streak > 9 at `date_limit`, creates one
- Prevents silent loss of long streaks that were never anchored

## Comparison

| | Client merge | Client purge | Server purge |
|---|---|---|---|
| **Window** | 9 days | 120 days | 63 days |
| **Deletion** | Soft-delete | Hard-delete (Hive) | Hard-delete (DB) |
| **Highscore protection** | n/a | Top 7 dates | Top 7 dates |
| **Includes deleted in highscore calc** | n/a | Yes (side effect of shared `scoreDays`) | No (`deleted_id=0`) |
| **`days` protection** | Cap at 7 milestones | All (unconditional) | Top 7 + latest |
| **`talents` protection** | Recreated each merge | All (unconditional) | All active |
| **`total` protection** | Always preserved | If on highscore date | If on highscore date |
| **Runs** | Daily on app open | After score updates | After each sync |

## Data Flow

```
Verse scores (editable 9 days)
    |
    | mergeScores (client, daily)
    v
total + days + talents anchors
    |
    | obsoleteScoreKeys (client, 120-day hard delete)
    | Preserves: top 7 highscore dates + all anchors
    v
    | purge_scores (server, 63-day hard delete)
    | Preserves: top 7 highscore dates + top 7 streaks + talents
    v
    | cleardeleted (server background job, N-day hard delete)
    | Removes soft-deleted records after configurable retention
    v
Permanent storage: highscores + streak milestones + talent state
```

## What Survives Long-Term

Assuming a score is older than 120 days and has passed through all stages:

| Record | Survives if |
|---|---|
| Verse score | On a top-7 highscore date |
| `total` | On a top-7 highscore date |
| `days` anchor | In top 7 by streak length, or is the latest |
| `talents` anchor | Always (1-2 per account) |

## Client vs Server Highscore Calculation

The client and server compute highscore dates differently:

| | Client (`scoreDays`) | Server (`__highscore_dates`) |
|---|---|---|
| Deleted scores | Included (2x inflation) | Excluded (`deleted_id=0`) |
| Anchor vkeys | Excluded | Excluded |
| Effective values | 2x real for merged dates | Real values |

**Why they agree on ranking**: The client's 2x inflation is a side effect of `scoreDays` being
a shared utility (see Stage 2 above), not a deliberate policy. The inflation is uniform, so
relative order matches the server's real values. Both arrive at the same top-7 dates. The only
theoretical divergence would require non-uniform inflation (some merged dates inflated, others
not), which cannot occur: all dates >9 days old are merged identically, and `obsoleteScoreKeys`
only targets dates >120 days (all of which are merged).

## Key Invariant

```
getStreak(allRawScores) == getStreak(mergedScores + recentRawScores)
```

The combined anchor at `pruneDate` encodes the exact streak state at the merge boundary,
so walks produce identical results whether crossing raw scores or hitting the anchor.
