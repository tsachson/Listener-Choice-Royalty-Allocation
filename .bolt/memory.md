# Project memory

## Product intent & audience

- Music royalty tracking/payout app: shows artists (500), listeners (1,000), play records (~876k), listener selector, play counts, and a payout table.
- Core feature: "Priority Music Traits Splits Model" — users pick traits; songs matching picks get priority payouts, with an "X of Y artists match" counter.
- Matching semantics: multi-select within a trait = "any of selected"; across traits = "all must match."
- App implements/compares five allocation models: 100% User-Centric, 100% Pooled, Hybrid, Priority Artists, Priority Traits.
- Backend: Supabase; credentials via `.env` (Vite).
- Legal/IP context: owner preparing patent disclosure via counsel; codebase serves as supporting material.

## Brand personality & voice

- Data-driven, production-quality tooling feel; error states plain and reassuring (e.g., "Connection Problem" with refresh guidance).

## Visual design & UX direction

- Traits UI pattern: grouped subcategories of selectable pills (e.g., "Human vs. AI Authorship" section).
- Model comparison UI: five cards displayed side by side; owner navigates/selects models right-to-left when validating.
- Loading UX must never hang silently: show clear, actionable error states on fetch/connection failure.

## Decisions, constraints & rationale

- Stack: Vite + React (JSX), Tailwind, lucide-react; no extra UI/icon/theme packages unless required (see `.bolt/prompt`).
- Supabase is the sole data layer; missing `.env` fails fast.
- Traits must exist in both the app traits list AND per-song database values for matching to work.
- "Human vs. AI Authorship" trait seeded at ~50% human, 30% AI, 20% hybrid (adjustable).
- Authorship trait stays multi-select: all three = "authorship doesn't matter"; two-select = "anything except pure AI."
- Model semantics: pure User-Centric and Pooled models are fixed at 100% regardless of slider; slider applies only to Hybrid, Priority Artists, and Priority Traits.
- **Resolved major display bug (confirmed via screenshots):** all five model cards were rendering the currently active model's numbers instead of each card's own calculation. Fix: each card's summary now computes independently from its own model. Slider affects only the three split models. App builds successfully after fix; shareable zip refreshed.
- Graceful failure: catch connection errors, render explicit error screen instead of indefinite spinner.
- Documentation artifacts that may need regeneration if missing from downloads: `TECHNICAL_DOCUMENTATION.md` (architecture, five models with formulas) and `sample-data/` CSV export.
- Security hygiene: remove `.env` (live DB keys) before sharing zips externally; nothing else is sensitive.

## Open questions & assumptions

- Assume public read access in Supabase is intentional; no known auth/admin/write flows yet.
- Whether `TECHNICAL_DOCUMENTATION.md` and `sample-data/` exist in current project downloads.
- Whether models beyond the traits-splits model are fully implemented in-app or only documented.