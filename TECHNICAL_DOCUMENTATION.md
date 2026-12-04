# Technical Documentation — Listener's Choice Music Royalty Engine

**Prepared for patent counsel disclosure**
**Author:** Thomas Sachson (tsachson@gmail.com)
**Date:** December 4, 2026
**Related paper:** www.AgenticYears.com

---

## 1. Purpose and Scope

This document accompanies the complete source code for the Listener's Choice Music
Royalty Engine, a working demonstration of "Royalty Allocation Primitives" — an
interactive system that lets listeners direct how their monthly music subscription
fee is distributed to artists under five allocation models.

This package contains:

| Requested item | Where in this package |
|---|---|
| All original source code | `src/` (application), `scripts/` (data seeding) |
| README and technical documentation | `README.md`, this file (`TECHNICAL_DOCUMENTATION.md`) |
| Configuration files, excluding secrets | `.env.example` (template; the real `.env` is excluded) |
| Database schemas | `supabase/migrations/` (17 ordered SQL files) |
| Sample datasets | `sample-data/` (CSV exports of each table, see Section 7) |
| Dependency manifests and lockfiles | `package.json`, `package-lock.json` |
| Allocation algorithms and calculation functions | `src/lib/royaltyCalculator.ts`, `src/lib/calculator.ts`, plus SQL functions in migrations |
| User interface components | `src/App.tsx`, `src/components/*.tsx` |
| Test files | **Not available** — see Section 6 |

## 2. About Bolt and the Development Environment

This application was built using **Bolt** (bolt.new), an AI-assisted web application
development platform. The following describes which materials in this package relate
to Bolt and what exists outside this package:

**Bolt-related materials included:**
- `.bolt/prompt` — the project instruction file that guides Bolt's AI assistant
  (design requirements, stack constraints).
- `.bolt/config.json` and `.bolt/memory.md` — Bolt workspace configuration and
  retained project context.
- All application source under `src/` was authored/generated through the Bolt
  development environment.

**What is NOT included in this package:**
- **The live database itself.** The Supabase PostgreSQL instance contains the full
  seed dataset: **500 artists, 1,000 listeners, ~876,000 individual play records**,
  and 500 songs. Full play data is too large to include; representative CSV samples
  of every table are provided instead (Section 7). The complete dataset can be
  regenerated with the included seeding scripts (`scripts/seed-database.ts`,
  `scripts/seed-simple.ts`) against any fresh Supabase project.
- **Live credentials.** The `.env` file with the working Supabase URL and anon key
  is deliberately excluded. `.env.example` shows the two variables required.
- **Node.js installed packages.** `node_modules/` is excluded; it is reproducible
  from `package-lock.json` via `npm install`.
- **Build output.** The compiled `dist/` bundle is excluded; it is reproducible via
  `npm run build`.
- **Automated test suites.** None were created for this demonstration (Section 6).

## 3. Architecture Overview

```
Browser (React 18 + TypeScript + Vite + Tailwind CSS)
  |
  | read-only queries + RPC calls (Supabase JS client)
  v
Supabase (hosted PostgreSQL)
  - tables: listeners, artists, songs, plays, listener_preferences
  - cache tables: artist_play_count_cache, platform_stats_cache
  - SQL functions (RPC):
      get_listener_artist_stats(uuid)   -- per-artist play aggregates + song traits (JSON)
      get_artist_play_counts()          -- platform-wide play counts per artist
      get_total_platform_plays()        -- total play count for the platform
  - Row Level Security enabled on all tables
```

The payout engine is a pure client-side TypeScript module
(`src/lib/royaltyCalculator.ts`) that receives three inputs — the listener's monthly
subscription fee, that listener's per-artist play aggregates (including the song
characteristics of every song they played), and the platform-wide total play count —
and returns a per-artist payout breakdown. No fee math happens in the database;
the database supplies aggregates and trait data only.

## 4. Allocation Models (the inventive subject matter)

The engine implements five allocation models. In all models, the listener's monthly
subscription fee is the pool being distributed.

### 4.1 User-Centric Model
Fee distributed pro rata by the listener's own play counts:
`payout(artist) = fee × (listener plays of artist / total listener plays)`

### 4.2 Pooled Model
Fee distributed pro rata by platform-wide play counts:
`payout(artist) = fee × (artist's total platform plays / total platform plays)`
The residual (fee minus sum of payouts to artists the listener streamed) is treated
as going to artists not streamed by the listener.

