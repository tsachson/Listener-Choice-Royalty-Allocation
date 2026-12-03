# Project memory

## Product intent & audience

- Music royalty tracking/payout app: shows artists (500), listeners (1,000), play records (~876k), listener selector, play counts, and a payout table.
- Core feature: "Priority Music Traits Splits Model" — users pick traits; songs matching picks get priority payouts, with an "X of Y artists match" counter.
- Matching semantics: multi-select within a trait = "any of selected"; across traits = "all must match."
- Backend: Supabase; credentials via `.env` (Vite).

## Brand personality & voice

- Data-driven, production-quality tooling feel; error states plain and reassuring (e.g., "Connection Problem" with refresh guidance).

## Visual design & UX direction

- Traits UI pattern: grouped subcategories of selectable pills (e.g., "Human vs. AI Authorship" section alongside other trait groups).
- Loading UX must never hang silently: show clear, actionable error states on fetch/connection failure (pattern from the "endless Loading…" bug).
- Stack note: JSX + Tailwind, React hooks, lucide-react icons (see `.bolt/prompt`).

## Decisions, constraints & rationale

- Stack: Vite + React (JSX), Tailwind, lucide-react; no extra UI/icon/theme packages unless required.
- Supabase is the sole data layer; missing `.env` fails fast.
- Traits must be added in two places: the traits list in the app AND per-song values in the database (matching requires real data).
- "Human vs. AI Authorship" trait seeded across songs with assumed mix: ~50% human, 30% AI, 20% hybrid (adjustable).
- Authorship trait stays multi-select (not radio/mutually exclusive): selecting all three means "authorship doesn't matter" — same as none — but two-select (e.g., Human + Hybrid) expresses "anything except pure AI," impossible with single choice; also keeps consistency with other multi-select traits.
- Possible polish (not yet requested/done): hint that selecting every option in a trait equals no filter.
- Graceful failure: catch connection errors, render explicit error screen instead of indefinite spinner.

## Open questions & assumptions

- Trait-match payout logic lives in the app; song trait data distribution may need adjustment if the seeded mix is wrong.
- Assumes public read access in Supabase is intentional; no known auth/admin/write flows yet.