### 4.3 Hybrid Splits Model
A user-set slider (0–100%) splits the fee:
- The user-centric share is distributed by listener plays (as 4.1).
- The pooled share is distributed by platform plays over a *play-count-adjusted*
  denominator that removes each artist's listener-driven plays from both numerator
  and denominator, preventing double counting of the same play under both models:
  `payout(artist) = fee·uc% × (plays/total) + fee·pooled% × ((platformPlays − ucFraction·listenerPlays) / (totalPlays − ucFraction·totalListenerPlays))`

### 4.4 Priority Artists Splits Model
The listener designates specific priority artists (stored per listener in
`listener_preferences.priority_artist_ids`):
1. Priority artists first divide the fee pro rata by listener plays among themselves.
2. The remainder is distributed to non-priority artists using the Hybrid Splits
   mechanism at the slider's chosen split ratio.

### 4.5 Priority Music Traits Splits Model (key innovation)
Instead of naming artists, the listener selects desired song **characteristics**
(traits). Six trait groups are supported: genre, vocalist gender, geography, lead
instrument, lyrical theme, and **human vs. AI authorship** (values: "100% Human
Generated", "Hybrid Human / AI Generated", "100% AI Generated").

Matching semantics:
- **Within a trait group, multiple selections mean OR** — a song matches if it has
  *any* of the selected values (e.g., Rock or Pop).
- **Across trait groups, selections mean AND** — an artist qualifies as priority
  only if they have at least one song matching *every* selected trait group.
- Selecting no values in a trait group means that trait imposes no constraint.

Artists whose catalog matches the selected traits receive priority allocation:
1. Priority artists first divide the fee pro rata by listener plays among themselves.
2. The remainder flows to non-priority artists via the Hybrid mechanism.

Matching is computed against every song the listener actually streamed by that
artist (delivered as a JSON array of song traits by the
`get_listener_artist_stats` SQL function), so "X of Y artists match" is always
grounded in the listener's real listening history.

### 4.6 Invariant
Across every model, the sum of all payouts equals the listener's full subscription
fee — no value is created or destroyed by the allocation logic.

## 5. Database Schema Summary

Versioned SQL migrations (in `supabase/migrations/`, applied in filename order):

1. `20251227215109_create_royalty_system_schema.sql` — core tables (listeners,
   artists, songs, plays) and RLS.
2. `20251227215310_add_write_policies.sql` — write policies.
3. `20251227232017_create_artist_play_counts_function.sql` — per-artist platform
   play count function.
4. `20251228024338_init_royalty_system.sql` and
   `20251228024637_drop_old_schema_and_recreate.sql` — schema consolidation.
5. `20251228024652_add_insert_policies_for_seeding.sql` — seed-time insert policies.
6. `20251228035421_add_song_characteristics.sql` — trait columns on songs (genre,
   vocalist gender, geography, lead instrument, theme).
7. `20251228053014`–`20251228120435` — RPC functions for listener/artist stats and
   platform totals, performance indexes, and cache tables.
8. `20261203195106_add_song_authorship_characteristic.sql` — the human vs. AI
   authorship trait column and its data mix.
9. `20261203195822_add_authorship_to_listener_artist_stats.sql` — exposes authorship
   through the listener stats function used for trait matching.

## 6. Test Files

There are no automated test files in this project. Verification during development
was manual (interactive review of the UI) plus ad-hoc scripted checks of the
calculation functions against live data. This is disclosed as a known gap.

## 7. Sample Datasets

`sample-data/` contains CSV exports (first ~100 rows each, with a row-count header
comment) of:

- `listeners.csv` — 1,000 total rows; demo profiles with subscription fees.
- `artists.csv` — 500 total rows.
- `songs.csv` — 500 total rows, including all six trait columns (genre,
  vocalist_gender, geography, lead_instrument, theme, authorship).
- `plays.csv` — ~876,000 total rows; individual play events. Included as a
  representative sample only due to size.
- `listener_preferences.csv` — per-listener priority artist designations.

Exact totals at export time are recorded in `sample-data/MANIFEST.txt`.

## 8. Reproducing the Full Dataset and Running the App

1. Install Node.js 18+, then: `npm install`
2. Create a free Supabase project; copy its URL and anon key into `.env`
   (see `.env.example`).
3. Apply the migrations in `supabase/migrations/` in filename order
   (any PostgreSQL/Supabase SQL runner).
4. Seed: `npm run seed:simple` (or `npm run seed` for the fuller generator).
5. Run: `npm run dev` — or build: `npm run build && npm run preview`.
